import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:tryde/core/constants/color_constants.dart';
import 'package:tryde/data/models/create_order_model.dart';
import 'package:tryde/data/models/restaurant_model.dart';
import 'package:tryde/features/customer/screens/home_screen.dart';
import 'package:tryde/providers/food_provider/order_provider.dart';
import 'package:tryde/providers/food_provider/restaurant_provider.dart';
import 'package:tryde/providers/profile_provider.dart';
import 'package:tryde/widgets/location_helper.dart';
import 'package:tryde/widgets/primary_button.dart';

class CheckoutScreen extends StatefulWidget {
  final List<OrderItem> items;
  final int restaurantId;

  const CheckoutScreen({
    super.key,
    required this.items,
    required this.restaurantId,
  });

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  String paymentMode = "COD";

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    double total = widget.items.fold(
      0,
      (sum, item) => sum + (item.price * item.quantity),
    );

    return Scaffold(
      backgroundColor: const Color(0xffF7F7F7),
      appBar: AppBar(
        foregroundColor: Colors.white,
        backgroundColor: AppColors.foodPrimary,
        title: const Text("Checkout"),
        centerTitle: true,
        elevation: 0,
      ),
      body: Consumer<OrderProvider>(
        builder: (context, provider, _) {
          return Stack(
            children: [
              ListView(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 120),
                children: [
                  /// 🛒 ORDER SUMMARY
                  _sectionTitle("Order Summary"),
                  const SizedBox(height: 12),
                  Card(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    elevation: 3,
                    child: Column(
                      children: widget.items.map((item) {
                        return Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 12,
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      item.dishName,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w600,
                                        fontSize: 16,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      "Qty: ${item.quantity}",
                                      style: TextStyle(
                                        color: Colors.grey.shade600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Text(
                                "₹${item.price * item.quantity}",
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 15,
                                ),
                              ),
                            ],
                          ),
                        );
                      }).toList(),
                    ),
                  ),

                  const SizedBox(height: 24),

                  /// 💳 PAYMENT MODE
                  _sectionTitle("Payment Method"),
                  const SizedBox(height: 12),
                  Card(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    elevation: 3,
                    child: RadioListTile(
                      value: "COD",
                      groupValue: paymentMode,
                      onChanged: (value) {
                        setState(() => paymentMode = value!);
                      },
                      title: const Text(
                        "Cash on Delivery",
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                      subtitle: const Text("Pay when your food arrives"),
                      secondary: const Icon(Icons.payments_outlined),
                    ),
                  ),
                ],
              ),

              /// 🔥 BOTTOM CHECKOUT BAR
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: Container(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(24),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.1),
                        blurRadius: 12,
                        offset: const Offset(0, -4),
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            "Grand Total",
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Text(
                            "₹$total",
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: theme.colorScheme.primary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      provider.isLoading
                          ? const CircularProgressIndicator()
                          : PrimaryButton(
                              color: AppColors.foodPrimary,
                              title: "Place Order",
                              onPressed: () async {
                                final profileProvider = context
                                    .read<ProfileProvider>();
                                final restaurantProvider = context
                                    .read<RestaurantProvider>();

                                final profile = profileProvider.profile;
                                final List<Restaurant> restaurants =
                                    restaurantProvider.restaurants;

                                if (profile == null ||
                                    profile.address == null) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text(
                                        "Please add delivery address",
                                      ),
                                    ),
                                  );
                                  return;
                                }

                                if (restaurants.isEmpty) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text(
                                        "Restaurant data not loaded",
                                      ),
                                    ),
                                  );
                                  return;
                                }

                                /// ✅ Select restaurant using ID
                                final Restaurant
                                restaurant = restaurants.firstWhere(
                                  (r) => r.id == widget.restaurantId,
                                  orElse: () {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text("Restaurant not found"),
                                      ),
                                    );
                                    throw Exception("Restaurant not found");
                                  },
                                );

                                /// 🔹 Delivery Lat/Lng (from user address)
                                final deliveryLatLng =
                                    await LocationHelper.getLatLngFromAddress(
                                      "${profile.address!.line}, "
                                      "${profile.address!.city}, "
                                      "${profile.address!.state}",
                                    );

                                if (deliveryLatLng == null) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text(
                                        "Unable to locate delivery address",
                                      ),
                                    ),
                                  );
                                  return;
                                }

                                /// 🔹 Create order with CORRECT lat/lng
                                final order = CreateOrderModel(
                                  restaurantId: restaurant.id,
                                  paymentMode: paymentMode,
                                  deliveryAddress: DeliveryAddress(
                                    name: profile.name,
                                    phone: profile.mobile,
                                    addressLine1: profile.address!.line,
                                    addressLine2: "",
                                    city: profile.address!.city,
                                    state: profile.address!.state,
                                    pincode: "000000",
                                  ),
                                  items: widget.items,
                                  pickupLatitude: restaurant.lat,
                                  pickupLongitude: restaurant.lng,
                                  deliveryLatitude: deliveryLatLng.latitude,
                                  deliveryLongitude: deliveryLatLng.longitude,
                                );

                                final success = await provider.createOrder(
                                  order,
                                );

                                if (success && context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text(
                                        "Order Placed Successfully",
                                      ),
                                    ),
                                  );

                                  Navigator.pushAndRemoveUntil(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => HomeScreen(),
                                    ),
                                    (route) => false,
                                  );
                                }
                              },
                            ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _sectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
    );
  }
}
