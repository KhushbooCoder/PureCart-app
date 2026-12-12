import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/home_controller.dart';
import '../controllers/product_controller.dart';

import '../widgets/product_cart.dart';
import 'home_screen.dart';


class ProductsScreen extends StatefulWidget {
  final bool openFilterOnStart;

  const ProductsScreen({super.key, this.openFilterOnStart = false});

  @override
  State<ProductsScreen> createState() => _ProductsScreenState();
}

class _ProductsScreenState extends State<ProductsScreen> {
  late final HomeController _home;
  late final ProductsController _controller;
  final TextEditingController _searchController = TextEditingController();

  // Recent searches ke liye
  final FocusNode _searchFocus = FocusNode();
  Timer? _recentDebounce;

  @override
  void initState() {
    super.initState();

    _home = Get.find<HomeController>();
    _controller = Get.put(ProductsController());

    // Search box focus hone/hatne par recent searches show/hide
    _searchFocus.addListener(() {
      if (mounted) setState(() {});
    });

    // Products abhi tak load nahi hue ho to load karo
    if (_home.allProducts.isEmpty && !_home.isLoading.value) {
      _home.loadHomeData();
    }

    if (widget.openFilterOnStart) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _showFilterSheet();
      });
    }
  }

  @override
  void dispose() {
    _recentDebounce?.cancel();
    _searchFocus.dispose();
    _searchController.dispose();
    // Screen band hone par search/filter reset ho jaye
    Get.delete<ProductsController>();
    super.dispose();
  }

  // ---------------- RECENT SEARCH LOGIC ----------------

  // Recent searches tab dikhengi jab box focus me ho aur khali ho
  bool get _showRecentSearches =>
      _searchFocus.hasFocus && _searchController.text.trim().isEmpty;

  void _onSearchChanged(String value) {
    _controller.setSearch(value);
    setState(() {}); // clear (X) button ke liye

    // Type karke ruk gaye to recent me save (search screen jaisa)
    _recentDebounce?.cancel();
    final text = value.trim();
    if (text.length < 2) return;

    _recentDebounce = Timer(
      const Duration(milliseconds: 800),
          () => _home.addRecentSearch(text),
    );
  }

  void _submitSearch(String value) {
    final text = value.trim();
    if (text.isEmpty) return;

    _recentDebounce?.cancel();
    _controller.setSearch(text);
    _home.addRecentSearch(text);
    _searchFocus.unfocus();
  }

  void _selectRecent(String item) {
    _searchController.text = item;
    _searchController.selection = TextSelection.fromPosition(
      TextPosition(offset: item.length),
    );
    _submitSearch(item);
    setState(() {});
  }

  void _clearSearchField() {
    _recentDebounce?.cancel();
    _searchController.clear();
    _controller.clearSearch();
    setState(() {});
  }

  Widget _buildRecentSearches() {
    return Obx(() {
      if (_home.recentSearches.isEmpty) {
        return const Center(
          child: Text(
            'Search for products',
            style: TextStyle(color: Colors.grey, fontSize: 15),
          ),
        );
      }

      return ListView(
        padding: const EdgeInsets.symmetric(horizontal: 18),
        children: [
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Your Recent Searches',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
              ),
              TextButton(
                onPressed: _home.clearRecentSearches,
                child: const Text(
                  'Clear All',
                  style: TextStyle(color: HomeScreen.green),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ..._home.recentSearches.map(
                (item) => ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.history, color: Colors.grey),
              title: Text(item),
              trailing: IconButton(
                onPressed: () => _home.removeRecentSearch(item),
                icon: const Icon(Icons.close, size: 19, color: Colors.grey),
              ),
              onTap: () => _selectRecent(item),
            ),
          ),
        ],
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: HomeScreen.background,
      body: Column(
        children: [
          _buildHeader(),
          Expanded(
            child: _showRecentSearches
                ? _buildRecentSearches()
                : Obx(() {
              final loading = _home.isProductsLoading.value &&
                  _home.allProducts.isEmpty;

              if (loading) {
                return const Padding(
                  padding: EdgeInsets.fromLTRB(8, 16, 8, 0),
                  child: ProductGridShimmer(),
                );
              }

              final products = _controller.visibleProducts;

              if (products.isEmpty) {
                return _buildEmptyState();
              }

              return RefreshIndicator(
                onRefresh: _home.loadHomeData,
                color: HomeScreen.green,
                child: _buildGrid(products),
              );
            }),
          ),
        ],
      ),
    );
  }

  // ---------------- HEADER ----------------
  Widget _buildHeader() {
    const textColor = Color(0xFF1F2937);

    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [Colors.white, Color(0xFFE8F5E9), Color(0xFFA5D6A7)],
        ),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(28),
          bottomRight: Radius.circular(28),
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 6, 16, 12),
          child: Column(
            children: [
              // Back button (left) + centered title
              SizedBox(
                height: 43,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    const Text(
                      'All Products',
                      style: TextStyle(
                        fontSize: 23,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF27833B),
                      ),
                    ),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: SizedBox(
                        height: 43,
                        width: 43,
                        child: InkWell(
                          onTap: () => Get.back(),
                          borderRadius: BorderRadius.circular(10),
                          child: Container(
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: const Color(0xFFEAF0EB),
                              ),
                            ),
                            child: const Icon(
                              Icons.arrow_back_rounded,
                              color: textColor,
                              size: 18,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: Container(
                      height: 44,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(30),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.06),
                            blurRadius: 20,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: TextField(
                        controller: _searchController,
                        focusNode: _searchFocus,
                        textInputAction: TextInputAction.search,
                        onChanged: _onSearchChanged,
                        onSubmitted: _submitSearch,
                        style: const TextStyle(fontSize: 14),
                        decoration: InputDecoration(
                          hintText: 'Search products...',
                          hintStyle: const TextStyle(
                            fontSize: 12,
                            color: Colors.grey,
                          ),
                          prefixIcon: const Icon(
                            Icons.search,
                            color: HomeScreen.green,
                            size: 20,
                          ),
                          suffixIcon: _searchController.text.isEmpty
                              ? null
                              : IconButton(
                            icon: const Icon(Icons.close, size: 18),
                            onPressed: _clearSearchField,
                          ),
                          border: InputBorder.none,
                          contentPadding:
                          const EdgeInsets.symmetric(vertical: 12),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Obx(() {
                    final count = _controller.activeFilterCount;

                    return Stack(
                      clipBehavior: Clip.none,
                      children: [
                        Material(
                          color: Colors.white,
                          shape: const CircleBorder(),
                          child: SizedBox(
                            width: 39,
                            height: 39,
                            child: IconButton(
                              padding: EdgeInsets.zero,
                              constraints: const BoxConstraints(),
                              onPressed: _showFilterSheet,
                              icon: const Icon(
                                Icons.tune,
                                color: HomeScreen.green,
                                size: 18,
                              ),
                              tooltip: 'Filter & Sort',
                            ),
                          ),
                        ),
                        if (count > 0)
                          Positioned(
                            right: -2,
                            top: -2,
                            child: Container(
                              padding: const EdgeInsets.all(4),
                              decoration: const BoxDecoration(
                                color: HomeScreen.orange,
                                shape: BoxShape.circle,
                              ),
                              child: Text(
                                '$count',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                  height: 1,
                                ),
                              ),
                            ),
                          ),
                      ],
                    );
                  }),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  // // ---------------- GRID ----------------
  // Widget _buildGrid(List<dynamic> products) {
  //   return LayoutBuilder(
  //     builder: (context, constraints) {
  //       const spacing = 12.0;
  //       const horizontalPadding = 8.0;
  //
  //       final width = constraints.maxWidth - horizontalPadding * 2;
  //       final cols = width >= 900 ? 4 : (width >= 600 ? 3 : 2);
  //       final itemWidth = (width - spacing * (cols - 1)) / cols;
  //
  //       final infoHeight = ProductCard.infoHeightFor(context);
  //       final imageHeight = itemWidth * 0.85;
  //
  //       return GridView.builder(
  //         // Kam products hone par bhi pull-to-refresh chale
  //         physics: const AlwaysScrollableScrollPhysics(),
  //         padding: const EdgeInsets.fromLTRB(
  //           horizontalPadding,
  //           16,
  //           horizontalPadding,
  //           24,
  //         ),
  //         itemCount: products.length,
  //         gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
  //           crossAxisCount: cols,
  //           crossAxisSpacing: spacing,
  //           mainAxisSpacing: 16,
  //           mainAxisExtent: imageHeight + infoHeight,
  //         ),
  //         itemBuilder: (context, index) {
  //           final product = Map<String, dynamic>.from(products[index] as Map);
  //
  //           return ProductCard(
  //             key: ValueKey(product['id']),
  //             product: product,
  //             infoHeight: infoHeight,
  //           );
  //         },
  //       );
  //     },
  //   );
  // }


  Widget _buildGrid(List<dynamic> products) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final screenWidth = constraints.maxWidth;

        final horizontalPadding = screenWidth < 360
            ? 8.0
            : screenWidth < 600
            ? 12.0
            : 20.0;

        final spacing = screenWidth < 360 ? 8.0 : 14.0;

        final availableWidth =
            screenWidth - (horizontalPadding * 2);

        // Adaptive columns
        final maxCardWidth = screenWidth >= 600 ? 220.0 : 200.0;

        final cols = ((availableWidth + spacing) /
            (maxCardWidth + spacing))
            .floor()
            .clamp(2, 5);

        final itemWidth =
            (availableWidth - spacing * (cols - 1)) / cols;

        final infoHeight = ProductCard.infoHeightFor(context);
        final imageHeight = itemWidth * 0.85;

        return GridView.builder(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: EdgeInsets.fromLTRB(
            horizontalPadding,
            12,
            horizontalPadding,
            24,
          ),
          itemCount: products.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: cols,
            crossAxisSpacing: spacing,
            mainAxisSpacing: 16,
            mainAxisExtent: imageHeight + infoHeight,
          ),
          itemBuilder: (context, index) {
            final product =
            Map<String, dynamic>.from(products[index] as Map);

            return ProductCard(
              key: ValueKey(product['id']),
              product: product,
              infoHeight: infoHeight,
            );
          },
        );
      },
    );
  }


  // ---------------- EMPTY STATE ----------------
  Widget _buildEmptyState() {
    final hasSearchOrFilter = _controller.searchQuery.value.trim().isNotEmpty ||
        _controller.activeFilterCount > 0;

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      children: [
        const SizedBox(height: 80),
        Icon(
          hasSearchOrFilter
              ? Icons.search_off
              : Icons.shopping_basket_outlined,
          size: 55,
          color: Colors.grey,
        ),
        const SizedBox(height: 10),
        Text(
          hasSearchOrFilter
              ? 'No products found'
              : 'No products available right now.',
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 16, color: Colors.grey),
        ),
        if (hasSearchOrFilter) ...[
          const SizedBox(height: 12),
          Center(
            child: TextButton(
              onPressed: () {
                _recentDebounce?.cancel();
                _searchController.clear();
                _controller.clearSearch();
                _controller.clearAllFilters();
                setState(() {});
              },
              child: const Text(
                'Clear search & filters',
                style: TextStyle(color: HomeScreen.green),
              ),
            ),
          ),
        ],
        if (_home.errorMessage.value.isNotEmpty) ...[
          const SizedBox(height: 12),
          Text(
            _home.errorMessage.value,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.red, fontSize: 12),
          ),
          Center(
            child: TextButton.icon(
              onPressed: _home.loadHomeData,
              icon: const Icon(Icons.refresh),
              label: const Text('Try Again'),
              style: TextButton.styleFrom(foregroundColor: HomeScreen.green),
            ),
          ),
        ],
      ],
    );
  }

  // ---------------- FILTER BOTTOM SHEET ----------------
  void _showFilterSheet() {
    _controller.loadDraftFromApplied();

    Get.bottomSheet(
      SafeArea(
        child: Material(
          color: Colors.white,
          borderRadius: const BorderRadius.vertical(
            top: Radius.circular(26),
          ),
          clipBehavior: Clip.antiAlias,
          child: Container(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(context).size.height * 0.85,
            ),
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
            child: Obx(() {
              final categories = _home.categories.toList();

              final categoryItems = <DropdownMenuItem<int?>>[
                const DropdownMenuItem<int?>(
                  value: null,
                  child: Text('All Categories'),
                ),
              ];

              for (final category in categories) {
                final rawId = category['id'] ?? category['category_id'];
                final categoryId = int.tryParse(rawId?.toString() ?? '');
                if (categoryId == null) continue;

                final name = (category['name'] ??
                    category['category_name'] ??
                    'Category')
                    .toString();

                categoryItems.add(
                  DropdownMenuItem<int?>(value: categoryId, child: Text(name)),
                );
              }

              // Agar saved category list me nahi hai to dropdown crash na kare
              final selectedCategory = categoryItems
                  .any((e) => e.value == _controller.draftCategoryId.value)
                  ? _controller.draftCategoryId.value
                  : null;

              return SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Filter Products',
                          style: TextStyle(
                            fontSize: 21,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF1F2937),
                          ),
                        ),
                        IconButton(
                          onPressed: () => Get.back(),
                          icon: const Icon(Icons.close),
                        ),
                      ],
                    ),
                    const Divider(height: 20),

                    const Text(
                      'Category',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 10),
                    DropdownButtonFormField<int?>(
                      value: selectedCategory,
                      isExpanded: true,
                      decoration: InputDecoration(
                        hintText: 'Select Category',
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 12,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      items: categoryItems,
                      onChanged: (value) {
                        _controller.draftCategoryId.value = value;
                      },
                    ),

                    const SizedBox(height: 20),

                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text(
                        'In Stock Only',
                        style: TextStyle(fontWeight: FontWeight.w500),
                      ),
                      subtitle: const Text('Show only available products'),
                      activeThumbColor: HomeScreen.green,
                      value: _controller.draftInStock.value,
                      onChanged: (value) {
                        _controller.draftInStock.value = value;
                      },
                    ),

                    const Divider(height: 20),

                    const Text(
                      'Sort By',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 10),
                    DropdownButtonFormField<String>(
                      value: _controller.draftSort.value,
                      isExpanded: true,
                      decoration: InputDecoration(
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 12,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      items: ProductsController.sortOptions
                          .map(
                            (option) => DropdownMenuItem<String>(
                          value: option,
                          child: Text(option),
                        ),
                      )
                          .toList(),
                      onChanged: (value) {
                        if (value != null) {
                          _controller.draftSort.value = value;
                        }
                      },
                    ),

                    const SizedBox(height: 25),

                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: _controller.clearDraft,
                            style: OutlinedButton.styleFrom(
                              foregroundColor: HomeScreen.green,
                              side: const BorderSide(color: HomeScreen.green),
                              padding:
                              const EdgeInsets.symmetric(vertical: 15),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: const Text(
                              'Clear All',
                              style: TextStyle(fontWeight: FontWeight.w600),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: ElevatedButton(
                            onPressed: () {
                              _controller.applyDraft();
                              Get.back();
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: HomeScreen.green,
                              foregroundColor: Colors.white,
                              elevation: 0,
                              padding:
                              const EdgeInsets.symmetric(vertical: 15),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: const Text(
                              'Apply Filters',
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            }),
          ),
        ),
      ),
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
    );
  }
}