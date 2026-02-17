import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tryde/core/constants/api_constants.dart';
import 'package:tryde/data/models/category_model.dart';
import 'package:tryde/data/models/fast_delivery_model.dart';
import 'package:tryde/data/models/recommended_item_model.dart';
import 'package:tryde/data/models/restaurant_model.dart';
import 'package:tryde/data/models/sub_category_model.dart';

import '../../data/models/DashboardMenuItemModel.dart';

class RestaurantProvider with ChangeNotifier {
  List<Restaurant> restaurants = [];
  bool isLoading = false;
  List<RestaurantCategory> categories = [];
  bool isLoadingCategories = false;
  List<SubCategory> subCategories = [];
  bool isLoadingSubCategories = false;
  List<FastDeliveryItemModel> items = [];
  DashboardMenuResponse? dashboardData;

  Future<void> fetchNearbyRestaurants({
    required double lat,
    required double lng,
  }) async {
    try {
      isLoading = true;
      notifyListeners();

      debugPrint("========== 🍽 FETCH RESTAURANTS START ==========");

      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString("token");

      debugPrint("🔐 Token: $token");

      final url = Uri.parse(
        "https://api.tryde.in/kitchen/restaurants/nearby?lat=$lat&lng=$lng",
      );

      debugPrint("🌍 URL: $url");

      final response = await http.get(
        url,
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $token",
        },
      );

      debugPrint("📡 Status: ${response.statusCode}");
      debugPrint("📡 Response: ${response.body}");

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        restaurants = (data['restaurants'] as List)
            .map((e) => Restaurant.fromJson(e))
            .toList();

        debugPrint("✅ Restaurants count: ${restaurants.length}");
      } else {
        throw Exception("Failed to fetch restaurants");
      }
    } catch (e) {
      debugPrint("❌ Restaurant Error: $e");
      rethrow;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }


  Future<void> fetchCategories(int restaurantId) async {
    try {
      debugPrint("========== 🍽 FETCH CATEGORIES START ==========");

      isLoadingCategories = true;
      notifyListeners();

      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString("token");


      final url = Uri.parse(
        "https://api.tryde.in/kitchen/categories/$restaurantId",
      );

      debugPrint("🌍 URL: $url");

      final response = await http.get(
        url,
        headers: {
          "Content-Type": "application/json",
        },
      );

      debugPrint("📡 Status: ${response.statusCode}");
      debugPrint("📡 Response: ${response.body}");

      if (response.statusCode == 200) {
        final List data = jsonDecode(response.body);

        categories =
            data.map((e) => RestaurantCategory.fromJson(e)).toList();

        debugPrint("✅ Categories count: ${categories.length}");
      } else {
        throw Exception("Failed to fetch categories");
      }
    } catch (e) {
      debugPrint("❌ Category error: $e");
      rethrow;
    } finally {
      isLoadingCategories = false;
      notifyListeners();
    }
  }

  Future<void> fetchSubCategories(int categoryId) async {
    try {
      debugPrint("========== 🍛 FETCH SUB CATEGORIES ==========");

      isLoadingSubCategories = true;
      notifyListeners();


      final url = Uri.parse(
        "https://api.tryde.in/kitchen/subcategories/$categoryId/sub-categories",
      );

      final response = await http.get(
        url,
        headers: {
          "Content-Type": "application/json",
        },
      );

      debugPrint("📡 ${response.body}");

      if (response.statusCode == 200) {
        final List data = jsonDecode(response.body);

        subCategories =
            data.map((e) => SubCategory.fromJson(e)).toList();
      }
    } catch (e) {
      debugPrint("❌ SubCategory error: $e");
    } finally {
      isLoadingSubCategories = false;
      notifyListeners();
    }
  }


  Future<void> addToCart(int menuItemId) async {
    try {
      debugPrint("🛒 ADD TO CART START");

      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString("token");

      debugPrint("🔑 Token: $token");

      final url = Uri.parse(
        "https://api.tryde.in/kitchen/cart/$menuItemId",
      );

      debugPrint("🌍 URL: $url");

      final response = await http.post(
        url,
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $token",
        },
      );

      debugPrint("📦 Status: ${response.statusCode}");
      debugPrint("📦 Body: ${response.body}");

      if (response.statusCode == 200 || response.statusCode == 201) {
        debugPrint("✅ Item added to cart");
      } else {
        throw Exception("Failed to add cart");
      }
    } catch (e) {
      debugPrint("❌ Cart error: $e");
      rethrow;
    }
  }

  Future<void> updateCartQuantity({
    required int menuItemId,
    required int quantity,
  }) async {
    try {
      debugPrint("🛒 UPDATE CART START");

      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString("token");

      final url = Uri.parse(
        "http://localhost:5555/cart/quantity/$menuItemId",
      );

      debugPrint("🌍 URL: $url");
      debugPrint("📦 Qty: $quantity");

      final response = await http.put(
        url,
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $token",
        },
        body: jsonEncode({
          "quantity": quantity,
        }),
      );

      debugPrint("📦 Status: ${response.statusCode}");
      debugPrint("📦 Body: ${response.body}");

      if (response.statusCode != 200) {
        throw Exception("Failed to update quantity");
      }

      debugPrint("✅ Cart updated");
    } catch (e) {
      debugPrint("❌ Update cart error: $e");
      rethrow;
    }
  }
  Future<void> removeFromCart(int menuItemId) async {
    try {
      debugPrint("🗑 REMOVE CART START");

      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString("token");

      final url = Uri.parse(
        "http://10.0.2.2:5555/cart/$menuItemId", // ⚠️ emulator fix
      );

      debugPrint("🌍 URL: $url");

      final response = await http.delete(
        url,
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $token",
        },
      );

      debugPrint("📦 Status: ${response.statusCode}");
      debugPrint("📦 Body: ${response.body}");

      if (response.statusCode != 200) {
        throw Exception("Failed to remove item");
      }

      debugPrint("✅ Item removed from cart");
    } catch (e) {
      debugPrint("❌ Remove cart error: $e");
      rethrow;
    }
  }


  Future<void> fetchFastDeliveryItems({
    required double lat,
    required double lng,
  }) async {
    isLoading = true;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString("token");
    final url =
    Uri.parse('https://api.tryde.in/kitchen/userdashboard/fast-delivery-items?lat=$lat&lng=$lng');

    try {
      final response = await http.get(url,      headers: {
        "Content-Type": "application/json",
        "Authorization": "Bearer $token",
      }, );

      if (response.statusCode == 200) {
        final decoded = json.decode(response.body);

        final List list = decoded['data'];
        items = list
            .map((e) => FastDeliveryItemModel.fromJson(e))
            .toList();
      }
    } catch (e) {
      debugPrint('Fast Delivery Error: $e');
    }

    isLoading = false;
    notifyListeners();
  }

  Future<void> fetchDashboardMenu({
    required double lat,
    required double lng,
  }) async {
    isLoading = true;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString("token");
    final url = Uri.parse(
      'https://api.tryde.in/kitchen/userdashboard/dashboardmenuitems?lat=$lat&lng=$lng',
    );

    try {
      final response = await http.get(url,     headers: {
        "Content-Type": "application/json",
        "Authorization": "Bearer $token",
      },);

      if (response.statusCode == 200) {
        final decoded = json.decode(response.body);
        dashboardData = DashboardMenuResponse.fromJson(decoded);
      }
    } catch (e) {
      debugPrint('Dashboard API Error: $e');
    }

    isLoading = false;
    notifyListeners();
  }

  List<RecommendedItemModel> recomdedItems = [];

  Future<void> fetchRecommendedItems({
    required double lat,
    required double lng,
  }) async {
    isLoading = true;
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token'); // make sure key is correct

    final url = Uri.parse(
      'https://api.tryde.in/kitchen/userdashboard/recommended-items?lat=$lat&lng=$lng',
    );

    try {
      final response = await http.get(
        url,
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final decoded = json.decode(response.body);
        final List list = decoded['data'];

        recomdedItems = list
            .map((e) => RecommendedItemModel.fromJson(e))
            .toList();
      } else {
        debugPrint('API Error: ${response.body}');
      }
    } catch (e) {
      debugPrint('Recommended Items Error: $e');
    }

    isLoading = false;
    notifyListeners();
  }


  Future<void> toggleWishlist(int menuId, bool isCurrentlyWishlisted) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token');

      final url =
      Uri.parse('${ApiConstants.kitchenBaseUrl}/wishlist/$menuId');

      late http.Response response;

      if (!isCurrentlyWishlisted) {
        /// ➕ ADD TO WISHLIST
        response = await http.post(
          url,
          headers: {
            'Authorization': 'Bearer $token',
            'Content-Type': 'application/json',
          },
        );
      } else {
        /// ❌ REMOVE FROM WISHLIST
        response = await http.delete(
          url,
          headers: {
            'Authorization': 'Bearer $token',
            'Content-Type': 'application/json',
          },
        );
      }

      debugPrint('❤️ Wishlist status: ${response.statusCode}');
      debugPrint('❤️ Wishlist body: ${response.body}');

      /// ✅ Success rules
      final addSuccess =
          !isCurrentlyWishlisted &&
              (response.statusCode == 200 ||
                  response.statusCode == 201 ||
                  (response.statusCode == 400 &&
                      response.body.contains('already in wishlist')));

      final removeSuccess =
          isCurrentlyWishlisted && response.statusCode == 200;

      if (addSuccess || removeSuccess) {
        /// 🔁 Fast Delivery items
        for (var item in items) {
          if (item.id == menuId) {
            item.isWishlisted = !isCurrentlyWishlisted;
            break;
          }
        }

        /// 🔁 Recommended items
        for (var item in recomdedItems) {
          if (item.id == menuId) {
            item.isWishlisted = !isCurrentlyWishlisted;
            break;
          }
        }

        notifyListeners();
      }
    } catch (e) {
      debugPrint('❌ Wishlist exception: $e');
    }
  }


}
