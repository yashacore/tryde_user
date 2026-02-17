import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../providers/profile_provider.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool isEditing = false;
  File? _profileImage;

  final ImagePicker _picker = ImagePicker();

  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final phoneController = TextEditingController();
  final addressLineController = TextEditingController();
  final cityController = TextEditingController();
  final stateController = TextEditingController();

  String gender = "Male";

  // ======================================================
  // INIT → FETCH PROFILE + PREFILL
  // ======================================================

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    final provider = context.read<ProfileProvider>();
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString("token");

    if (token == null) return;

    await provider.getMyProfile(token);

    final user = provider.profile;

    if (user == null) return;

    /// ⭐ PREFILL CONTROLLERS
    nameController.text = user.name;
    phoneController.text = user.mobile;
    emailController.text = user.email ?? '';

    addressLineController.text = user.address.line;
    cityController.text = user.address.city;
    stateController.text = user.address.state;

    setState(() {});
  }

  // ======================================================
  // SAVE PROFILE
  // ======================================================

  Future<void> _saveProfile() async {
    final provider = context.read<ProfileProvider>();

    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString("token");

    if (token == null) return;

    final success = await provider.completeProfile(
      token: token,
      name: nameController.text,
      gender: gender,
      dob: "2002-02-20",
      line: addressLineController.text,
      city: cityController.text,
      state: stateController.text,
      image: _profileImage,
    );

    if (!mounted) return;

    if (success) {
      setState(() => isEditing = false);

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("✅ Profile Updated")));
    }
  }

  // ======================================================
  // UI (same as your design)
  // ======================================================

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ProfileProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text("My Profile")),
      body: provider.loading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  _input("Full Name", nameController, isEditing),
                  _input("Email", emailController, isEditing),
                  _input("Phone", phoneController, false),
                  _input("Address Line", addressLineController, isEditing),
                  _input("City", cityController, isEditing),
                  _input("State", stateController, isEditing),
                ],
              ),
            ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(16),
        child: ElevatedButton(
          onPressed: () {
            if (!isEditing) {
              setState(() => isEditing = true);
            } else {
              _saveProfile();
            }
          },
          child: Text(isEditing ? "Save Changes" : "Edit Profile"),
        ),
      ),
    );
  }

  Widget _input(String title, TextEditingController controller, bool enabled) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        controller: controller,
        enabled: enabled,
        decoration: InputDecoration(labelText: title),
      ),
    );
  }
}
