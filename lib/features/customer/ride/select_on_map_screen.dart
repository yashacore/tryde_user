import 'dart:math' as Math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:tryde/core/constants/color_constants.dart';
import 'package:tryde/widgets/primary_button.dart';

class SelectOnMapScreen extends StatefulWidget {
  LatLng? selectedPosition;
  SelectOnMapScreen({super.key,this.selectedPosition});

  @override
  State<SelectOnMapScreen> createState() => _SelectOnMapScreenState();
}

class _SelectOnMapScreenState extends State<SelectOnMapScreen> {
  GoogleMapController? _mapController;

  LatLng? _selectedPosition;
  bool _isLoadingLocation = true;
  String _selectedAddress = "Fetching location...";

  @override
  void initState() {
    super.initState();

    if (widget.selectedPosition != null) {
      _selectedPosition = widget.selectedPosition;
      _isLoadingLocation = false;

      WidgetsBinding.instance.addPostFrameCallback((_) {
        _getAddressFromLatLng();
      });
    } else {
      _setInitialDropLocation(); // fallback to GPS
    }
  }


  // ---------------- OFFSET CALCULATION ----------------
  LatLng _getOffsetLocation({
    required double lat,
    required double lng,
    double distanceInMeters = 2000,
    double bearing = 0,
  }) {
    const double earthRadius = 6378137;

    double bearingRad = bearing * Math.pi / 180;
    double latRad = lat * Math.pi / 180;
    double lngRad = lng * Math.pi / 180;

    double newLatRad = Math.asin(
      Math.sin(latRad) * Math.cos(distanceInMeters / earthRadius) +
          Math.cos(latRad) *
              Math.sin(distanceInMeters / earthRadius) *
              Math.cos(bearingRad),
    );

    double newLngRad = lngRad +
        Math.atan2(
          Math.sin(bearingRad) *
              Math.sin(distanceInMeters / earthRadius) *
              Math.cos(latRad),
          Math.cos(distanceInMeters / earthRadius) -
              Math.sin(latRad) * Math.sin(newLatRad),
        );

    return LatLng(
      newLatRad * 180 / Math.pi,
      newLngRad * 180 / Math.pi,
    );
  }

  @override
  Widget build(BuildContext context) {
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark, // Android
        statusBarBrightness: Brightness.light,    // iOS
      ),
    );


    return Scaffold(
      extendBodyBehindAppBar: true,

      body: _isLoadingLocation || _selectedPosition == null
          ? const Center(
        child: CircularProgressIndicator(
          color: AppColors.primary,
        ),
      )
          : Stack(
        children: [
          // ---------------- MAP ----------------
          GoogleMap(
            initialCameraPosition: CameraPosition(
              target: _selectedPosition!,
              zoom: 16.5,
            ),
            onMapCreated: (controller) {
              _mapController = controller;
            },
            onCameraMove: (pos) {
              _selectedPosition = pos.target;
            },
            onCameraIdle: _getAddressFromLatLng,
            myLocationEnabled: true,
            myLocationButtonEnabled: false,
            zoomControlsEnabled: false,
          ),
          // ---------------- BACK BUTTON ----------------
          Positioned(
            top: 20,
            left: 20,
            child: GestureDetector(
              onTap: () => Navigator.pop(context),
              child: Container(
                height: 45,
                width: 45,
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.15),
                      blurRadius: 8,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.arrow_back,
                  color: Colors.black87,
                ),
              ),
            ),
          ),


          // ---------------- PIN ----------------
          const Center(
            child: Icon(
              Icons.location_pin,
              size: 50,
              color: AppColors.primary,
            ),
          ),

          // ---------------- ADDRESS CARD ----------------
          Positioned(
            bottom: 140,
            left: 20,
            right: 20,
            child: Material(
              elevation: 5,
              borderRadius: BorderRadius.circular(16),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.place,
                        color: AppColors.primary),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        _selectedAddress,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: Colors.black87,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // ---------------- MY LOCATION BUTTON ----------------
          Positioned(
            bottom: 200,
            right: 20,
            child: FloatingActionButton(
              mini: true,
              backgroundColor: AppColors.primary,
              onPressed: _goToMyLocation,
              child: const Icon(Icons.gps_fixed,
                  color: Colors.white),
            ),
          ),

          // ---------------- CONFIRM BUTTON ----------------
          Positioned(
            bottom: 50,
            left: 20,
            right: 20,
            child: SizedBox(
              height: 55,
              child: PrimaryButton(
                title: "Confirm Location",
                onPressed: () {
                  if (_selectedPosition == null) return;

                  Navigator.pop(context, {
                    "lat": _selectedPosition!.latitude,
                    "lng": _selectedPosition!.longitude,
                    "address": _selectedAddress,
                  });
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ---------------- GET CURRENT LOCATION ----------------
  Future<void> _setInitialDropLocation() async {
    try {
      Position pos = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      LatLng dropLocation = _getOffsetLocation(
        lat: pos.latitude,
        lng: pos.longitude,
        distanceInMeters: 2000,
      );

      setState(() {
        _selectedPosition = dropLocation;
        _isLoadingLocation = false;
      });

      await _getAddressFromLatLng();
    } catch (e) {
      debugPrint(e.toString());
    }
  }

  // ---------------- GO TO MY LOCATION ----------------
  Future<void> _goToMyLocation() async {
    try {
      Position pos = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      LatLng myLoc = LatLng(pos.latitude, pos.longitude);

      _mapController?.animateCamera(
        CameraUpdate.newLatLngZoom(myLoc, 17),
      );
    } catch (e) {
      debugPrint(e.toString());
    }
  }

  // ---------------- GET ADDRESS ----------------
  Future<void> _getAddressFromLatLng() async {
    if (_selectedPosition == null) return;

    try {
      List<Placemark> placemarks = await placemarkFromCoordinates(
        _selectedPosition!.latitude,
        _selectedPosition!.longitude,
      );

      Placemark place = placemarks.first;

      setState(() {
        _selectedAddress =
        "${place.name}, ${place.locality}, ${place.administrativeArea}";
      });
    } catch (e) {
      setState(() {
        _selectedAddress = "Unable to fetch address";
      });
    }
  }
}
