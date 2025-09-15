import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';
import 'dart:convert';
import '../models/cart_item_model.dart';
import '../models/product_model.dart';

class CartProvider with ChangeNotifier {
  final Uuid _uuid = const Uuid();
  List<CartItemModel> _items = [];

  List<CartItemModel> get items => _items;
  int get itemCount => _items.length;
  double get totalAmount => _items.fold(0.0, (sum, item) => sum + item.totalPrice);
  bool get isEmpty => _items.isEmpty;

  CartProvider() {
    _loadCartFromStorage();
  }

  Future<void> _loadCartFromStorage() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final cartData = prefs.getString('cart_items');
      
      if (cartData != null) {
        final List<dynamic> decodedData = json.decode(cartData);
        _items = decodedData.map((item) => CartItemModel.fromMap(item)).toList();
        notifyListeners();
      }
    } catch (e) {
      print('Error loading cart from storage: $e');
    }
  }

  Future<void> _saveCartToStorage() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final cartData = json.encode(_items.map((item) => item.toMap()).toList());
      await prefs.setString('cart_items', cartData);
    } catch (e) {
      print('Error saving cart to storage: $e');
    }
  }

  void addItem(ProductModel product, {int quantity = 1}) {
    final existingIndex = _items.indexWhere((item) => item.product.id == product.id);
    
    if (existingIndex >= 0) {
      // Update quantity if item already exists
      final existingItem = _items[existingIndex];
      final newQuantity = existingItem.quantity + quantity;
      
      if (newQuantity <= product.quantity) {
        _items[existingIndex] = existingItem.copyWith(quantity: newQuantity);
      }
    } else {
      // Add new item
      if (quantity <= product.quantity) {
        final cartItem = CartItemModel(
          id: _uuid.v4(),
          product: product,
          quantity: quantity,
          addedAt: DateTime.now(),
        );
        _items.add(cartItem);
      }
    }
    
    notifyListeners();
    _saveCartToStorage();
  }

  void removeItem(String itemId) {
    _items.removeWhere((item) => item.id == itemId);
    notifyListeners();
    _saveCartToStorage();
  }

  void updateItemQuantity(String itemId, int quantity) {
    final index = _items.indexWhere((item) => item.id == itemId);
    
    if (index >= 0) {
      if (quantity <= 0) {
        removeItem(itemId);
      } else if (quantity <= _items[index].product.quantity) {
        _items[index] = _items[index].copyWith(quantity: quantity);
        notifyListeners();
        _saveCartToStorage();
      }
    }
  }

  void clearCart() {
    _items.clear();
    notifyListeners();
    _saveCartToStorage();
  }

  bool isInCart(String productId) {
    return _items.any((item) => item.product.id == productId);
  }

  int getItemQuantity(String productId) {
    try {
      final item = _items.firstWhere((item) => item.product.id == productId);
      return item.quantity;
    } catch (e) {
      return 0;
    }
  }

  List<CartItemModel> getItemsBySeller(String sellerId) {
    return _items.where((item) => item.product.sellerId == sellerId).toList();
  }

  double getTotalBySeller(String sellerId) {
    final sellerItems = getItemsBySeller(sellerId);
    return sellerItems.fold(0.0, (sum, item) => sum + item.totalPrice);
  }

  Map<String, List<CartItemModel>> groupItemsBySeller() {
    final Map<String, List<CartItemModel>> groupedItems = {};
    
    for (final item in _items) {
      final sellerId = item.product.sellerId;
      if (groupedItems.containsKey(sellerId)) {
        groupedItems[sellerId]!.add(item);
      } else {
        groupedItems[sellerId] = [item];
      }
    }
    
    return groupedItems;
  }
}