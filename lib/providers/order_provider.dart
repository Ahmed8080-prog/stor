import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:uuid/uuid.dart';
import '../models/order_model.dart';
import '../models/cart_item_model.dart';

class OrderProvider with ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final Uuid _uuid = const Uuid();

  List<OrderModel> _customerOrders = [];
  List<OrderModel> _sellerOrders = [];
  bool _isLoading = false;

  List<OrderModel> get customerOrders => _customerOrders;
  List<OrderModel> get sellerOrders => _sellerOrders;
  bool get isLoading => _isLoading;

  Future<void> loadCustomerOrders(String customerId) async {
    try {
      _isLoading = true;
      notifyListeners();

      final snapshot = await _firestore
          .collection('orders')
          .where('customerId', isEqualTo: customerId)
          .orderBy('createdAt', descending: true)
          .get();

      _customerOrders = snapshot.docs
          .map((doc) => OrderModel.fromMap(doc.data()))
          .toList();
    } catch (e) {
      print('Error loading customer orders: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadSellerOrders(String sellerId) async {
    try {
      _isLoading = true;
      notifyListeners();

      final snapshot = await _firestore
          .collection('orders')
          .where('sellerId', isEqualTo: sellerId)
          .orderBy('createdAt', descending: true)
          .get();

      _sellerOrders = snapshot.docs
          .map((doc) => OrderModel.fromMap(doc.data()))
          .toList();
    } catch (e) {
      print('Error loading seller orders: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> createOrder({
    required String customerId,
    required String sellerId,
    required List<CartItemModel> items,
    required String paymentMethod,
    required String deliveryAddress,
    required String customerPhone,
    String? notes,
  }) async {
    try {
      _isLoading = true;
      notifyListeners();

      final orderId = _uuid.v4();
      final totalAmount = items.fold(0.0, (sum, item) => sum + item.totalPrice);

      final order = OrderModel(
        id: orderId,
        customerId: customerId,
        sellerId: sellerId,
        items: items,
        totalAmount: totalAmount,
        paymentMethod: paymentMethod,
        deliveryAddress: deliveryAddress,
        customerPhone: customerPhone,
        createdAt: DateTime.now(),
        notes: notes,
      );

      await _firestore.collection('orders').doc(orderId).set(order.toMap());
      
      // Add to local lists
      _customerOrders.insert(0, order);
      if (_sellerOrders.isNotEmpty) {
        _sellerOrders.insert(0, order);
      }
      
      return true;
    } catch (e) {
      print('Error creating order: $e');
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> updateOrderStatus(String orderId, OrderStatus newStatus) async {
    try {
      _isLoading = true;
      notifyListeners();

      await _firestore.collection('orders').doc(orderId).update({
        'status': newStatus.toString().split('.').last,
        'updatedAt': DateTime.now().toIso8601String(),
      });

      // Update local lists
      final customerIndex = _customerOrders.indexWhere((order) => order.id == orderId);
      if (customerIndex != -1) {
        _customerOrders[customerIndex] = _customerOrders[customerIndex].copyWith(
          status: newStatus,
          updatedAt: DateTime.now(),
        );
      }

      final sellerIndex = _sellerOrders.indexWhere((order) => order.id == orderId);
      if (sellerIndex != -1) {
        _sellerOrders[sellerIndex] = _sellerOrders[sellerIndex].copyWith(
          status: newStatus,
          updatedAt: DateTime.now(),
        );
      }

      return true;
    } catch (e) {
      print('Error updating order status: $e');
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> cancelOrder(String orderId) async {
    return await updateOrderStatus(orderId, OrderStatus.cancelled);
  }

  OrderModel? getOrderById(String orderId) {
    try {
      return _customerOrders.firstWhere((order) => order.id == orderId);
    } catch (e) {
      try {
        return _sellerOrders.firstWhere((order) => order.id == orderId);
      } catch (e) {
        return null;
      }
    }
  }

  List<OrderModel> getOrdersByStatus(OrderStatus status, {bool isCustomer = true}) {
    final orders = isCustomer ? _customerOrders : _sellerOrders;
    return orders.where((order) => order.status == status).toList();
  }

  double getTotalRevenue(String sellerId) {
    return _sellerOrders
        .where((order) => order.status == OrderStatus.completed)
        .fold(0.0, (sum, order) => sum + order.totalAmount);
  }

  int getTotalOrdersCount(String sellerId) {
    return _sellerOrders.length;
  }

  int getPendingOrdersCount(String sellerId) {
    return _sellerOrders
        .where((order) => order.status == OrderStatus.pending)
        .length;
  }
}