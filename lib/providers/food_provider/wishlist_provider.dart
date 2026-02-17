import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tryde/data/models/wishlist_item_model.dart';

import '../../../../core/constants/api_constants.dart';

class WishlistProvider extends ChangeNotifier {
  bool isLoading = false;
  List<WishlistItemModel> wishlistItems = [];

  WishlistProvider(){
    fetchWishlist();
  }

  /// 📥 Fetch Wishlist
  Future<void> fetchWishlist() async {
    isLoading = true;
    notifyListeners();

    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token');

      final url = Uri.parse('${ApiConstants.kitchenBaseUrl}/wishlist');

      final response = await http.get(
        url,
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      debugPrint('📡 Wishlist Status: ${response.statusCode}');
      debugPrint('📡 Wishlist Response: ${response.body}');

      if (response.statusCode == 200) {
        final decoded = json.decode(response.body);
        final List list = decoded['data'];

        wishlistItems =
            list.map((e) => WishlistItemModel.fromJson(e)).toList();
      } else {
        wishlistItems = [];
      }
    } catch (e) {
      debugPrint('❌ Wishlist Error: $e');
      wishlistItems = [];
    }

    isLoading = false;
    notifyListeners();
  }
}
