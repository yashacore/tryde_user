class WishlistItemModel {
  final int id;
  final String name;
  final double price;
  final double offerPrice;
  final String image;
  final bool isAvailable;

  WishlistItemModel({
    required this.id,
    required this.name,
    required this.price,
    required this.offerPrice,
    required this.image,
    required this.isAvailable,
  });

  factory WishlistItemModel.fromJson(Map<String, dynamic> json) {
    return WishlistItemModel(
      id: json['id'],
      name: json['name'] ?? '',
      price: double.parse(json['price']),
      offerPrice: double.parse(json['offer_price']),
      image: json['image'] ?? '',
      isAvailable: json['is_available'] ?? false,
    );
  }
}
