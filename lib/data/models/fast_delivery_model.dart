class FastDeliveryItemModel {
  final int id;
  final String name;
  final String description;
  final String image;
  final double price;
  final double offerPrice;
  final String foodType;
  final bool isAvailable;
  final bool isFastDelivery;
  final String rating;
  final int restaurantId; // ✅ ADD THIS

  bool isWishlisted; // ❤️ REQUIRED

  FastDeliveryItemModel({
    required this.id,
    required this.restaurantId,

    required this.name,
    required this.description,
    required this.image,
    required this.price,
    required this.offerPrice,
    required this.foodType,
    required this.isAvailable,
    this.isWishlisted = false,

    required this.isFastDelivery,
    required this.rating,
  });

  factory FastDeliveryItemModel.fromJson(Map<String, dynamic> json) {
    return FastDeliveryItemModel(
      id: json['id'],
      name: json['name'] ?? '',
      description: json['description'] ?? '',
      restaurantId: json['restaurantId'], // ✅ IMPORTANT

      image: json['image'] ?? '',
      price: double.parse(json['price']),
      offerPrice: double.parse(json['offer_price']),
      foodType: json['food_type'] ?? '',
      isAvailable: json['is_available'] ?? false,
      isFastDelivery: json['is_fast_delivery'] ?? false,
      rating: json['rating'] ?? '0.0',
      isWishlisted: json['is_wishlisted'] ?? false, // if backend sends

    );
  }
}
