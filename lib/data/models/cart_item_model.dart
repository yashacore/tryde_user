class CartItemModel {
  final int id;
  final int menuItemId;
  final String name;
  final double price;
  int quantity;
  final double total;

  CartItemModel({
    required this.id,
    required this.menuItemId,
    required this.name,
    required this.price,
    required this.quantity,
    required this.total,
  });

  factory CartItemModel.fromJson(Map<String, dynamic> json) {
    return CartItemModel(
      id: json['id'],
      menuItemId: json['menuItemId'],
      name: json['name'],
      price: double.parse(json['price'].toString()),
      quantity: json['quantity'],
      total: (json['total'] as num).toDouble(),
    );
  }
}

class CartModel {
  final int? restaurantId; // ✅ added
  final int totalQuantity;
  final double totalPrice;
  final List<CartItemModel> items;

  CartModel({
    required this.restaurantId,
    required this.totalQuantity,
    required this.totalPrice,
    required this.items,
  });

  factory CartModel.fromJson(Map<String, dynamic> json) {
    return CartModel(
      restaurantId: json['restaurantId'], // will be null if not present
      totalQuantity: json['totalQuantity'],
      totalPrice: (json['totalPrice'] as num).toDouble(),
      items: (json['items'] as List)
          .map((e) => CartItemModel.fromJson(e))
          .toList(),
    );
  }
}
