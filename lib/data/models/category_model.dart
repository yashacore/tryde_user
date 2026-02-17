class RestaurantCategory {
  final int id;
  final int restaurantId;
  final String name;
  final String description;
  final String image;
  final DateTime createdAt;

  RestaurantCategory({
    required this.id,
    required this.restaurantId,
    required this.name,
    required this.description,
    required this.image,
    required this.createdAt,
  });

  factory RestaurantCategory.fromJson(Map<String, dynamic> json) {
    return RestaurantCategory(
      id: json['id'],
      restaurantId: json['restaurant_id'],
      name: json['name'] ?? '',
      description: json['description'] ?? '',
      image: json['categoryImage'] ?? '',
      createdAt: DateTime.parse(json['created_at']),
    );
  }
}
