import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tryde/core/constants/color_constants.dart';
import 'package:tryde/providers/address_provider.dart';

class AddAddressScreen extends StatefulWidget {
  const AddAddressScreen({super.key});

  @override
  State<AddAddressScreen> createState() => _AddAddressScreenState();
}

class _AddAddressScreenState extends State<AddAddressScreen> {
  final _formKey = GlobalKey<FormState>();

  final line1 = TextEditingController();
  final line2 = TextEditingController();
  final city = TextEditingController();
  final state = TextEditingController();
  final pincode = TextEditingController();

  String type = "Home";

  // ======================================================
  // SAVE
  // ======================================================

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    final provider = context.read<AddressProvider>();
    final prefs = await SharedPreferences.getInstance();

    final token = prefs.getString("token");
    if (token == null) return;

    final success = await provider.addAddress(
      token: token,
      line1: line1.text.trim(),
      line2: line2.text.trim(),
      city: city.text.trim(),
      state: state.text.trim(),
      pincode: pincode.text.trim(),
      type: type,
    );

    if (!mounted) return;

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("✅ Address added successfully")),
      );

      Navigator.pop(context, true);
    } else {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(provider.error ?? "Error")));
    }
  }

  // ======================================================
  // UI
  // ======================================================

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AddressProvider>();

    return Scaffold(
      backgroundColor: AppColors.bgGrey,
      appBar: AppBar(
        title: const Text("Add Address"),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(18),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              _field("Address Line 1", line1),
              _field("Address Line 2", line2),

              Row(
                children: [
                  Expanded(child: _field("City", city)),
                  const SizedBox(width: 12),
                  Expanded(child: _field("State", state)),
                ],
              ),

              _field("Pincode", pincode, keyboard: TextInputType.number),

              const SizedBox(height: 16),

              /// ADDRESS TYPE
              DropdownButtonFormField<String>(
                value: type,
                decoration: _inputDecoration("Address Type"),
                items: const [
                  DropdownMenuItem(value: "Home", child: Text("Home")),
                  DropdownMenuItem(value: "Work", child: Text("Work")),
                  DropdownMenuItem(value: "Other", child: Text("Other")),
                ],
                onChanged: (v) => setState(() => type = v!),
              ),

              const SizedBox(height: 40),
              // Spacer(),

              /// SAVE BUTTON
              SizedBox(
                width: double.infinity,
                height: 54,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  onPressed: provider.loading ? null : _save,
                  child: provider.loading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text(
                          "Save Address",
                          style: TextStyle(fontSize: 16),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ======================================================
  // WIDGETS
  // ======================================================

  Widget _field(
    String label,
    TextEditingController controller, {
    TextInputType keyboard = TextInputType.text,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboard,
        validator: (v) => v!.isEmpty ? "Required" : null,
        decoration: _inputDecoration(label),
      ),
    );
  }

  InputDecoration _inputDecoration(String label) {
    return InputDecoration(
      labelText: label,
      filled: true,
      fillColor: AppColors.white,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
    );
  }
}
