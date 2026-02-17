import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:tryde/core/constants/color_constants.dart';
import 'package:tryde/features/customer/screens/home/edit_address_screen.dart';
import 'package:tryde/providers/address_provider.dart';
import 'add_address_screen.dart';

class AddressScreen extends StatefulWidget {
  const AddressScreen({super.key});

  @override
  State<AddressScreen> createState() => _AddressScreenState();
}

class _AddressScreenState extends State<AddressScreen> {
  @override
  void initState() {
    super.initState();

    Future.microtask(() => context.read<AddressProvider>().fetchAddresses());
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AddressProvider>();

    return Scaffold(
      backgroundColor: AppColors.bgGrey,
      appBar: AppBar(
        centerTitle: true,
        title: const Text("My Addresses"),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),

      // ================= FAB =================
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.primary,
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AddAddressScreen()),
          );
        },
        child: const Icon(Icons.add),
      ),

      // ================= BODY =================
      body: provider.loading
          ? const Center(child: CircularProgressIndicator())
          : provider.addresses.isEmpty
          ? const Center(child: Text("No addresses found"))
          : ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: provider.addresses.length,
              itemBuilder: (_, index) {
                final a = provider.addresses[index];

                return _addressCard(a);
              },
            ),
    );
  }

  // ================= CARD =================
  Widget _addressCard(address) {
    final provider = context.read<AddressProvider>();

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          /// ================= TOP ROW =================
          Row(
            children: [
              /// TYPE BADGE
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(.12),
                  borderRadius: BorderRadius.circular(30),
                ),
                child: Text(
                  address.type.toUpperCase(),
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 12,
                    color: AppColors.primary,
                  ),
                ),
              ),

              const Spacer(),

              /// DEFAULT OR BUTTON
              if (address.isDefault)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.check, size: 14, color: Colors.white),
                      SizedBox(width: 4),
                      Text(
                        "Default",
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                )
              else
                OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.primary,
                    side: const BorderSide(color: AppColors.primary),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 8,
                    ),
                  ),
                  onPressed: () async {
                    debugPrint("⭐ Set default tapped → ${address.id}");
                    await provider.setDefaultAddress(address.id);
                  },
                  child: const Text("Set Default"),
                ),
            ],
          ),

          const SizedBox(height: 14),

          /// ================= ADDRESS TEXT =================
          Text(
            address.line1,
            style: const TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: 15,
              color: AppColors.textPrimary,
            ),
          ),

          if (address.line2.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Text(
                address.line2,
                style: const TextStyle(
                  fontSize: 14,
                  color: AppColors.textSecondary,
                ),
              ),
            ),

          const SizedBox(height: 4),

          Text(
            "${address.city}, ${address.state} - ${address.pincode}",
            style: const TextStyle(fontSize: 13, color: AppColors.textLight),
          ),

          const SizedBox(height: 14),

          /// ================= ACTION BUTTONS =================
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              /// EDIT
              _circleIcon(
                icon: Icons.edit,
                color: AppColors.primary,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => EditAddressScreen(address: address),
                    ),
                  );
                },
              ),

              const SizedBox(width: 10),

              /// DELETE
              _circleIcon(
                icon: Icons.delete_outline,
                color: Colors.red,
                onTap: () async {
                  final confirm = await showDialog(
                    context: context,
                    builder: (_) => AlertDialog(
                      title: const Text("Delete Address"),
                      content: const Text(
                        "Are you sure you want to delete this address?",
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(context, false),
                          child: const Text("Cancel"),
                        ),
                        TextButton(
                          onPressed: () => Navigator.pop(context, true),
                          child: const Text("Delete"),
                        ),
                      ],
                    ),
                  );

                  if (confirm == true) {
                    await provider.deleteAddress(address.id);
                  }
                },
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _circleIcon({
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(30),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: color.withOpacity(.1),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: color, size: 20),
      ),
    );
  }
}
