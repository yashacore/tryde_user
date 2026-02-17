class GlobalSearchResponse {
  final List<dynamic> restaurants;
  final List<dynamic> categories;
  final List<SubCategory> subCategories;
  final List<dynamic> menuItems;

  GlobalSearchResponse({
    required this.restaurants,
    required this.categories,
    required this.subCategories,
    required this.menuItems,
  });

  factory GlobalSearchResponse.fromJson(Map<String, dynamic> json) {
    return GlobalSearchResponse(
      restaurants: json['restaurants'] ?? [],
      categories: json['categories'] ?? [],
      subCategories: (json['subCategories'] as List<dynamic>? ?? [])
          .map((e) => SubCategory.fromJson(e))
          .toList(),
      menuItems: json['menuItems'] ?? [],
    );
  }
}

class SubCategory {
  final int id;
  final int restaurantId;
  final int categoryId;
  final String name;
  final String description;
  final String image;
  final DateTime createdAt;
  final DateTime updatedAt;

  SubCategory({
    required this.id,
    required this.restaurantId,
    required this.categoryId,
    required this.name,
    required this.description,
    required this.image,
    required this.createdAt,
    required this.updatedAt,
  });

  factory SubCategory.fromJson(Map<String, dynamic> json) {
    return SubCategory(
      id: json['id'],
      restaurantId: json['restaurant_id'],
      categoryId: json['category_id'],
      name: json['name'] ?? '',
      description: json['description'] ?? '',
      image: json['image'] ?? '',
      createdAt: DateTime.parse(json['created_at']),
      updatedAt: DateTime.parse(json['updated_at']),
    );
  }
}
