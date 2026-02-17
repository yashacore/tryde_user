import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:tryde/data/models/profile_model.dart';

class ProfileProvider extends ChangeNotifier {
  bool loading = false;
  String? error;
  UserProfile? profile;

  final String baseUrl = "https://api.tryde.in";

  Future<bool> completeProfile({
    required String token,
    required String name,
    required String gender,
    required String dob,
    required String line,
    required String city,
    required String state,
    File? image,
  }) async {
    try {
      loading = true;
      error = null;
      notifyListeners();

      final uri = Uri.parse("$baseUrl/auth/tryde/user/auth/complete-profile");

      final request = http.MultipartRequest("POST", uri);

      request.headers["Authorization"] = "Bearer $token";

      /// ⭐ VERY IMPORTANT — stringify manually first
      final addressString = jsonEncode({
        "line": line,
        "city": city,
        "state": state,
      });

      request.fields["name"] = name;
      request.fields["gender"] = gender.toLowerCase();
      request.fields["dob"] = dob;

      /// ⭐ send STRING only
        request.fields["address"] = addressString;

      if (image != null) {
        request.files.add(
          await http.MultipartFile.fromPath("profile_image", image.path),
        );
      }

      final response = await request.send();
      final body = await response.stream.bytesToString();

      debugPrint("📦 Profile API response: $body");

      loading = false;
      notifyListeners();

      return response.statusCode == 200;
    } catch (e) {
      loading = false;
      error = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> getMyProfile(String token) async {
    try {
      loading = true;
      notifyListeners();

      final res = await http.get(
        Uri.parse("$baseUrl/auth/tryde/user/auth/getMyProfile"),
        headers: {
          "Authorization": "Bearer $token",
          "Content-Type": "application/json",
        },
      );

      debugPrint("📦 getMyProfile: ${res.body}");

      if (res.statusCode == 200) {
        final json = jsonDecode(res.body);

        final response = ProfileResponse.fromJson(jsonDecode(res.body));
        profile = response.data;

        loading = false;
        notifyListeners();
        return true;
      }

      error = "Failed to load profile";
      loading = false;
      notifyListeners();
      return false;
    } catch (e) {
      error = e.toString();
      loading = false;
      notifyListeners();
      return false;
    }
  }
}
