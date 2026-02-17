class OrderModel {
  final int id;
  final String orderId;
  final int restaurantId;
  final String orderStatus;
  final String totalAmount;
  final String paymentStatus;
  final DateTime createdAt;

  /// ✅ REAL FIELD (not getter)
  final List<OrderItemModel> items;

  OrderModel({
    required this.id,
    required this.orderId,
    required this.restaurantId,
    required this.orderStatus,
    required this.totalAmount,
    required this.paymentStatus,
    required this.createdAt,
    required this.items,
  });

  factory OrderModel.fromJson(Map<String, dynamic> json) {
    return OrderModel(
      id: json['id'],
      orderId: json['order_id'],
      restaurantId: json['restaurant_id'],
      orderStatus: json['order_status'],
      totalAmount: json['total_amount'],
      paymentStatus: json['payment_status'],
      createdAt: DateTime.parse(json['created_at']),

      /// ✅ NULL-SAFE PARSING
      items: (json['order_items'] as List?)
          ?.map((e) => OrderItemModel.fromJson(e))
          .toList() ??
          [],
    );
  }
}

class OrderItemModel {
  final int menuItemId;
  final String name;

  OrderItemModel({
    required this.menuItemId,
    required this.name,
  });

  factory OrderItemModel.fromJson(Map<String, dynamic> json) {
    return OrderItemModel(
      menuItemId: json['menuitem_id'],
      name: json['name'] ?? '',
    );
  }
}
