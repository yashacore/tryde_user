class Restaurant {
  final int id;
  final String name;
  final String description;
  final double lat;
  final double lng;
  final String address;
  final String city;
  final String state;
  final double rating;
  final int totalReviews;
  final double distanceKm;

  Restaurant({
    required this.id,
    required this.name,
    required this.description,
    required this.lat,
    required this.lng,
    required this.address,
    required this.city,
    required this.state,
    required this.rating,
    required this.totalReviews,
    required this.distanceKm,
  });

  factory Restaurant.fromJson(Map<String, dynamic> json) {
    return Restaurant(
      id: json['id'],
      name: json['restaurent_name'] ?? '',
      description: json['description'] ?? '',
      lat: double.parse(json['latitude']),
      lng: double.parse(json['longitude']),
      address: json['address'] ?? '',
      city: json['city']?.trim() ?? '',
      state: json['state']?.trim() ?? '',
      rating: double.parse(json['rating'].toString()),
      totalReviews: json['total_reviews'] ?? 0,
      distanceKm: (json['distance_km'] as num).toDouble(),
    );
  }
}
