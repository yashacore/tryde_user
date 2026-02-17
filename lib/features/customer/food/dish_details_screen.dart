import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:tryde/core/constants/color_constants.dart';
import 'package:tryde/providers/food_provider/cart_provider.dart';

class DishDetailsScreen extends StatefulWidget {
  final dynamic item; // FastDeliveryItemModel / RecommendedItemModel
  final int restaurantId; // ✅ ADD THIS


  const DishDetailsScreen({super.key, required this.item,    required this.restaurantId, // ✅
  });

  @override
  State<DishDetailsScreen> createState() => _DishDetailsScreenState();
}

class _DishDetailsScreenState extends State<DishDetailsScreen> {
  int quantity = 1;
  bool isInCart = false;
  bool isLoading = false;

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<CartProvider>();
    final item = widget.item;

    return Scaffold(
      backgroundColor: AppColors.bgGrey,
      appBar: AppBar(
        backgroundColor: AppColors.white,
        elevation: 0,
        foregroundColor: AppColors.black,
        title: const Text('Dish Details'),
      ),

      /// 🛒 Bottom Bar
      bottomNavigationBar: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (provider.cart != null &&
              provider.cart!.totalQuantity > 0)
            _cartSummaryBar(provider),

          _bottomBar(provider),
        ],
      ),

      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            /// 🖼 Image
            Image.network(
              item.image,
              height: 260,
              width: double.infinity,
              fit: BoxFit.cover,
            ),

            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  /// 🍽 Name
                  Text(
                    item.name,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                    ),
                  ),

                  const SizedBox(height: 6),

                  /// 🌶 Type
                  Text(
                    item.foodType,
                    style: TextStyle(
                      color: item.foodType == 'VEG'
                          ? Colors.green
                          : Colors.red,
                      fontWeight: FontWeight.w600,
                    ),
                  ),

                  const SizedBox(height: 12),

                  /// 💰 Price
                  Row(
                    children: [
                      Text(
                        '₹${item.offerPrice}',
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primary,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        '₹${item.price}',
                        style: const TextStyle(
                          decoration: TextDecoration.lineThrough,
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 20),

                  /// ➕➖ Quantity
                  _quantitySelector(provider, item.id),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _quantitySelector(CartProvider provider, int menuId) {
    if (!isInCart) {
      return const SizedBox(); // hide quantity selector
    }

    return Row(
      children: [
        const Text(
          'Quantity',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
        const Spacer(),

        /// ➖ Decrease
        IconButton(
          onPressed: () async {
            if (quantity > 1) {
              setState(() => quantity--);
              await provider.updateCartQuantity(
                menuItemId: menuId,
                action: "decrease",
              );
            } else {
              await provider.removeFromCart(menuId);
              setState(() {
                isInCart = false;
                quantity = 1;
              });
            }
          },
          icon: const Icon(Icons.remove_circle_outline),
        ),

        Text(quantity.toString(), style: const TextStyle(fontSize: 16)),

        /// ➕ Increase
        IconButton(
          onPressed: () async {
            setState(() => quantity++);
            await provider.updateCartQuantity(
              menuItemId: menuId,
              action: "increase",
            );
          },
          icon: const Icon(Icons.add_circle_outline),
        ),
      ],
    );
  }

  Widget _bottomBar(CartProvider provider) {
    final item = widget.item;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: const BoxDecoration(
        color: AppColors.white,
        boxShadow: [
          BoxShadow(color: Colors.black12, blurRadius: 10),
        ],
      ),
      child: Row(
        children: [
          /// 🛒 Add to Cart
          Expanded(
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              onPressed: () async {
                provider.addToCart(
                  menuItemId: item.id,
                  restId: widget.restaurantId,
                );
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Added to cart')),
                );
              },
              child: const Text(
                'Add to Cart',
                style: TextStyle(fontSize: 16),
              ),
            ),
          ),

          const SizedBox(width: 12),

          /// ➡ Proceed
          Expanded(
            child: OutlinedButton(
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 14),
                side: const BorderSide(color: AppColors.primary),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              onPressed: () {
                // TODO → Navigate to Cart / Checkout
              },
              child: const Text(
                'Proceed',
                style: TextStyle(
                  fontSize: 16,
                  color: AppColors.primary,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
  Widget _cartSummaryBar(CartProvider provider) {
    final cart = provider.cart!;

    return InkWell(
      onTap: () {
        Navigator.pushNamed(context, "/cart");
        // or MaterialPageRoute to CartScreen
      },
      child: Container(
        margin: const EdgeInsets.all(12),
        padding: const EdgeInsets.symmetric(
          horizontal: 20,
          vertical: 14,
        ),
        decoration: BoxDecoration(
          color: AppColors.primary,
          borderRadius: BorderRadius.circular(16),
          boxShadow: const [
            BoxShadow(
              color: Colors.black26,
              blurRadius: 10,
            )
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              "${cart.totalQuantity} items",
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              "₹${cart.totalPrice}",
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
            const Row(
              children: [
                Text(
                  "View Cart",
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(width: 6),
                Icon(
                  Icons.arrow_forward_ios,
                  size: 14,
                  color: Colors.white,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

}
