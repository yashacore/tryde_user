import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:provider/provider.dart';
import 'package:tryde/core/constants/color_constants.dart';
import 'package:tryde/dummy_api_data/food/provider/food_provider.dart';
import 'package:tryde/features/customer/food/dish_details_screen.dart';
import 'package:tryde/features/customer/food/restaurent_screen.dart';
import 'package:tryde/features/customer/food/static_search_bar.dart';
import 'package:tryde/providers/food_provider/restaurant_provider.dart';
import 'package:carousel_slider/carousel_slider.dart';

class FoodDashboard extends StatefulWidget {
  const FoodDashboard({super.key});

  @override
  State<FoodDashboard> createState() => _FoodDashboardState();
}

class _FoodDashboardState extends State<FoodDashboard> {
  double? _currentLat;
  double? _currentLng;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await _loadNearbyRestaurants();

      final mealProvider = context.read<MealProvider>();

      if (mealProvider.meals.isEmpty) {
        mealProvider.loadMealsByArea('Indian');
      }
    });
  }


  Future<void> _loadNearbyRestaurants() async {
    try {
      debugPrint("📍 Getting current location...");

      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        debugPrint("❌ Location service disabled");
        return;
      }

      LocationPermission permission = await Geolocator.checkPermission();

      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.deniedForever) {
        debugPrint("❌ Location permission denied forever");
        return;
      }

      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      _currentLat = position.latitude;
      _currentLng = position.longitude;

      debugPrint("✅ LAT: $_currentLat");
      debugPrint("✅ LNG: $_currentLng");

      final restaurantProvider = context.read<RestaurantProvider>();

      // ✅ Use dynamic lat/lng everywhere
      await restaurantProvider.fetchNearbyRestaurants(
        lat: _currentLat!,
        lng: _currentLng!,
      );

      await restaurantProvider.fetchFastDeliveryItems(
        lat: _currentLat!,
        lng: _currentLng!,
      );

      await restaurantProvider.fetchDashboardMenu(
        lat: _currentLat!,
        lng: _currentLng!,
      );

      await restaurantProvider.fetchRecommendedItems(
        lat: _currentLat!,
        lng: _currentLng!,
      );

      /// ✅ Load categories dynamically
      if (restaurantProvider.restaurants.isNotEmpty) {
        final firstRestaurant = restaurantProvider.restaurants.first;

        await restaurantProvider.fetchCategories(firstRestaurant.id);
      }
    } catch (e) {
      debugPrint("❌ Location error: $e");
    }
  }

  // =====================================================
  // UI (UNCHANGED)
  // =====================================================

  @override
  Widget build(BuildContext context) {
    return Consumer<RestaurantProvider>(
      builder: (context, provider, child) {
        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              /// 🔍 Search
              const SearchBarStatic(),
              const SizedBox(height: 12),

              buildOffersCarousel(),
              const SizedBox(height: 12),

              /// 📍 Nearby Restaurants
              _sectionHeader(
                title: 'Nearby Restaurants',
                subtitle: 'Based on your location',
              ),
              const SizedBox(height: 12),

              nearbyRestaurants(provider),

              const SizedBox(height: 24),

              /// 🚀 Fast Delivery
              _sectionHeader(
                title: 'Fast Delivery',
                subtitle: 'Get food quickly',
              ),
              const SizedBox(height: 12),

              _fastDeliveryItems(provider),

              const SizedBox(height: 28),

              /// 🏪 Restaurant List
              _buildTopRestaurants(context),

              const SizedBox(height: 28),

              /// ⭐ Recommended Items
              _sectionHeader(
                title: 'Recommended For You',
                subtitle: 'Handpicked items',
              ),
              const SizedBox(height: 12),

              recommendedItemsSection(),
            ],
          ),
        );
      },
    );
  }

  Widget buildOffersCarousel() {
    final List<String> bannerImages = [
      'https://images.unsplash.com/photo-1493770348161-369560ae357d?q=80&w=1170&auto=format&fit=crop',
      'https://images.unsplash.com/photo-1504754524776-8f4f37790ca0?q=80&w=1170&auto=format&fit=crop',
      'https://images.unsplash.com/photo-1512621776951-a57141f2eefd?q=80&w=1170&auto=format&fit=crop',
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        /// 🔥 Heading
        const Text(
          'Today’s Offers',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 12),

        ///     🎠 Carousel
        CarouselSlider.builder(
          itemCount: bannerImages.length,
          options: CarouselOptions(
            height: 180,
            autoPlay: true,
            autoPlayInterval: const Duration(seconds: 4),
            enlargeCenterPage: true,
            viewportFraction: 0.92,
            enableInfiniteScroll: true,
          ),
          itemBuilder: (context, index, realIndex) {
            return _carouselCard(bannerImages[index]);
          },
        ),
      ],
    );
  }

  Widget _carouselCard(String imageUrl) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 6),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.15),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: Stack(
          fit: StackFit.expand,
          children: [
            /// 🖼 Image
            Image.network(imageUrl, fit: BoxFit.cover),

            /// 🌑 Gradient Overlay
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.bottomCenter,
                  end: Alignment.topCenter,
                  colors: [Colors.black.withOpacity(0.55), Colors.transparent],
                ),
              ),
            ),

            /// 🏷 Text Content
            Positioned(
              left: 16,
              bottom: 16,
              right: 16,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  Text(
                    'Healthy & Fresh',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    'Up to 50% OFF • Fast Delivery',
                    style: TextStyle(color: Colors.white70, fontSize: 13),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget nearbyRestaurants(RestaurantProvider provider) {
    final dashboard = provider.dashboardData;

    /// 🔄 Loading state
    if (provider.isLoading && dashboard == null) {
      return const Center(child: CircularProgressIndicator());
    }

    /// ❌ No data yet
    if (dashboard == null || dashboard.nearbyRestaurants.isEmpty) {
      return const SizedBox(); // or Text("No nearby restaurants")
    }

    final list = dashboard.nearbyRestaurants;

    return SizedBox(
      height: 70,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: list.length,
        separatorBuilder: (_, __) => const SizedBox(width: 12),
        itemBuilder: (_, index) {
          final item = list[index];

          return Container(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              color: Colors.orange.shade50,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Center(
              child: Text(
                item.name,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildTopRestaurants(BuildContext context) {
    final theme = Theme.of(context);

    final restaurantProvider = context.watch<RestaurantProvider>();
    final restaurants = restaurantProvider.restaurants;

    /// ✅ loading
    if (restaurantProvider.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    /// ✅ empty
    if (restaurants.isEmpty) {
      return const Center(child: Text("No nearby restaurants found"));
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Nearby Restaurants',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: theme.colorScheme.onBackground,
          ),
        ),
        const SizedBox(height: 12),

        ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: restaurants.length,
          separatorBuilder: (_, __) => const SizedBox(height: 12),

          itemBuilder: (context, index) {
            final res = restaurants[index];

            return GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => RestaurantScreen(name: res.name,restaurantId: res.id,),
                  ),
                );
              },

              child: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: theme.colorScheme.outline.withOpacity(0.1),
                  ),
                ),

                child: Row(
                  children: [
                    Container(
                      height: 80,
                      width: 120,
                      color: Colors.grey.shade300,
                      child: const Icon(Icons.restaurant),
                    ),

                    const SizedBox(width: 12),

                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            res.name,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),

                          const SizedBox(height: 4),

                          Row(
                            children: [
                              _buildStarRating(res.rating),
                              const SizedBox(width: 4),
                              Text("(${res.totalReviews})"),
                            ],
                          ),

                          const SizedBox(height: 4),

                          Text("${res.address}, ${res.city}"),

                          const SizedBox(height: 4),

                          Text("${res.distanceKm.toStringAsFixed(1)} km away"),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildStarRating(double rating) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(5, (index) {
        if (index < rating.floor()) {
          return const Icon(Icons.star, size: 12, color: Colors.amber);
        } else if (index == rating.floor() && rating % 1 >= 0.5) {
          return const Icon(Icons.star_half, size: 12, color: Colors.amber);
        } else {
          return const Icon(Icons.star_border, size: 12, color: Colors.amber);
        }
      }),
    );
  }

  Widget recommendedItemsSection() {
    final provider = context.watch<RestaurantProvider>();

    if (provider.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (provider.items.isEmpty) {
      return const SizedBox();
    }

    return SizedBox(
      height: 210,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: provider.items.length,
        separatorBuilder: (_, __) => const SizedBox(width: 12),
        itemBuilder: (_, index) {
          final item = provider.items[index];

          return Container(
            width: 160,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.08),
                  blurRadius: 10,
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(18),
                  ),
                  child: Image.network(
                    item.image,
                    height: 110,
                    width: double.infinity,
                    fit: BoxFit.cover,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          Text(
                            '₹${item.offerPrice}',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            '₹${item.price}',
                            style: const TextStyle(
                              decoration: TextDecoration.lineThrough,
                              fontSize: 12,
                              color: Colors.grey,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _sectionHeader({required String title, String? subtitle}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: Colors.black,
          ),
        ),
        if (subtitle != null) ...[
          const SizedBox(height: 4),
          Text(
            subtitle,
            style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
          ),
        ],
      ],
    );
  }

  Widget _fastDeliveryItems(RestaurantProvider provider) {
    if (provider.items.isEmpty) {
      return const SizedBox();
    }

    return SizedBox(
      height: 210,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: provider.items.length,
        separatorBuilder: (_, __) => const SizedBox(width: 12),
        itemBuilder: (context, index) {
          final item = provider.items[index];

          return GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => DishDetailsScreen(
                    item: item,
                    restaurantId: item.restaurantId, // ✅ FIXED
                  ),
                ),
              );
            },
            child: Container(
              width: 160,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(18),
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.08),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  /// 🖼 Image
                  Stack(
                    children: [
                      ClipRRect(
                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(18),
                        ),
                        child: Image.network(
                          item.image,
                          height: 110,
                          width: double.infinity,
                          fit: BoxFit.cover,
                        ),
                      ),

                      /// ❤️ Wishlist Button
                      Positioned(
                        top: 8,
                        right: 8,
                        child: GestureDetector(
                          onTap: () {
                            context.read<RestaurantProvider>().toggleWishlist(
                              item.id,
                              item.isWishlisted,
                            );
                          },
                          child: Container(
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.2),
                                  blurRadius: 6,
                                ),
                              ],
                            ),
                            child: Icon(
                              item.isWishlisted
                                  ? Icons.favorite
                                  : Icons.favorite_border,
                              color: Colors.red,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),

                  /// 📄 Info
                  Padding(
                    padding: const EdgeInsets.all(10),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 14,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          item.foodType,
                          style: TextStyle(
                            fontSize: 12,
                            color: item.foodType == 'VEG'
                                ? Colors.green
                                : Colors.red,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            Text(
                              '₹${item.offerPrice}',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              '₹${item.price}',
                              style: const TextStyle(
                                decoration: TextDecoration.lineThrough,
                                fontSize: 12,
                                color: Colors.grey,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
