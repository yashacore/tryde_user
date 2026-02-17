class RecommendedItemModel {
  final int id;
  final String name;
  final String image;
  final double price;
  final double offerPrice;
  final String foodType;
  final bool isAvailable;
  final bool isFastDelivery;
  final String rating;
  bool isWishlisted; // 👈 ADD THIS


  RecommendedItemModel({
    required this.id,
    required this.name,
    required this.image,
    required this.price,
    required this.offerPrice,
    required this.foodType,
    required this.isAvailable,
    required this.isFastDelivery,
    required this.rating,
    this.isWishlisted = false,

  });

  factory RecommendedItemModel.fromJson(Map<String, dynamic> json) {
    return RecommendedItemModel(
      id: json['id'],
      name: json['name'] ?? '',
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
