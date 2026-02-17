import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:tryde/core/constants/color_constants.dart';
import 'package:tryde/features/customer/food/cart_screen.dart';
import 'package:tryde/providers/food_provider/cart_provider.dart';
import 'package:tryde/providers/food_provider/restaurant_provider.dart';

class RestaurantScreen extends StatefulWidget {
  final int restaurantId; // ✅ ADD THIS

  final String name;

  const RestaurantScreen({super.key,
    required this.restaurantId, // ✅

    required this.name});

  @override
  State<RestaurantScreen> createState() => _RestaurantScreenState();
}

class _RestaurantScreenState extends State<RestaurantScreen> {
  int selectedIndex = 0;

  /// cart map => dishId : qty
  final Map<int, int> cart = {};

  int get totalItems => cart.values.fold(0, (sum, qty) => sum + qty);

  bool _initialCategoryLoaded = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    if (!_initialCategoryLoaded) {
      final provider = context.read<RestaurantProvider>();

      if (provider.categories.isNotEmpty) {
        _initialCategoryLoaded = true;

        WidgetsBinding.instance.addPostFrameCallback((_) {
          provider.fetchSubCategories(provider.categories[selectedIndex].id);
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,

      bottomNavigationBar: Consumer<CartProvider>(
        builder: (context, cartProvider, _) {
          final total = cartProvider.cart?.totalQuantity ?? 0;

          if (total == 0) return const SizedBox();

          return _buildCartBar(total);
        },
      ),

      body: Column(
        children: [
          _buildHeader(),
          const SizedBox(height: 12),
          buildCategoryCard(),
          Expanded(child: buildSubCategoryList()),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Stack(
      children: [
        SizedBox(
          height: 180,
          width: double.infinity,
          child: Image.network(
            "https://picsum.photos/600/400",
            fit: BoxFit.cover,
          ),
        ),

        Container(
          height: 180,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.bottomCenter,
              end: Alignment.topCenter,
              colors: [Colors.black.withOpacity(.7), Colors.transparent],
            ),
          ),
        ),

        SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.arrow_back, color: Colors.white),
                  onPressed: () => Navigator.pop(context),
                ),
                const Spacer(),
                const Icon(Icons.search, color: Colors.white),
              ],
            ),
          ),
        ),

        Positioned(
          bottom: 16,
          left: 16,
          child: Text(
            widget.name,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }

  Widget buildCategoryCard() {
    final provider = context.watch<RestaurantProvider>();
    final categories = provider.categories;

    if (categories.isEmpty) {
      return const SizedBox();
    }

    return SizedBox(
      height: 100,
      child: ListView.builder(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        scrollDirection: Axis.horizontal,
        itemCount: categories.length,
        itemBuilder: (_, index) {
          final cat = categories[index];
          final selected = selectedIndex == index;

          return GestureDetector(
            onTap: () async {
              setState(() => selectedIndex = index);

              /// ✅ Dynamic category id used here
              await context.read<RestaurantProvider>().fetchSubCategories(
                cat.id,
              );
            },
            child: Container(
              width: 95,
              margin: const EdgeInsets.only(right: 12),
              decoration: BoxDecoration(
                color: selected ? Colors.orange.withOpacity(.12) : Colors.white,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: selected ? Colors.orange : Colors.grey.shade200,
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _networkImage(cat.image, size: 50),
                  const SizedBox(height: 6),
                  Text(cat.name, style: const TextStyle(fontSize: 12)),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget buildSubCategoryList() {
    final provider = context.watch<RestaurantProvider>();
    final items = provider.subCategories;

    if (provider.isLoadingSubCategories) {
      return const Center(child: CircularProgressIndicator());
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: items.length,
      itemBuilder: (_, index) {
        final item = items[index];
        final qty = cart[item.id] ?? 0;

        return GestureDetector(
          // onTap: () {
          //   Navigator.push(
          //     context,
          //     MaterialPageRoute(
          //       builder: (_) =>
          //           DishDetailsScreen(item: item),
          //     ),
          //   );
          // },
          child: Container(
            margin: const EdgeInsets.only(bottom: 16),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(color: Colors.black.withOpacity(.05), blurRadius: 8),
              ],
            ),
            child: Row(
              children: [
                _networkImage(item.image, size: 90),
                const SizedBox(width: 12),

                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.name,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        item.description,
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ),
                ),

                qty == 0
                    ? ElevatedButton(
                        onPressed: () async {
                          await context.read<CartProvider>().addToCart(
                            menuItemId: item.id,
                            restId: widget.restaurantId,
                          );

                          await context.read<CartProvider>().fetchCart();

                        },
                        child: const Text("Add"),
                      )
                    : _buildStepper(item.id, qty),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildStepper(int id, int qty) {
    return Row(
      children: [
        IconButton(
          onPressed: () async {
            final newQty = qty - 1;

            if (newQty <= 0) {
              await context.read<RestaurantProvider>().removeFromCart(id);

              setState(() => cart.remove(id));
            } else {
              await context.read<RestaurantProvider>().updateCartQuantity(
                menuItemId: id,
                quantity: newQty,
              );

              setState(() => cart[id] = newQty);
            }
          },
          icon: const Icon(Icons.remove),
        ),
        Text("$qty"),
        IconButton(
          onPressed: () async {
            final newQty = qty + 1;

            await context.read<RestaurantProvider>().updateCartQuantity(
              menuItemId: id,
              quantity: newQty,
            );

            setState(() => cart[id] = newQty);
          },
          icon: const Icon(Icons.add),
        ),
      ],
    );
  }

  Widget _buildCartBar(int totalItems) {
    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const CartScreen()),
        );
      },
      child: Container(
        padding: const EdgeInsets.all(16),
        color: Colors.orange,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              "$totalItems items added",
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w600,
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
                Icon(Icons.arrow_forward_ios, size: 16, color: Colors.white),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _networkImage(String? url, {double size = 90, BorderRadius? radius}) {
    return ClipRRect(
      borderRadius: radius ?? BorderRadius.circular(12),
      child: (url == null || url.isEmpty)
          ? _placeholder(size)
          : Image.network(
              url,
              height: size,
              width: size,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => _placeholder(size),
            ),
    );
  }

  Widget _placeholder(double size) {
    return Container(
      height: size,
      width: size,
      color: Colors.grey.shade200,
      child: const Icon(Icons.fastfood, color: Colors.grey, size: 28),
    );
  }
}
