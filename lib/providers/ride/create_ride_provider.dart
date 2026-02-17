import 'package:flutter/material.dart';

import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';


class CreateRideProvider extends ChangeNotifier {
  final RideService _rideService = RideService();

  /// Controllers
  final pickupController = TextEditingController();
  final dropController = TextEditingController();

  /// Location
  double pickupLat = 0;
  double pickupLng = 0;
  double dropLat = 0;
  double dropLng = 0;

  /// Ride data
  double distanceKm = 0;
  int durationMin = 0;
  double normalFare = 0;
  double finalFare = 0;

  /// Enums (UI values)
  String vehicleType = "CAR";
  String vehicleSubType = "SEDAN";
  String genderPreference = "BOTH";
  String paymentMode = "CASH";
  String rideType = "NORMAL";

  double selectedMultiplier = 1.0;
  bool isLoading = false;

  // ---------------- ESTIMATION ----------------
  void calculateEstimate() {
    print("🧮 [ESTIMATE] Calculating estimate...");
    distanceKm = 6.5;
    durationMin = 20;
    normalFare = distanceKm * 20;
    finalFare = normalFare;
    notifyListeners();
  }

  // ---------------- VEHICLE ----------------
  void selectVehicle(String type, double multiplier) {
    vehicleType = type;
    selectedMultiplier = multiplier;
    finalFare = normalFare * multiplier;
    notifyListeners();
  }

  bool isSelected(String type) => vehicleType == type;

  // ---------------- CREATE RIDE ----------------
  Future<void> createRide(BuildContext context) async {
    print("🚀 [CREATE RIDE]");

    /// ✅ TEXT VALIDATION
    if (pickupController.text.isEmpty ||
        dropController.text.isEmpty) {
      _showError(context, "Pickup & Drop required");
      return;
    }

    /// ✅ LAT/LNG VALIDATION (CRITICAL)
    if (pickupLat == 0 ||
        pickupLng == 0 ||
        dropLat == 0 ||
        dropLng == 0) {
      print("❌ [VALIDATION] Lat/Lng missing");
      _showError(context, "Please select pickup & drop from map");
      return;
    }

    isLoading = true;
    notifyListeners();

    /// ✅ BACKEND-SAFE ENUM VALUES
    final requestBody = {
      "pickup_address": pickupController.text,
      "pickup_lat": pickupLat,
      "pickup_lng": pickupLng,
      "drop_address": dropController.text,
      "drop_lat": dropLat,
      "drop_lng": dropLng,
      "distance_km": distanceKm,
      "duration_min": durationMin,
      "normal_fare": normalFare,
      "final_fare": finalFare,

      // ✅ EXACT MATCH WITH POSTMAN
      "vehicle_type": "car",
      "vehicle_sub_type": "sedan",
      "is_ride_share": false,
      "gender_preference": "both",
      "payment_mode": "cash",
      "ride_type": "instant",
    };

    print("📦 [REQUEST BODY]");
    requestBody.forEach((k, v) => print("   $k : $v"));

    try {
      await _rideService.createRide(requestBody);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Ride created successfully")),
      );
    } catch (e) {
      print("🔥 [API ERROR] $e");
      _showError(context, "Failed to create ride");
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  // ---------------- LOCATION SETTERS ----------------
  void setPickupLocation({
    required String address,
    required double lat,
    required double lng,
  }) {
    pickupController.text = address;
    pickupLat = lat;
    pickupLng = lng;
    notifyListeners();
  }

  void setDropLocation({
    required String address,
    required double lat,
    required double lng,
  }) {
    dropController.text = address;
    dropLat = lat;
    dropLng = lng;
    notifyListeners();
  }

  void _showError(BuildContext context, String msg) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  void dispose() {
    pickupController.dispose();
    dropController.dispose();
    super.dispose();
  }
}

class RideService {
  Future<bool> createRide(Map<String, dynamic> body) async {
    print("🔐 [SERVICE] Fetching user token...");

    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString("token");

    if (token == null) {
      print("❌ [AUTH] User token not found");
      throw Exception("User not logged in");
    }

    print("✅ [AUTH] Token found");

    print("🌐 [HTTP] POST /api/ride/create");
    print("📦 [HTTP BODY] ${jsonEncode(body)}");

    final response = await http.post(
      Uri.parse("https://api.tryde.in/rider/tryde/userRide/create-ride"),
      headers: {
        "Content-Type": "application/json",
        "Authorization": "Bearer $token",
      },
      body: jsonEncode(body),
    );

    print("⬅️ [HTTP] Status Code: ${response.statusCode}");
    print("📨 [HTTP] Response Body: ${response.body}");

    if (response.statusCode == 201) {
      print("🎉 [SERVICE] Ride created successfully");
      return true;
    } else {
      final data = jsonDecode(response.body);
      print("❌ [SERVICE ERROR] ${data["message"]}");
      throw Exception(data["message"] ?? "Failed to create ride");
    }
  }
}
