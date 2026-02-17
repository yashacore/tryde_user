import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:tryde/data/models/search_food_model.dart';
import 'package:tryde/providers/food_provider/global_search_provider.dart';

class GlobalSearchScreen extends StatefulWidget {
  const GlobalSearchScreen({super.key});

  @override
  State<GlobalSearchScreen> createState() => _GlobalSearchScreenState();
}

class _GlobalSearchScreenState extends State<GlobalSearchScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffF7F7F7),
      appBar: AppBar(
        elevation: 0,
        title: const Text("Search"),
      ),
      body: Column(
        children: [
          _buildSearchField(),
          Expanded(child: _buildResultList()),
        ],
      ),
    );
  }

  // 🔍 Stylish Search Field
  Widget _buildSearchField() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: TextField(
          controller: _searchController,
          textInputAction: TextInputAction.search,

          // 🔥 THIS is why onChanged "wasn't working"
          onChanged: (value) {
            setState(() {}); // rebuild to update suffixIcon

            if (value.isEmpty) {
              context.read<GlobalSearchProvider>().clear();
            }
          },

          onSubmitted: (value) {
            context.read<GlobalSearchProvider>().search(value);
          },

          decoration: InputDecoration(
            hintText: "Search food, category...",
            prefixIcon: const Icon(Icons.search),

            // ❌ Clear button
            suffixIcon: _searchController.text.isNotEmpty
                ? IconButton(
              icon: const Icon(Icons.close),
              onPressed: () {
                _searchController.clear();
                context.read<GlobalSearchProvider>().clear();
                setState(() {});
              },
            )
                : null,

            border: InputBorder.none,
            contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          ),
        ),
      ),
    );
  }

  // 📄 Result List
  Widget _buildResultList() {
    return Consumer<GlobalSearchProvider>(
      builder: (_, provider, __) {
        if (provider.isLoading) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }

        if (provider.error != null) {
          return Center(
            child: Text(
              provider.error!,
              style: const TextStyle(color: Colors.red),
            ),
          );
        }

        final subCategories = provider.result?.subCategories ?? [];

        if (subCategories.isEmpty) {
          return const _EmptySearchState();
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: subCategories.length,
          itemBuilder: (_, index) {
            return _SubCategoryCard(item: subCategories[index]);
          },
        );
      },
    );
  }
}
class _SubCategoryCard extends StatelessWidget {
  final SubCategory item;

  const _SubCategoryCard({required this.item});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 10,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: const BorderRadius.horizontal(
              left: Radius.circular(16),
            ),
            child: Image.network(
              item.image,
              width: 90,
              height: 90,
              fit: BoxFit.cover,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.name,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    item.description,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: Colors.grey.shade600),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 12),
        ],
      ),
    );
  }
}
class _EmptySearchState extends StatelessWidget {
  const _EmptySearchState();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: const [
          Icon(Icons.search_off, size: 64, color: Colors.grey),
          SizedBox(height: 12),
          Text(
            "Search for something tasty 🍕",
            style: TextStyle(fontSize: 16, color: Colors.grey),
          ),
        ],
      ),
    );
  }
}
