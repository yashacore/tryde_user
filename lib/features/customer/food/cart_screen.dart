import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:tryde/core/constants/color_constants.dart';
import 'package:tryde/data/models/create_order_model.dart';
import 'package:tryde/features/customer/food/checkout_screen.dart';
import 'package:tryde/providers/food_provider/cart_provider.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<CartProvider>().fetchCart();
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        centerTitle: true,
        title: const Text("My Cart"),
        elevation: 0,
        backgroundColor: AppColors.foodPrimary,
        foregroundColor: Colors.white,
      ),

      body: Consumer<CartProvider>(
        builder: (context, provider, _) {
          if (provider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (provider.cart == null || provider.cart!.items.isEmpty) {
            return Center(
              child: Text("Cart is empty", style: theme.textTheme.bodyLarge),
            );
          }

          final cart = provider.cart!;

          return Column(
            children: [
              /// 🛒 CART LIST
              Expanded(
                child: ListView.builder(
                  itemCount: cart.items.length,
                  itemBuilder: (_, index) {
                    final item = cart.items[index];

                    return Container(
                      margin: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: theme.cardColor,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: isDark
                            ? []
                            : [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.05),
                                  blurRadius: 8,
                                ),
                              ],
                      ),
                      child: Row(
                        children: [
                          /// 🥘 ITEM INFO
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  item.name,
                                  style: theme.textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  "₹${item.price}",
                                  style: theme.textTheme.bodyMedium,
                                ),
                              ],
                            ),
                          ),

                          /// 🔽 QUANTITY CONTROLS
                          Container(
                            decoration: BoxDecoration(
                              color: isDark
                                  ? colorScheme.surfaceVariant
                                  : Colors.grey.shade100,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(
                              children: [
                                /// ➖
                                IconButton(
                                  onPressed: () {
                                    if (item.quantity > 1) {
                                      provider.updateCartQuantity(
                                        menuItemId: item.menuItemId,
                                        action: "decrease",
                                      );
                                    } else {
                                      provider.removeFromCart(item.menuItemId);
                                    }
                                  },
                                  icon: Icon(
                                    Icons.remove,
                                    color: colorScheme.primary,
                                  ),
                                ),

                                Text(
                                  "${item.quantity}",
                                  style: theme.textTheme.bodyLarge?.copyWith(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),

                                /// ➕
                                IconButton(
                                  onPressed: () {
                                    provider.updateCartQuantity(
                                      menuItemId: item.menuItemId,
                                      action: "increase",
                                    );
                                  },
                                  icon: Icon(
                                    Icons.add,
                                    color: colorScheme.primary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),

              /// 💰 TOTAL SECTION
              InkWell(
                onTap: () {
                  if (provider.restaurantId == null) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text("Restaurant ID missing")),
                    );
                    return;
                  }

                  final orderItems = cart.items.map((item) {
                    return OrderItem(
                      dishId: item.menuItemId,
                      dishName: item.name,
                      price: item.price,
                      quantity: item.quantity,
                    );
                  }).toList();

                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => CheckoutScreen(
                        items: orderItems,
                        restaurantId:
                            provider.restaurantId!, // ✅ correct dynamic id
                      ),
                    ),
                  );
                },

                child: Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AppColors.foodPrimary,

                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(20),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "Total: ₹${cart.totalPrice}",
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const Row(
                        children: [
                          Text(
                            "Checkout",
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(width: 6),
                          Icon(
                            Icons.arrow_forward_ios,
                            size: 16,
                            color: Colors.white,
                          ),
                        ],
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
}
