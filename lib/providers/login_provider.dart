import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class LoginProvider extends ChangeNotifier {
  bool _loading = false;
  String? _error;
  bool _success = false;

  bool get loading => _loading;
  String? get error => _error;
  bool get success => _success;

  // =======================================================
  // SEND OTP METHOD
  // =======================================================

  Future<bool> sendOtp({
    required String phone,
    required BuildContext context,
  }) async {
    try {
      _loading = true;
      _error = null;
      _success = false;
      notifyListeners();

      debugPrint("🚀 sendOtp() called");
      debugPrint("📱 Phone: $phone");

      final url = Uri.parse(
        "https://api.tryde.in/auth/tryde/user/auth/send-otp",
      );

      final response = await http.post(
        url,
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({"identifier": phone}),
      );

      debugPrint("⬅️ Status: ${response.statusCode}");
      debugPrint("📦 Response: ${response.body}");

      if (response.statusCode == 200 || response.statusCode == 201) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("OTP Sent Successfully${response.body}")),
        );

        _success = true;
        return true;
      } else {
        _error = "Failed to send OTP";
        return false;
      }
    } catch (e) {
      debugPrint("❌ sendOtp error: $e");
      _error = e.toString();
      return false;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<bool> verifyOtp({required String phone, required String otp}) async {
    try {
      _loading = true;
      _error = null;
      notifyListeners();

      debugPrint("🚀 verifyOtp() called");
      debugPrint("📱 phone: $phone");
      debugPrint("🔐 otp: $otp");

      final url = Uri.parse(
        "https://api.tryde.in/auth/tryde/user/auth/verify-otp",
      );

      final res = await http.post(
        url,
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({"identifier": phone, "otp": otp}),
      );

      debugPrint("⬅️ Status: ${res.statusCode}");
      debugPrint("📦 Response: ${res.body}");

      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);

        final token = data["token"];
        final next = data["next"];
        final role = data["role"];

        final prefs = await SharedPreferences.getInstance();

        /// ✅ SAVE TOKEN
        await prefs.setString("token", token);
        await prefs.setString("role", role);

        debugPrint("✅ Token saved");
        debugPrint("➡️ next: $next");

        return true;
      }

      _error = "Invalid OTP";
      return false;
    } catch (e) {
      _error = e.toString();
      debugPrint("❌ verifyOtp error: $e");
      return false;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }
}
