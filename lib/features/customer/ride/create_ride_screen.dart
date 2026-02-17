import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:tryde/features/customer/ride/select_on_map_screen.dart';
import 'package:tryde/providers/ride/create_ride_provider.dart';

class CreateRideScreen extends StatelessWidget {
  const CreateRideScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => CreateRideProvider(),
      child: const _CreateRideView(),
    );
  }
}

class _CreateRideView extends StatelessWidget {
  const _CreateRideView();

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<CreateRideProvider>();

    return Scaffold(
      backgroundColor: const Color(0xFFF7F7F7),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          "Confirm Ride",
          style: TextStyle(color: Colors.black),
        ),
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: Column(
        children: [
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  _locationCard(context, provider),
                  const SizedBox(height: 16),
                  _estimateCard(provider),
                ],
              ),
            ),
          ),
          _bottomBar(context, provider),
        ],
      ),
    );
  }

  // ---------------- LOCATION CARD ----------------

  Widget _locationCard(
      BuildContext context, CreateRideProvider provider) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: _cardDecoration(),
      child: Column(
        children: [
          _locationField(
            icon: Icons.radio_button_checked,
            color: Colors.green,
            hint: "Pickup location",
            controller: provider.pickupController,
            onTap: () async {
              final result = await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) =>  SelectOnMapScreen(),
                ),
              );

              if (result != null) {
                provider.setPickupLocation(
                  address: result["address"],
                  lat: result["lat"],
                  lng: result["lng"],
                );

              }
            },
          ),
          const SizedBox(height: 14),
          _locationField(
            icon: Icons.location_on,
            color: Colors.red,
            hint: "Drop location",
            controller: provider.dropController,
            onTap: () async {
              final result = await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) =>  SelectOnMapScreen(),
                ),
              );

              if (result != null) {
                provider.setDropLocation(
                  address: result["address"],
                  lat: result["lat"],
                  lng: result["lng"],
                );


                provider.calculateEstimate();
                _showVehicleSheet(context, provider);
              }
            },
          ),
        ],
      ),
    );
  }

  // ---------------- ESTIMATE CARD ----------------

  Widget _estimateCard(CreateRideProvider provider) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: _cardDecoration(),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            "${provider.distanceKm} km • ${provider.durationMin} min",
            style: const TextStyle(color: Colors.grey),
          ),
          Text(
            "₹${provider.finalFare.toInt()}",
            style:
            const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  // ---------------- BOTTOM BAR ----------------

  Widget _bottomBar(
      BuildContext context, CreateRideProvider provider) {
    return Container(
      padding: const EdgeInsets.all(16),
      color: Colors.white,
      child: SizedBox(
        width: double.infinity,
        height: 54,
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(backgroundColor: Colors.black),
          onPressed:
          provider.isLoading ? null : () => provider.createRide(context),
          child: provider.isLoading
              ? const CircularProgressIndicator(color: Colors.white)
              : const Text("Confirm Ride"),
        ),
      ),
    );
  }

  // ---------------- VEHICLE BOTTOM SHEET ----------------

  void _showVehicleSheet(
      BuildContext context, CreateRideProvider provider) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(16),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          _vehicleTile(provider, "CAR", Icons.directions_car, 1.0),
          _vehicleTile(provider, "AUTO", Icons.local_taxi, 0.8),
          _vehicleTile(provider, "BIKE", Icons.two_wheeler, 0.6),
          const SizedBox(height: 12),
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              "Confirm ${provider.vehicleType} • ₹${provider.finalFare.toInt()}",
            ),
          )
        ]),
      ),
    );
  }

  Widget _vehicleTile(CreateRideProvider provider, String type,
      IconData icon, double multiplier) {
    final isSelected = provider.isSelected(type);
    final price = (provider.normalFare * multiplier).toInt();

    return GestureDetector(
      onTap: () => provider.selectVehicle(type, multiplier),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? Colors.black : Colors.grey.shade300,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Icon(icon),
            const SizedBox(width: 12),
            Expanded(child: Text(type)),
            Text("₹$price"),
          ],
        ),
      ),
    );
  }

  // ---------------- COMMON ----------------

  Widget _locationField({
    required IconData icon,
    required Color color,
    required String hint,
    required TextEditingController controller,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AbsorbPointer(
        child: Row(
          children: [
            Icon(icon, color: color),
            const SizedBox(width: 12),
            Expanded(
              child: TextFormField(
                controller: controller,
                decoration: InputDecoration(
                  hintText: hint,
                  border: InputBorder.none,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  BoxDecoration _cardDecoration() => BoxDecoration(
    color: Colors.white,
    borderRadius: BorderRadius.circular(20),
    boxShadow: [
      BoxShadow(
        color: Colors.black.withOpacity(0.05),
        blurRadius: 10,
      ),
    ],
  );
}
