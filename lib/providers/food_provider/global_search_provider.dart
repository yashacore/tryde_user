import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;

import 'package:tryde/data/models/search_food_model.dart';

class GlobalSearchProvider with ChangeNotifier {
  bool isLoading = false;
  String? error;
  GlobalSearchResponse? result;

  String currentQuery = "";

  /// 🔍 SEARCH API
  Future<void> search(String query) async {
    print("🔍 [SEARCH] Raw query received: '$query'");

    if (query.trim().isEmpty) {
      print("⚠️ [SEARCH] Empty query → clearing results");
      clear();
      return;
    }

    currentQuery = query.trim();
    isLoading = true;
    error = null;

    print("🚀 [SEARCH] Starting search for: '$currentQuery'");
    notifyListeners();

    try {
      print("📦 [AUTH] Fetching token from SharedPreferences...");
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString("token");

      if (token == null) {
        print("❌ [AUTH] Token not found");
        throw Exception("User not authenticated");
      }

      print("✅ [AUTH] Token found");

      final encodedQuery = Uri.encodeQueryComponent(currentQuery);
      print("🔐 [SEARCH] Encoded query: $encodedQuery");

      final url = Uri.parse(
        "https://api.tryde.in/kitchen/userdashboard/global-search?query=$encodedQuery",
      );

      print("🌐 [API] GET $url");

      final response = await http.get(
        url,
        headers: {
          "Authorization": "Bearer $token",
          "Content-Type": "application/json",
        },
      );

      print("📡 [API] Status Code: ${response.statusCode}");
      print("📥 [API] Response Body: ${response.body}");

      if (response.statusCode == 200) {
        final json = jsonDecode(response.body);
        result = GlobalSearchResponse.fromJson(json);

        print("✅ [SEARCH] Parsed result successfully");
        print(
          "📊 [SEARCH] SubCategories count: ${result?.subCategories.length ?? 0}",
        );
      } else {
        print("❌ [API] Search failed");
        throw Exception("Global search failed (${response.statusCode})");
      }
    } catch (e, stack) {
      error = e.toString();
      print("💥 [ERROR] $error");
      print("🧵 [STACKTRACE]\n$stack");
    } finally {
      isLoading = false;
      print("🏁 [SEARCH] Search finished");
      notifyListeners();
    }
  }

  /// 🧹 CLEAR SEARCH
  void clear() {
    print("🧹 [CLEAR] Clearing search state");

    currentQuery = "";
    result = null;
    error = null;

    notifyListeners();
  }
}
