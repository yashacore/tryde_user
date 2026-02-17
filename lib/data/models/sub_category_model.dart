class SubCategory {
  final int id;
  final int categoryId;
  final String name;
  final String description;
  final String image;

  SubCategory({
    required this.id,
    required this.categoryId,
    required this.name,
    required this.description,
    required this.image,
  });

  factory SubCategory.fromJson(Map<String, dynamic> json) {
    return SubCategory(
      id: json['id'],
      categoryId: json['category_id'],
      name: json['name'] ?? '',
      description: json['description'] ?? '',
      image: json['image'] ?? '',
    );
  }
}
