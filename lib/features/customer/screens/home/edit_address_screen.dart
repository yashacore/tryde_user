import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:tryde/core/constants/color_constants.dart';
import 'package:tryde/data/models/address_model.dart';
import 'package:tryde/providers/address_provider.dart';

class EditAddressScreen extends StatefulWidget {
  final AddressModel address;

  const EditAddressScreen({super.key, required this.address});

  @override
  State<EditAddressScreen> createState() => _EditAddressScreenState();
}

class _EditAddressScreenState extends State<EditAddressScreen> {
  final line1C = TextEditingController();
  final line2C = TextEditingController();
  final cityC = TextEditingController();
  final stateC = TextEditingController();
  final pinC = TextEditingController();

  String type = "home";

  @override
  void initState() {
    super.initState();

    /// ⭐ PREFILL DATA
    line1C.text = widget.address.line1;
    line2C.text = widget.address.line2;
    cityC.text = widget.address.city;
    stateC.text = widget.address.state;
    pinC.text = widget.address.pincode;
    type = widget.address.type;
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AddressProvider>();

    return Scaffold(
      backgroundColor: AppColors.bgGrey,
      appBar: AppBar(
        title: const Text("Edit Address"),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _input("Address Line 1", line1C),
            _input("Address Line 2", line2C),
            _input("City", cityC),
            _input("State", stateC),
            _input("Pincode", pinC),

            const SizedBox(height: 14),

            DropdownButtonFormField(
              value: type,
              decoration: const InputDecoration(labelText: "Type"),
              items: const [
                DropdownMenuItem(value: "home", child: Text("Home")),
                DropdownMenuItem(value: "work", child: Text("Work")),
              ],
              onChanged: (v) => setState(() => type = v.toString()),
            ),

            const SizedBox(height: 30),

            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                ),
                onPressed: provider.loading
                    ? null
                    : () async {
                        final success = await context
                            .read<AddressProvider>()
                            .updateAddress(
                              id: widget.address.id,
                              line1: line1C.text,
                              line2: line2C.text,
                              city: cityC.text,
                              state: stateC.text,
                              pincode: pinC.text,
                              type: type,
                            );

                        if (!mounted) return;

                        if (success) {
                          Navigator.pop(context);
                        }
                      },
                child: provider.loading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text("Update Address"),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _input(String label, TextEditingController c) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        controller: c,
        decoration: InputDecoration(
          labelText: label,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
    );
  }
}
