import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tryde/core/constants/api_constants.dart';
import 'package:tryde/data/models/create_order_model.dart';

class OrderProvider with ChangeNotifier {
  bool isLoading = false;

  Future<Map<String, String>> _headers() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString("token");

    return {
      "Content-Type": "application/json",
      "Authorization": "Bearer $token",
    };
  }

  Future<bool> createOrder(CreateOrderModel order) async {
    try {
      isLoading = true;
      notifyListeners();

      final url =
      Uri.parse("${ApiConstants.kitchenBaseUrl}/orders/create");

      final response = await http.post(
        url,
        headers: await _headers(),
        body: jsonEncode(order.toJson()),
      );

      debugPrint("Order Status: ${response.statusCode}");
      debugPrint("Order Body: ${response.body}");

      if (response.statusCode == 200 || response.statusCode == 201) {
        final prefs = await SharedPreferences.getInstance();

        /// 🔥 SAVE MENU ITEM IDS LOCALLY
        // final menuItemIds =
        // order.items.map((e) => e.menuItemId).toList();
        //
        // await prefs.setString(
        //   "last_order_menu_items",
        //   jsonEncode(menuItemIds),
        // );

        // debugPrint("Saved menuItemIds: $menuItemIds");
      }

      isLoading = false;
      notifyListeners();

      return response.statusCode == 200 ||
          response.statusCode == 201;
    } catch (e) {
      isLoading = false;
      notifyListeners();
      debugPrint("Order Error: $e");
      return false;
    }
  }
}
