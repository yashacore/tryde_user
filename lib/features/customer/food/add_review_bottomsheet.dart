import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:tryde/data/models/food_model/order_model.dart';
import 'package:tryde/providers/food_provider/my_order_provider.dart';

class AddReviewSheet extends StatefulWidget {
  final OrderModel order;
  const AddReviewSheet({super.key, required this.order});

  @override
  State<AddReviewSheet> createState() => _AddReviewSheetState();
}

class _AddReviewSheetState extends State<AddReviewSheet> {
  int rating = 5;
  final commentController = TextEditingController();
  File? reviewImage;

  Future<void> pickImage() async {
    final picked =
    await ImagePicker().pickImage(source: ImageSource.gallery);
    if (picked != null) {
      setState(() => reviewImage = File(picked.path));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: 16,
        right: 16,
        top: 16,
        bottom: MediaQuery.of(context).viewInsets.bottom + 16,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Add Review",
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),

          /// Rating
          Row(
            children: List.generate(5, (index) {
              return IconButton(
                onPressed: () => setState(() => rating = index + 1),
                icon: Icon(
                  index < rating ? Icons.star : Icons.star_border,
                  color: Colors.amber,
                ),
              );
            }),
          ),

          /// Comment
          TextField(
            controller: commentController,
            maxLines: 3,
            decoration: const InputDecoration(
              hintText: "Write your experience...",
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),

          /// Image picker
          Row(
            children: [
              ElevatedButton.icon(
                onPressed: pickImage,
                icon: const Icon(Icons.image),
                label: const Text("Add Image"),
              ),
              const SizedBox(width: 12),
              if (reviewImage != null)
                const Icon(Icons.check_circle, color: Colors.green),
            ],
          ),

          const SizedBox(height: 16),

          /// Submit
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                submitReview(context);
              },
              child: const Text("Submit Review"),
            ),
          ),
        ],
      ),
    );
  }

  void submitReview(BuildContext context) {
    debugPrint("===== SUBMIT REVIEW START =====");

    debugPrint("Order ID: ${widget.order.orderId}");
    debugPrint("Restaurant ID: ${widget.order.restaurantId}");

    debugPrint("Order items raw: ${widget.order.items}");
    debugPrint("Order items length: ${widget.order.items.length}");

    if (widget.order.items.isEmpty) {
      debugPrint("❌ No order items found. Cannot submit review.");

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Menu items not available for this order"),
        ),
      );
      return;
    }

    final firstItem = widget.order.items.first;

    debugPrint("First menu item ID: ${firstItem.menuItemId}");
    debugPrint("Rating: $rating");
    debugPrint("Comment: ${commentController.text}");
    debugPrint("Image selected: ${reviewImage != null}");

    debugPrint("===== CALLING ADD REVIEW API =====");

    context.read<MyOrdersProvider>().addReview(
      restaurantId: widget.order.restaurantId.toString(),
      menuItemId: firstItem.menuItemId.toString(),
      rating: rating,
      comment: commentController.text,
      image: reviewImage,
    );

    debugPrint("===== REVIEW SUBMITTED =====");

    Navigator.pop(context);
  }


}
