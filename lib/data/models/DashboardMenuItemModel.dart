class NearbyRestaurantModel {
  final int id;
  final String name;
  final double distanceKm;

  NearbyRestaurantModel({
    required this.id,
    required this.name,
    required this.distanceKm,
  });

  factory NearbyRestaurantModel.fromJson(Map<String, dynamic> json) {
    return NearbyRestaurantModel(
      id: json['id'],
      name: json['restaurent_name'] ?? '',
      distanceKm: (json['distance_km'] as num).toDouble(),
    );
  }
}
class DashboardMenuItemModel {
  final int id;
  final String name;
  final String image;
  final double price;
  final double offerPrice;
  final String foodType;
  final bool isFastDelivery;
  final bool isAvailable;
  final String rating;
  bool isWishlisted; // 👈 ADD THIS


  DashboardMenuItemModel({
    required this.id,
    required this.name,
    required this.image,
    required this.price,
    required this.offerPrice,
    required this.foodType,
    this.isWishlisted = false,

    required this.isFastDelivery,
    required this.isAvailable,
    required this.rating,
  });

  factory DashboardMenuItemModel.fromJson(Map<String, dynamic> json) {
    return DashboardMenuItemModel(
      id: json['id'],
      name: json['name'] ?? '',
      image: json['image'] ?? '',
      price: double.parse(json['price']),
      offerPrice: double.parse(json['offer_price']),
      foodType: json['food_type'] ?? '',
      isFastDelivery: json['is_fast_delivery'] ?? false,
      isAvailable: json['is_available'] ?? false,
      rating: json['rating'] ?? '0.0',
      isWishlisted: json['is_wishlisted'] ?? false, // if backend sends

    );
  }
}
class DashboardMenuResponse {
  final List<NearbyRestaurantModel> nearbyRestaurants;
  final List<DashboardMenuItemModel> recommendedItems;
  final List<DashboardMenuItemModel> bestsellerItems;
  final List<DashboardMenuItemModel> fastDeliveryItems;

  DashboardMenuResponse({
    required this.nearbyRestaurants,
    required this.recommendedItems,
    required this.bestsellerItems,
    required this.fastDeliveryItems,
  });

  factory DashboardMenuResponse.fromJson(Map<String, dynamic> json) {
    return DashboardMenuResponse(
      nearbyRestaurants: (json['nearbyRestaurants'] as List)
          .map((e) => NearbyRestaurantModel.fromJson(e))
          .toList(),

      recommendedItems: (json['recommendedItems'] as List)
          .map((e) => DashboardMenuItemModel.fromJson(e))
          .toList(),

      bestsellerItems: (json['bestsellerItems'] as List)
          .map((e) => DashboardMenuItemModel.fromJson(e))
          .toList(),

      fastDeliveryItems: (json['fastDeliveryItems'] as List)
          .map((e) => DashboardMenuItemModel.fromJson(e))
          .toList(),
    );
  }
}
