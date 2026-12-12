import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/home_controller.dart';
import '../routes/app_routes.dart';
import '../utils/app_constants.dart';

class CategoryScreen extends StatelessWidget {
  const CategoryScreen({super.key});

  static const green = Color(0xFF2E7D32);
  static const background = Color(0xFFF7F8F5);

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<HomeController>();
    final searchController = TextEditingController();
    final query = ''.obs;

    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 0,
        automaticallyImplyLeading: false,
        leadingWidth: 60,
          title: const Text(
            'Categories',
            style: TextStyle(
              color: green,
              fontSize: 23,
              fontWeight: FontWeight.bold,
            ),
          ),
      ),
      body: Obx(() {
        final categories = controller.categories.where((category) {
          final name =
          (category['name'] ?? category['category_name'] ?? 'Category')
              .toString()
              .toLowerCase();

          return name.contains(query.value.toLowerCase());
        }).toList();

        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 10),
              child: TextField(
                controller: searchController,
                onChanged: (value) => query.value = value,
                decoration: InputDecoration(
                  hintText: 'Search categories...',
                  prefixIcon: const Icon(Icons.search, color: green),
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide.none,
                  ),
                  // suffixIcon: IconButton(
                  //   icon: const Icon(Icons.close),
                  //   onPressed: () {
                  //     searchController.clear();
                  //     query.value = '';
                  //   },
                  // ),

                  suffixIcon: Obx(
                        () => query.value.isNotEmpty
                        ? IconButton(
                      icon: const Icon(
                        Icons.close,
                        color: Colors.grey,
                      ),
                      onPressed: () {
                        searchController.clear();
                        query.value = '';
                      },
                    )
                        : const SizedBox.shrink(),
                  ),
                ),
              ),
            ),
            Expanded(
              child: categories.isEmpty
                  ? const Center(child: Text('No categories found'))
                  : GridView.builder(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
                itemCount: categories.length,
                gridDelegate:
                const SliverGridDelegateWithMaxCrossAxisExtent(
                  maxCrossAxisExtent: 280,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 1.12,
                ),
                itemBuilder: (context, index) {
                  final category = categories[index];
                  final name =
                  (category['name'] ??
                      category['category_name'] ??
                      'Category')
                      .toString();

                  final imageUrl = AppConstants.getImageUrl(
                    category['image']?.toString(),
                  );

                  return InkWell(
                    borderRadius: BorderRadius.circular(18),
                    onTap: () {
                      final rawId =
                          category['id'] ?? category['category_id'];
                      final categoryId = int.tryParse(rawId.toString());

                      if (categoryId == null || categoryId <= 0) {
                        if (Get.isSnackbarOpen) {
                          Get.closeCurrentSnackbar();
                        }
                        Get.snackbar('Error', 'Invalid category ID');
                        return;
                      }

                      Get.toNamed(
                        AppRoutes.categoryProducts,
                        arguments: {
                          'categoryId': categoryId,
                          'categoryName': name,
                        },
                      );
                    },
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(18),
                      ),
                      padding: const EdgeInsets.all(8),
                      child: Column(
                        children: [
                          Expanded(
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(10),
                              child: Container(
                                width: double.infinity,
                                color: const Color(0xFFE8F5E9),
                                child: imageUrl.isEmpty
                                    ? const Icon(
                                  Icons.eco_outlined,
                                  size: 55,
                                  color: green,
                                )
                                    : CachedNetworkImage(
                                  imageUrl: imageUrl,
                                  fit: BoxFit.cover,
                                  placeholder: (_, __) =>
                                  const Center(
                                    child:
                                    CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: green,
                                    ),
                                  ),
                                  errorWidget: (_, __, ___) =>
                                  const Icon(
                                    Icons.image_not_supported,
                                    size: 45,
                                    color: green,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        );
      }),
    );
  }
}
