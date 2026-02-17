import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:http/http.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tryde/data/models/food_model/order_model.dart';

class MyOrdersProvider extends ChangeNotifier {
  bool isLoading = false;
  List<OrderModel> orders = [];

  Future<void> fetchMyOrders() async {
    try {
      isLoading = true;
      notifyListeners();

      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token');

      final response = await http.get(
        Uri.parse('https://api.tryde.in/kitchen/orders/myorders'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final body = json.decode(response.body);
        final List data = body['data'];

        orders = data.map((e) => OrderModel.fromJson(e)).toList();
      }
    } catch (e) {
      debugPrint("Fetch Orders Error: $e");
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addReview({
    required String restaurantId,
    required String menuItemId,
    required int rating,
    required String comment,
    File? image,
  }) async {
    debugPrint("===== ADD REVIEW API START =====");

    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token');

      debugPrint("Token exists: ${token != null}");
      debugPrint("Restaurant ID: $restaurantId");
      debugPrint("Menu Item ID: $menuItemId");
      debugPrint("Rating: $rating");
      debugPrint("Comment: $comment");
      debugPrint("Image attached: ${image != null}");

      final request = MultipartRequest(
        'POST',
        Uri.parse('https://api.tryde.in/kitchen/restaurants/review'),
      );

      request.headers['Authorization'] = 'Bearer $token';

      debugPrint("Request Headers: ${request.headers}");

      request.fields.addAll({
        'restaurant_id': restaurantId,
        'menuitem_id': menuItemId,
        'rating': rating.toString(),
        'comment': comment,
      });

      debugPrint("Request Fields: ${request.fields}");

      if (image != null) {
        debugPrint("Attaching image from path: ${image.path}");

        request.files.add(
          await MultipartFile.fromPath(
            'review_image',
            image.path,
          ),
        );
      }

      debugPrint("Sending review request...");

      final response = await request.send();

      debugPrint("Response Status Code: ${response.statusCode}");

      final responseBody = await response.stream.bytesToString();
      debugPrint("Response Body: $responseBody");

      if (response.statusCode == 200 || response.statusCode == 201) {
        debugPrint("✅ Review added successfully");
      } else {
        debugPrint("❌ Failed to add review");
      }
    } catch (e, stackTrace) {
      debugPrint("🔥 Review error: $e");
      debugPrint("StackTrace: $stackTrace");
    }

    debugPrint("===== ADD REVIEW API END =====");
  }

}
