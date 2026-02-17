import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class UserProfileProvider extends ChangeNotifier {
  bool isLoading = false;
  String? error;
  UserProfile? profile;

  Future<void> getMyProfile() async {
    try {
      isLoading = true;
      error = null;
      notifyListeners();

      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString("token");

      final res = await http.get(
        Uri.parse(
            "https://api.tryde.in/auth/tryde/user/auth/getMyProfile"),
        headers: {
          "Authorization": "Bearer $token",
          "Content-Type": "application/json",
        },
      );

      if (res.statusCode == 200) {
        final jsonData = jsonDecode(res.body);
        profile = UserProfile.fromJson(jsonData["data"]);
      } else {
        error = "Failed to fetch profile";
      }

      isLoading = false;
      notifyListeners();
    } catch (e) {
      isLoading = false;
      error = e.toString();
      notifyListeners();
    }
  }
}


class UserProfile {
  final int id;
  final String name;
  final String email;
  final String mobile;
  final String role;
  final String? profileImage;
  final String line;
  final String city;
  final String state;

  UserProfile({
    required this.id,
    required this.name,
    required this.email,
    required this.mobile,
    required this.role,
    this.profileImage,
    required this.line,
    required this.city,
    required this.state,
  });

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    final addressMap = json["address"] != null
        ? Map<String, dynamic>.from(
      jsonDecode(json["address"]),
    )
        : {};

    return UserProfile(
      id: json["id"],
      name: json["name"] ?? "",
      email: json["email"] ?? "",
      mobile: json["mobile"] ?? "",
      role: json["role"] ?? "",
      profileImage: json["profile_image"],
      line: addressMap["line"] ?? "",
      city: addressMap["city"] ?? "",
      state: addressMap["state"] ?? "",
    );
  }
}
