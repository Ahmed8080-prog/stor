import 'cart_item_model.dart';

enum OrderStatus { pending, preparing, delivering, completed, cancelled }

class OrderModel {
  final String id;
  final String customerId;
  final String sellerId;
  final List<CartItemModel> items;
  final double totalAmount;
  final OrderStatus status;
  final String paymentMethod;
  final String deliveryAddress;
  final String customerPhone;
  final DateTime createdAt;
  final DateTime? updatedAt;
  final String? notes;

  OrderModel({
    required this.id,
    required this.customerId,
    required this.sellerId,
    required this.items,
    required this.totalAmount,
    this.status = OrderStatus.pending,
    required this.paymentMethod,
    required this.deliveryAddress,
    required this.customerPhone,
    required this.createdAt,
    this.updatedAt,
    this.notes,
  });

  factory OrderModel.fromMap(Map<String, dynamic> map) {
    return OrderModel(
      id: map['id'] ?? '',
      customerId: map['customerId'] ?? '',
      sellerId: map['sellerId'] ?? '',
      items: (map['items'] as List<dynamic>?)
          ?.map((item) => CartItemModel.fromMap(item))
          .toList() ?? [],
      totalAmount: (map['totalAmount'] ?? 0).toDouble(),
      status: OrderStatus.values.firstWhere(
        (e) => e.toString().split('.').last == (map['status'] ?? 'pending'),
        orElse: () => OrderStatus.pending,
      ),
      paymentMethod: map['paymentMethod'] ?? '',
      deliveryAddress: map['deliveryAddress'] ?? '',
      customerPhone: map['customerPhone'] ?? '',
      createdAt: DateTime.parse(map['createdAt'] ?? DateTime.now().toIso8601String()),
      updatedAt: map['updatedAt'] != null ? DateTime.parse(map['updatedAt']) : null,
      notes: map['notes'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'customerId': customerId,
      'sellerId': sellerId,
      'items': items.map((item) => item.toMap()).toList(),
      'totalAmount': totalAmount,
      'status': status.toString().split('.').last,
      'paymentMethod': paymentMethod,
      'deliveryAddress': deliveryAddress,
      'customerPhone': customerPhone,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
      'notes': notes,
    };
  }

  OrderModel copyWith({
    String? id,
    String? customerId,
    String? sellerId,
    List<CartItemModel>? items,
    double? totalAmount,
    OrderStatus? status,
    String? paymentMethod,
    String? deliveryAddress,
    String? customerPhone,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? notes,
  }) {
    return OrderModel(
      id: id ?? this.id,
      customerId: customerId ?? this.customerId,
      sellerId: sellerId ?? this.sellerId,
      items: items ?? this.items,
      totalAmount: totalAmount ?? this.totalAmount,
      status: status ?? this.status,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      deliveryAddress: deliveryAddress ?? this.deliveryAddress,
      customerPhone: customerPhone ?? this.customerPhone,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      notes: notes ?? this.notes,
    );
  }

  String get statusText {
    switch (status) {
      case OrderStatus.pending:
        return 'قيد الانتظار';
      case OrderStatus.preparing:
        return 'قيد التحضير';
      case OrderStatus.delivering:
        return 'قيد التوصيل';
      case OrderStatus.completed:
        return 'مكتمل';
      case OrderStatus.cancelled:
        return 'ملغي';
    }
  }
}