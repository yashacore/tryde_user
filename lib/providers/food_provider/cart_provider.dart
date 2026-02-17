import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tryde/core/constants/api_constants.dart';
import 'package:tryde/data/models/cart_item_model.dart';

class CartProvider with ChangeNotifier {
  CartModel? cart;
  bool isLoading = false;

  int? restaurantId; // ✅ store current restaurant

  // ==============================
  // 🔐 Headers
  // ==============================
  Future<Map<String, String>> _headers() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString("token");

    return {
      "Content-Type": "application/json",
      "Authorization": "Bearer $token",
    };
  }

  // ==============================
  // 🛒 FETCH CART
  // ==============================
  Future<void> fetchCart() async {
    try {
      isLoading = true;
      notifyListeners();

      final url =
      Uri.parse("${ApiConstants.kitchenBaseUrl}/cart");

      final response =
      await http.get(url, headers: await _headers());

      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        cart = CartModel.fromJson(decoded);
      } else {
        debugPrint("Cart fetch failed: ${response.body}");
      }
    } catch (e) {
      debugPrint("❌ Cart Fetch Error: $e");
    }

    isLoading = false;
    notifyListeners();
  }

  // ==============================
  // ➕ ADD TO CART
  // ==============================
  Future<void> addToCart({
    required int menuItemId,
    required int restId,
  }) async {
    try {
      /// 🚨 Prevent multi-restaurant cart
      if (restaurantId != null && restaurantId != restId) {
        debugPrint("⚠️ Different restaurant detected");
        return;
      }

      /// ✅ Save restaurant id first time
      restaurantId ??= restId;

      final url = Uri.parse(
          "${ApiConstants.kitchenBaseUrl}/cart/$menuItemId");

      final response = await http.post(
        url,
        headers: await _headers(),
      );

      debugPrint('🛒 Add cart status: ${response.statusCode}');
      debugPrint('🛒 Add cart body: ${response.body}');

      if (response.statusCode == 200 ||
          response.statusCode == 201) {
        await fetchCart();
      }
    } catch (e) {
      debugPrint('❌ Add cart error: $e');
    }
  }

  // ==============================
  // 🔁 UPDATE QUANTITY
  // ==============================
  Future<void> updateCartQuantity({
    required int menuItemId,
    required String action,
  }) async {
    try {
      final url = Uri.parse(
          "${ApiConstants.kitchenBaseUrl}/cart/quantity/$menuItemId");

      final response = await http.put(
        url,
        headers: await _headers(),
        body: jsonEncode({"action": action}),
      );

      if (response.statusCode == 200) {
        await fetchCart();
      }
    } catch (e) {
      debugPrint('❌ Update cart error: $e');
    }
  }

  // ==============================
  // ❌ REMOVE FROM CART
  // ==============================
  Future<void> removeFromCart(int menuItemId) async {
    try {
      final url = Uri.parse(
          "${ApiConstants.kitchenBaseUrl}/cart/$menuItemId");

      final response = await http.delete(
        url,
        headers: await _headers(),
      );

      if (response.statusCode == 200) {
        await fetchCart();

        /// 🧹 Clear restaurantId if cart becomes empty
        if (cart == null ||
            cart!.items.isEmpty) {
          restaurantId = null;
        }
      }
    } catch (e) {
      debugPrint('❌ Remove cart error: $e');
    }
  }

  // ==============================
  // 🧹 CLEAR CART (After Order)
  // ==============================
  void clearCartLocally() {
    cart = null;
    restaurantId = null;
    notifyListeners();
  }
}
