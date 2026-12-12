import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/home_controller.dart';
import '../utils/app_constants.dart';
import 'home_screen.dart';
import 'product_details_screen.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final HomeController controller = Get.find<HomeController>();

  final TextEditingController searchController = TextEditingController();
  final FocusNode searchFocusNode = FocusNode();

  @override
  void initState() {
    super.initState();

    searchController.clear();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      controller.clearSearch();
    });
  }

  @override
  void dispose() {
    searchController.dispose();
    searchFocusNode.dispose();
    super.dispose();
  }

  void searchProduct(String value) {
    if (value.trim().isEmpty) return;

    searchController.text = value;
    searchController.selection = TextSelection.fromPosition(
      TextPosition(offset: searchController.text.length),
    );

    controller.searchNow(value);
    searchFocusNode.unfocus();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 10, 12, 12),
              child: Row(
                children: [
                  Container(
                    height: 43,
                    width: 43,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: const Color(0xFFEAF0EB)),
                    ),
                    child: IconButton(
                      padding: EdgeInsets.zero,
                      onPressed: () {
                        searchController.clear();
                        controller.clearSearch();
                        Get.back();
                      },
                      icon: const Icon(
                        Icons.arrow_back_rounded,
                        size: 18,
                      ),
                    ),
                  ),

                  const SizedBox(width: 12),

                  Expanded(
                    child: TextField(
                      controller: searchController,
                      focusNode: searchFocusNode,
                      autofocus: true,
                      textInputAction: TextInputAction.search,
                      onChanged: (value) {
                        controller.searchProducts(value);
                        setState(() {});
                      },
                      onSubmitted: searchProduct,
                      decoration: InputDecoration(
                        hintText: 'Search products...',
                        prefixIcon: const Icon(
                          Icons.search,
                          color: HomeScreen.green,
                        ),
                        suffixIcon: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (searchController.text.isNotEmpty)
                              IconButton(
                                onPressed: () {
                                  searchController.clear();

                                  controller.clearSearch();

                                  setState(() {});

                                  searchFocusNode.requestFocus();
                                },
                                icon: const Icon(Icons.close),
                              ),

                            IconButton(
                              onPressed: () {},
                              icon: const Icon(
                                Icons.mic_none,
                                color: HomeScreen.green,
                              ),
                            ),
                          ],
                        ),
                        filled: true,
                        fillColor: const Color(0xFFF5F6F5),
                        contentPadding: const EdgeInsets.symmetric(
                          vertical: 14,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            Expanded(
              child: Obx(() {
                final query = controller.searchQuery.value.trim();

                if (query.isEmpty) {
                  return _buildRecentSearches();
                }

                if (controller.isSearching.value) {
                  return const Center(
                    child: CircularProgressIndicator(
                      color: HomeScreen.green,
                    ),
                  );
                }

                if (controller.searchErrorMessage.value.isNotEmpty) {
                  return Center(
                    child: Text(
                      controller.searchErrorMessage.value,
                      style: const TextStyle(color: Colors.red),
                    ),
                  );
                }

                if (controller.filteredSearchProducts.isEmpty) {
                  return const Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.search_off,
                          size: 55,
                          color: Colors.grey,
                        ),
                        SizedBox(height: 10),
                        Text(
                          'No products found',
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.grey,
                          ),
                        ),
                      ],
                    ),
                  );
                }

                return _buildProductResults();
              }),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRecentSearches() {
    return Obx(() {
      if (controller.recentSearches.isEmpty) {
        return const Center(
          child: Text(
            'Search for products',
            style: TextStyle(
              color: Colors.grey,
              fontSize: 15,
            ),
          ),
        );
      }

      return ListView(
        padding: const EdgeInsets.symmetric(horizontal: 18),
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Your Recent Searches',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                ),
              ),
              TextButton(
                onPressed: controller.clearRecentSearches,
                child: const Text(
                  'Clear All',
                  style: TextStyle(color: HomeScreen.green),
                ),
              ),
            ],
          ),

          const SizedBox(height: 8),

          ...controller.recentSearches.map(
                (item) => ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(
                Icons.history,
                color: Colors.grey,
              ),
              title: Text(item),
              trailing: IconButton(
                onPressed: () => controller.removeRecentSearch(item),
                icon: const Icon(
                  Icons.close,
                  size: 19,
                  color: Colors.grey,
                ),
              ),
              onTap: () {
                searchController.text = item;
                searchProduct(item);
              },
            ),
          ),
        ],
      );
    });
  }

  Widget _buildProductResults() {
    return ListView.separated(
      padding: const EdgeInsets.symmetric(
        horizontal: 14,
        vertical: 4,
      ),
      itemCount: controller.filteredSearchProducts.length,
      separatorBuilder: (context, index) {
        return const Divider(
          height: 1,
          thickness: 0.7,
          color: Color(0xFFEEEEEE),
        );
      },
      itemBuilder: (context, index) {
        final product = controller.filteredSearchProducts[index];

        final name = (
            product['name'] ??
                product['product_name'] ??
                'Product'
        ).toString();

        final imageUrl = AppConstants.getImageUrl(
          product['image']?.toString(),
        );

        return Material(
          color: Colors.white,
          child: InkWell(
            onTap: () {
              Get.to(
                    () => ProductDetailsScreen(product: product),
              );
            },
            child: Padding(
              padding: const EdgeInsets.symmetric(
                vertical: 9,
                horizontal: 2,
              ),
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Container(
                      width: 48,
                      height: 48,
                      color: const Color(0xFFF5F6F5),
                      child: imageUrl.isEmpty
                          ? const Icon(
                        Icons.shopping_basket_outlined,
                        color: HomeScreen.green,
                        size: 25,
                      )
                          : CachedNetworkImage(
                        imageUrl: imageUrl,
                        fit: BoxFit.cover,
                        placeholder: (context, url) {
                          return const Center(
                            child: SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: HomeScreen.green,
                              ),
                            ),
                          );
                        },
                        errorWidget: (context, url, error) {
                          return const Icon(
                            Icons.image_not_supported_outlined,
                            color: HomeScreen.green,
                          );
                        },
                      ),
                    ),
                  ),

                  const SizedBox(width: 12),

                  Expanded(
                    child: Text(
                      name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: Color(0xFF333333),
                      ),
                    ),
                  ),

                  const SizedBox(width: 8),

                  const Icon(
                    Icons.north_west,
                    size: 17,
                    color: Color(0xFFBDBDBD),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
