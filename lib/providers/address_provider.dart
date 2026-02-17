import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tryde/data/models/address_model.dart';

class AddressProvider extends ChangeNotifier {
  final String baseUrl = "https://api.tryde.in/auth";

  bool loading = false;
  String? error;

  // =========================================================
  // ADD ADDRESS
  // =========================================================
  Future<bool> addAddress({
    required String token,
    required String line1,
    required String line2,
    required String city,
    required String state,
    required String pincode,
    required String type,
  }) async {
    try {
      loading = true;
      error = null;
      notifyListeners();

      final uri = Uri.parse("$baseUrl/tryde/user/add-address");

      final response = await http.post(
        uri,
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $token",
        },
        body: jsonEncode({
          "line1": line1,
          "line2": line2,
          "city": city,
          "state": state,
          "pincode": pincode,
          "type": type.toLowerCase(),
        }),
      );

      debugPrint("📦 Add address response: ${response.body}");

      loading = false;
      notifyListeners();

      if (response.statusCode == 200 || response.statusCode == 201) {
        return true;
      } else {
        error = "Failed to add address";
        return false;
      }
    } catch (e) {
      loading = false;
      error = e.toString();
      notifyListeners();
      return false;
    }
  }

  List<AddressModel> addresses = [];

  // ================= FETCH =================
  Future<void> fetchAddresses() async {
    try {
      debugPrint("═══════════════════════════════");
      debugPrint("🚀 fetchAddresses() called");

      loading = true;
      error = null;
      notifyListeners();

      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString("token");

      debugPrint("🔑 Token: $token");

      final uri = Uri.parse("$baseUrl/tryde/user/getAllAddresses");

      debugPrint("➡️ URL: $uri");

      final headers = {
        "Authorization": "Bearer $token",
        "Content-Type": "application/json",
      };

      debugPrint("📨 Headers: $headers");

      final response = await http.get(uri, headers: headers);

      debugPrint("⬅️ Status Code: ${response.statusCode}");
      debugPrint("⬅️ Raw Body: ${response.body}");

      final body = jsonDecode(response.body);

      debugPrint("📦 Parsed JSON: $body");

      // =============================
      // SUCCESS
      // =============================
      if (response.statusCode == 200 && body["success"] == true) {
        addresses = (body["data"] as List)
            .map((e) => AddressModel.fromJson(e))
            .toList();

        debugPrint("✅ Addresses loaded: ${addresses.length}");

        for (var a in addresses) {
          debugPrint("📍 ${a.line1}, ${a.city}");
        }
      }
      // =============================
      // API FAILED
      // =============================
      else {
        error = body["msg"] ?? "Failed to fetch addresses";

        debugPrint("❌ API Error: $error");
      }
    } catch (e, s) {
      error = e.toString();

      debugPrint("🔥 Exception in fetchAddresses()");
      debugPrint("❌ Error: $e");
      debugPrint("🧵 Stack: $s");
    }

    loading = false;
    notifyListeners();

    debugPrint("🏁 fetchAddresses() finished");
    debugPrint("═══════════════════════════════");
  }

  Future<bool> setDefaultAddress(int id) async {
    debugPrint("═══════════════════════════════");
    debugPrint("🚀 setDefaultAddress() STARTED");
    debugPrint("📍 Address ID: $id");

    try {
      loading = true;
      error = null;
      notifyListeners();

      /// ================= PREFS =================
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString("token");

      debugPrint("🔑 Token: $token");

      if (token == null) {
        debugPrint("❌ Token missing");
        error = "Token not found";
        return false;
      }

      /// ================= URL =================
      final uri = Uri.parse("$baseUrl/tryde/user/setDefaultAddress/$id");

      debugPrint("➡️ PUT URL: $uri");

      /// ================= HEADERS =================
      final headers = {
        "Authorization": "Bearer $token",
        "Content-Type": "application/json",
      };

      debugPrint("📨 Headers: $headers");

      /// ================= API CALL =================
      final response = await http.patch(uri, headers: headers);

      debugPrint("⬅️ Status Code: ${response.statusCode}");
      debugPrint("⬅️ Raw Body: ${response.body}");

      /// ================= SUCCESS =================
      if (response.statusCode == 200) {
        debugPrint("✅ Default address updated successfully");

        debugPrint("🔄 Refreshing address list...");
        await fetchAddresses();
        debugPrint("✅ Address list refreshed");

        debugPrint("🏁 setDefaultAddress() FINISHED SUCCESS");
        return true;
      }

      /// ================= FAILED =================
      debugPrint("❌ Failed to update default address");
      error = "Failed to set default";
      return false;
    } catch (e, s) {
      debugPrint("❌ Exception in setDefaultAddress()");
      debugPrint("Error: $e");
      debugPrint("Stack: $s");

      error = e.toString();
      return false;
    } finally {
      loading = false;
      notifyListeners();

      debugPrint("═══════════════════════════════");
    }
  }

  Future<bool> deleteAddress(int id) async {
    debugPrint("═══════════════════════════════");
    debugPrint("🗑 deleteAddress() STARTED");
    debugPrint("📍 Address ID: $id");

    try {
      loading = true;
      error = null;
      notifyListeners();

      /// ================= TOKEN =================
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString("token");

      debugPrint("🔑 Token: $token");

      if (token == null) {
        error = "Token missing";
        debugPrint("❌ Token not found");
        return false;
      }

      /// ================= URL =================
      final uri = Uri.parse(
        "https://api.tryde.in/auth/tryde/user/deleteAddress/$id",
      );

      debugPrint("➡️ DELETE URL: $uri");

      /// ================= HEADERS =================
      final headers = {
        "Authorization": "Bearer $token",
        "Content-Type": "application/json",
      };

      debugPrint("📨 Headers: $headers");

      /// ================= API CALL =================
      final response = await http.delete(uri, headers: headers);

      debugPrint("⬅️ Status Code: ${response.statusCode}");
      debugPrint("⬅️ Raw Body: ${response.body}");

      /// ================= SUCCESS =================
      if (response.statusCode == 200) {
        debugPrint("✅ Address deleted successfully");

        /// ⭐ refresh list automatically
        debugPrint("🔄 Refreshing address list...");
        await fetchAddresses();

        debugPrint("🏁 deleteAddress() FINISHED SUCCESS");
        return true;
      }

      /// ================= FAILED =================
      error = "Delete failed";
      debugPrint("❌ Delete failed");
      return false;
    } catch (e, s) {
      debugPrint("❌ Exception in deleteAddress()");
      debugPrint("Error: $e");
      debugPrint("Stack: $s");

      error = e.toString();
      return false;
    } finally {
      loading = false;
      notifyListeners();
      debugPrint("═══════════════════════════════");
    }
  }

  Future<bool> updateAddress({
    required int id,
    required String line1,
    required String line2,
    required String city,
    required String state,
    required String pincode,
    required String type,
  }) async {
    debugPrint("═══════════════════════════════");
    debugPrint("✏️ updateAddress() called");
    debugPrint("📍 Address ID: $id");

    try {
      loading = true;
      error = null;
      notifyListeners();

      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString("token");

      debugPrint("🔑 Token: $token");

      final uri = Uri.parse("$baseUrl/tryde/user/updateAddress/$id");

      debugPrint("➡️ PUT URL: $uri");

      final body = {
        "line1": line1,
        "line2": line2,
        "city": city,
        "state": state,
        "pincode": pincode,
        "type": type,
      };

      debugPrint("📦 Body: $body");

      final response = await http.patch(
        uri,
        headers: {
          "Authorization": "Bearer $token",
          "Content-Type": "application/json",
        },
        body: jsonEncode(body),
      );

      debugPrint("⬅️ Status: ${response.statusCode}");
      debugPrint("⬅️ Raw: ${response.body}");

      if (response.statusCode == 200) {
        debugPrint("✅ Address updated");

        await fetchAddresses(); // refresh list
        return true;
      }

      error = "Update failed";
      return false;
    } catch (e, s) {
      debugPrint("❌ Exception: $e");
      debugPrint("$s");

      error = e.toString();
      return false;
    } finally {
      loading = false;
      notifyListeners();
    }
  }
}
