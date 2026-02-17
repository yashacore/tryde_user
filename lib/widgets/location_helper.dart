import 'package:geocoding/geocoding.dart';
import 'package:flutter/foundation.dart';

class LocationHelper {
  /// Convert address string to latitude & longitude
  static Future<LatLngResult?> getLatLngFromAddress(String address) async {
    try {
      if (address.trim().isEmpty) return null;

      final locations = await locationFromAddress(address);

      if (locations.isEmpty) return null;

      final location = locations.first;

      return LatLngResult(
        latitude: location.latitude,
        longitude: location.longitude,
      );
    } catch (e) {
      debugPrint("LocationHelper error: $e");
      return null;
    }
  }
}

/// Simple DTO for Lat/Lng
class LatLngResult {
  final double latitude;
  final double longitude;

  const LatLngResult({
    required this.latitude,
    required this.longitude,
  });
}
