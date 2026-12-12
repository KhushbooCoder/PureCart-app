// import 'package:flutter/material.dart';
//
// class CategoryProductsScreen extends StatefulWidget {
//   const CategoryProductsScreen({super.key});
//
//   @override
//   State<CategoryProductsScreen> createState() => _CategoryProductsScreenState();
// }
//
// class _CategoryProductsScreenState extends State<CategoryProductsScreen> {
//   @override
//   Widget build(BuildContext context) {
//     return const Placeholder();
//   }
// }
//
// import 'package:cached_network_image/cached_network_image.dart';
// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
//
// import '../services/home_service.dart';
// import '../utils/app_constants.dart';
// import 'product_details_screen.dart';
//
// class CategoryProductsScreen extends StatefulWidget {
//   final int categoryId;
//   final String categoryName;
//
//   const CategoryProductsScreen({
//     super.key,
//     required this.categoryId,
//     required this.categoryName,
//   });
//
//   @override
//   State<CategoryProductsScreen> createState() => _CategoryProductsScreenState();
// }
//
// class _CategoryProductsScreenState extends State<CategoryProductsScreen> {
//   final HomeService _homeService = HomeService();
//
//   final List<dynamic> _products = [];
//   bool _isLoading = true;
//   String _error = '';
//
//   @override
//   void initState() {
//     super.initState();
//     _loadProducts();
//   }
//
//   Future<void> _loadProducts() async {
//     setState(() {
//       _isLoading = true;
//       _error = '';
//     });
//
//     try {
//       final response = await _homeService.getProductsByCategory(
//         widget.categoryId,
//       );
//
//       if (response['success'] == true) {
//         _products
//           ..clear()
//           ..addAll(response['data'] as List? ?? []);
//       } else {
//         _error = response['message']?.toString() ?? 'Failed to load products.';
//       }
//     } catch (e) {
//       _error = 'Failed to load products. Please try again.';
//     } finally {
//       if (mounted) {
//         setState(() => _isLoading = false);
//       }
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: const Color(0xFFF7F8F5),
//       appBar: AppBar(
//         title: Text(widget.categoryName),
//         backgroundColor: Colors.white,
//         foregroundColor: const Color(0xFF2E7D32),
//         elevation: 0,
//       ),
//       body: _isLoading
//           ? const Center(
//               child: CircularProgressIndicator(color: Color(0xFF2E7D32)),
//             )
//           : _error.isNotEmpty
//           ? Center(
//               child: Column(
//                 mainAxisSize: MainAxisSize.min,
//                 children: [
//                   Text(_error),
//                   const SizedBox(height: 12),
//                   ElevatedButton(
//                     onPressed: _loadProducts,
//                     child: const Text('Try Again'),
//                   ),
//                 ],
//               ),
//             )
//           : _products.isEmpty
//           ? const Center(child: Text('No products in this category.'))
//           : RefreshIndicator(
//               onRefresh: _loadProducts,
//               child: GridView.builder(
//                 padding: const EdgeInsets.all(16),
//                 itemCount: _products.length,
//                 gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
//                   crossAxisCount: 2,
//                   crossAxisSpacing: 12,
//                   mainAxisSpacing: 12,
//                   childAspectRatio: 0.68,
//                 ),
//                 itemBuilder: (context, index) {
//                   final product = _products[index];
//
//                   final name = product['name']?.toString() ?? 'Product';
//
//                   final imageUrl = AppConstants.getImageUrl(
//                     product['image']?.toString(),
//                   );
//
//                   final price =
//                       double.tryParse(product['price']?.toString() ?? '') ?? 0;
//
//                   final discount =
//                       double.tryParse(product['discount']?.toString() ?? '') ??
//                       0;
//
//                   final stock =
//                       int.tryParse(product['stock']?.toString() ?? '') ?? 0;
//
//                   // Backend discount amount hai, percentage nahi.
//                   final finalPrice = (price - discount).clamp(0.0, price);
//
//                   return InkWell(
//                     borderRadius: BorderRadius.circular(18),
//                     onTap: () {
//                       Get.to(() => ProductDetailsScreen(product: product));
//                     },
//                     child: Container(
//                       decoration: BoxDecoration(
//                         color: Colors.white,
//                         borderRadius: BorderRadius.circular(18),
//                       ),
//                       clipBehavior: Clip.antiAlias,
//                       child: Column(
//                         crossAxisAlignment: CrossAxisAlignment.start,
//                         children: [
//                           Expanded(
//                             child: SizedBox(
//                               width: double.infinity,
//                               child: imageUrl.isEmpty
//                                   ? const Icon(
//                                       Icons.shopping_basket_outlined,
//                                       size: 40,
//                                     )
//                                   : CachedNetworkImage(
//                                       imageUrl: imageUrl,
//                                       fit: BoxFit.cover,
//                                       errorWidget: (context, url, error) =>
//                                           const Icon(
//                                             Icons.broken_image_outlined,
//                                             size: 40,
//                                           ),
//                                     ),
//                             ),
//                           ),
//                           Padding(
//                             padding: const EdgeInsets.all(10),
//                             child: Column(
//                               crossAxisAlignment: CrossAxisAlignment.start,
//                               children: [
//                                 Text(
//                                   name,
//                                   maxLines: 2,
//                                   overflow: TextOverflow.ellipsis,
//                                   style: const TextStyle(
//                                     fontWeight: FontWeight.bold,
//                                   ),
//                                 ),
//                                 const SizedBox(height: 6),
//                                 Text(
//                                   '₹${finalPrice.toStringAsFixed(0)}',
//                                   style: const TextStyle(
//                                     fontSize: 18,
//                                     fontWeight: FontWeight.bold,
//                                     color: Color(0xFF2E7D32),
//                                   ),
//                                 ),
//                                 Text(
//                                   stock > 0
//                                       ? 'In stock: $stock'
//                                       : 'Out of stock',
//                                   style: TextStyle(
//                                     color: stock > 0
//                                         ? Colors.green
//                                         : Colors.red,
//                                   ),
//                                 ),
//                               ],
//                             ),
//                           ),
//                         ],
//                       ),
//                     ),
//                   );
//                 },
//               ),
//             ),
//     );
//   }
// }



// import 'package:cached_network_image/cached_network_image.dart';
// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
//
// import '../services/home_service.dart';
// import '../utils/app_constants.dart';
// import 'product_details_screen.dart';
//
// class CategoryProductsScreen extends StatefulWidget {
//   final int categoryId;
//   final String categoryName;
//
//   const CategoryProductsScreen({
//     super.key,
//     required this.categoryId,
//     required this.categoryName,
//   });
//
//   @override
//   State<CategoryProductsScreen> createState() => _CategoryProductsScreenState();
// }
//
// class _CategoryProductsScreenState extends State<CategoryProductsScreen> {
//   final HomeService _homeService = HomeService();
//
//   final List<dynamic> _products = [];
//   bool _isLoading = true;
//   String _error = '';
//
//   @override
//   void initState() {
//     super.initState();
//     _loadProducts();
//   }
//
//   Future<void> _loadProducts() async {
//     setState(() {
//       _isLoading = true;
//       _error = '';
//     });
//
//     try {
//       final response = await _homeService.getProductsByCategory(
//         widget.categoryId,
//       );
//
//       if (response['success'] == true) {
//         _products
//           ..clear()
//           ..addAll(response['data'] as List? ?? []);
//       } else {
//         _error = response['message']?.toString() ?? 'Failed to load products.';
//       }
//     } catch (e) {
//       _error = 'Failed to load products. Please try again.';
//     } finally {
//       if (mounted) {
//         setState(() => _isLoading = false);
//       }
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: const Color(0xFFF7F8F5),
//       appBar: AppBar(
//         centerTitle: true,
//         title: Text(widget.categoryName),
//         backgroundColor: Colors.white,
//         foregroundColor: const Color(0xFF2E7D32),
//         elevation: 0,
//         leading: Padding(
//           padding: const EdgeInsets.only(left: 16),
//           child: Center(
//             child: SizedBox(
//               height: 43,
//               width: 44,
//               child: InkWell(
//                 onTap: () => Get.back(),
//                 borderRadius: BorderRadius.circular(10),
//                 child: Container(
//                   decoration: BoxDecoration(
//                     color: Colors.white,
//                     borderRadius: BorderRadius.circular(10),
//                     border: Border.all(color: const Color(0xFFEAF0EB)),
//                   ),
//                   child: const Icon(
//                     Icons.arrow_back_rounded,
//                     color: Colors.black,
//                     size: 18,
//                   ),
//                 ),
//               ),
//             ),
//           ),
//         ),
//       ),
//       body: _isLoading
//           ? const Center(
//         child: CircularProgressIndicator(color: Color(0xFF2E7D32)),
//       )
//           : _error.isNotEmpty
//           ? Center(
//         child: Column(
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             Text(_error),
//             const SizedBox(height: 12),
//             ElevatedButton(
//               onPressed: _loadProducts,
//               child: const Text('Try Again'),
//             ),
//           ],
//         ),
//       )
//           : _products.isEmpty
//           ? const Center(child: Text('No products in this category.'))
//           : RefreshIndicator(
//         onRefresh: _loadProducts,
//         child: GridView.builder(
//           padding: const EdgeInsets.all(16),
//           itemCount: _products.length,
//           gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
//             maxCrossAxisExtent: 230,
//             crossAxisSpacing: 12,
//             mainAxisSpacing: 12,
//             childAspectRatio: 0.68,
//           ),
//           itemBuilder: (context, index) {
//             final product = _products[index];
//
//             final name = product['name']?.toString() ?? 'Product';
//
//             final imageUrl = AppConstants.getImageUrl(
//               product['image']?.toString(),
//             );
//
//             final price =
//                 double.tryParse(product['price']?.toString() ?? '') ?? 0;
//
//             final discount =
//                 double.tryParse(product['discount']?.toString() ?? '') ??
//                     0;
//
//             final stock =
//                 int.tryParse(product['stock']?.toString() ?? '') ?? 0;
//
//             // Backend discount amount hai, percentage nahi.
//             final finalPrice = (price - discount).clamp(0.0, price);
//
//             return InkWell(
//               borderRadius: BorderRadius.circular(18),
//               onTap: () {
//                 Get.to(() => ProductDetailsScreen(product: product));
//               },
//               child: Container(
//                 decoration: BoxDecoration(
//                   color: Colors.white,
//                   borderRadius: BorderRadius.circular(18),
//                 ),
//                 clipBehavior: Clip.antiAlias,
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     Expanded(
//                       child: SizedBox(
//                         width: double.infinity,
//                         child: imageUrl.isEmpty
//                             ? const Icon(
//                           Icons.shopping_basket_outlined,
//                           size: 40,
//                         )
//                             : CachedNetworkImage(
//                           imageUrl: imageUrl,
//                           fit: BoxFit.cover,
//                           errorWidget: (context, url, error) =>
//                           const Icon(
//                             Icons.broken_image_outlined,
//                             size: 40,
//                           ),
//                         ),
//                       ),
//                     ),
//                     Padding(
//                       padding: const EdgeInsets.all(10),
//                       child: Column(
//                         crossAxisAlignment: CrossAxisAlignment.start,
//                         children: [
//                           Text(
//                             name,
//                             maxLines: 2,
//                             overflow: TextOverflow.ellipsis,
//                             style: const TextStyle(
//                               fontWeight: FontWeight.bold,
//                             ),
//                           ),
//                           const SizedBox(height: 6),
//                           Text(
//                             '₹${finalPrice.toStringAsFixed(0)}',
//                             style: const TextStyle(
//                               fontSize: 18,
//                               fontWeight: FontWeight.bold,
//                               color: Color(0xFF2E7D32),
//                             ),
//                           ),
//                           Text(
//                             stock > 0
//                                 ? 'In stock: $stock'
//                                 : 'Out of stock',
//                             style: TextStyle(
//                               color: stock > 0
//                                   ? Colors.green
//                                   : Colors.red,
//                             ),
//                           ),
//                         ],
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             );
//           },
//         ),
//       ),
//     );
//   }
// }



import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:pure_cart/views/search_screen.dart';

import '../services/home_service.dart';
import '../utils/app_constants.dart';
import 'product_details_screen.dart';

class CategoryProductsScreen extends StatefulWidget {
  final int categoryId;
  final String categoryName;

  const CategoryProductsScreen({
    super.key,
    required this.categoryId,
    required this.categoryName,
  });

  @override
  State<CategoryProductsScreen> createState() =>
      _CategoryProductsScreenState();
}

class _CategoryProductsScreenState
    extends State<CategoryProductsScreen> {
  final HomeService _homeService = HomeService();

  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  final List<dynamic> _products = [];
  List<dynamic> _filteredProducts = [];

  bool _isLoading = true;
  String _error = '';

  bool _onlyInStock = false;
  String _selectedSort = 'Recommended';

  static const green = Color(0xFF2E7D32);
  static const background = Color(0xFFF7F8F5);

  @override
  void initState() {
    super.initState();
    _loadProducts();
  }

  // Load Category Products
  Future<void> _loadProducts() async {
    if (mounted) {
      setState(() {
        _isLoading = true;
        _error = '';
      });
    }

    try {
      final response = await _homeService.getProductsByCategory(
        widget.categoryId,
      );

      if (response['success'] == true) {
        _products
          ..clear()
          ..addAll(response['data'] as List? ?? []);

        _applyFilters();
      } else {
        _error = response['message']?.toString() ??
            'Failed to load products.';
      }
    } catch (e) {
      _error = 'Failed to load products. Please try again.';
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  // Product Price
  double _getPrice(dynamic product) {
    return double.tryParse(
      product['price']?.toString() ?? '',
    ) ??
        0;
  }

  // Product Discount
  double _getDiscount(dynamic product) {
    return double.tryParse(
      product['discount']?.toString() ?? '',
    ) ??
        0;
  }

  // Product Name
  String _getName(dynamic product) {
    return (product['name'] ??
        product['product_name'] ??
        'Product')
        .toString();
  }

  void _showProductSearch() {
    _searchController.text = _searchQuery;

    Get.dialog(
      AlertDialog(
        title: const Text('Search Products'),
        content: TextField(
          controller: _searchController,
          autofocus: true,
          textInputAction: TextInputAction.search,
          decoration: InputDecoration(
            hintText: 'Enter product name',
            prefixIcon: const Icon(Icons.search),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          onSubmitted: (value) {
            _searchProducts(value);
            Get.back();
          },
        ),
        actions: [
          TextButton(
            onPressed: () {
              _searchController.clear();
              _searchProducts('');
              Get.back();
            },
            child: const Text('Clear'),
          ),
          ElevatedButton(
            onPressed: () {
              _searchProducts(_searchController.text);
              Get.back();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: green,
              foregroundColor: Colors.white,
            ),
            child: const Text('Search'),
          ),
        ],
      ),
    );
  }

  void _searchProducts(String query) {
    _searchQuery = query.trim().toLowerCase();
    _applyFilters();
  }

  // // Apply Filter and Sort
  // void _applyFilters() {
  //   List<dynamic> result = List<dynamic>.from(_products);
  //
  //   // In Stock Filter
  //   if (_onlyInStock) {
  //     result = result.where((product) {
  //       final stock = int.tryParse(
  //         product['stock']?.toString() ?? '',
  //       ) ??
  //           0;
  //
  //       return stock > 0;
  //     }).toList();
  //   }
  //
  //   // Sorting
  //   switch (_selectedSort) {
  //     case 'Price: Low to High':
  //       result.sort(
  //             (a, b) => _getPrice(a).compareTo(_getPrice(b)),
  //       );
  //       break;
  //
  //     case 'Price: High to Low':
  //       result.sort(
  //             (a, b) => _getPrice(b).compareTo(_getPrice(a)),
  //       );
  //       break;
  //
  //     case 'Name: A to Z':
  //       result.sort(
  //             (a, b) => _getName(a)
  //             .toLowerCase()
  //             .compareTo(_getName(b).toLowerCase()),
  //       );
  //       break;
  //
  //     case 'Highest Discount':
  //       result.sort(
  //             (a, b) => _getDiscount(b).compareTo(_getDiscount(a)),
  //       );
  //       break;
  //   }
  //
  //   if (mounted) {
  //     setState(() {
  //       _filteredProducts = result;
  //     });
  //   }
  // }

  // Apply Filter and Sort
  void _applyFilters() {
    List<dynamic> result = List<dynamic>.from(_products);

    // Product Search
    if (_searchQuery.isNotEmpty) {
      result = result.where((product) {
        return _getName(product)
            .toLowerCase()
            .contains(_searchQuery);
      }).toList();
    }

    // In Stock Filter
    if (_onlyInStock) {
      result = result.where((product) {
        final stock = int.tryParse(
          product['stock']?.toString() ?? '',
        ) ?? 0;

        return stock > 0;
      }).toList();
    }

    // Sorting
    switch (_selectedSort) {
      case 'Price: Low to High':
        result.sort(
              (a, b) => _getPrice(a).compareTo(_getPrice(b)),
        );
        break;

      case 'Price: High to Low':
        result.sort(
              (a, b) => _getPrice(b).compareTo(_getPrice(a)),
        );
        break;

      case 'Name: A to Z':
        result.sort(
              (a, b) => _getName(a)
              .toLowerCase()
              .compareTo(_getName(b).toLowerCase()),
        );
        break;

      case 'Highest Discount':
        result.sort(
              (a, b) => _getDiscount(b).compareTo(_getDiscount(a)),
        );
        break;
    }

    if (mounted) {
      setState(() {
        _filteredProducts = result;
      });
    }
  }


  // // Clear Filters
  // void _clearFilters() {
  //   setState(() {
  //     _onlyInStock = false;
  //     _selectedSort = 'Recommended';
  //     _filteredProducts = List<dynamic>.from(_products);
  //   });
  // }

  void _clearFilters() {
    _searchController.clear();

    setState(() {
      _searchQuery = '';
      _onlyInStock = false;
      _selectedSort = 'Recommended';
      _filteredProducts = List<dynamic>.from(_products);
    });
  }

  // Filter Bottom Sheet
  void _showCategoryFilters() {
    bool tempStock = _onlyInStock;
    String tempSort = _selectedSort;

    Get.bottomSheet(
      StatefulBuilder(
        builder: (context, setSheetState) {
          return SafeArea(
            child: Material(
              color: Colors.white,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(26),
              ),
              clipBehavior: Clip.antiAlias,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  20,
                  20,
                  20,
                  16,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header
                    Row(
                      mainAxisAlignment:
                      MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Filter & Sort',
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

                    // Stock Filter
                    const Text(
                      'Availability',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),

                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text(
                        'In Stock Only',
                        style: TextStyle(
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      subtitle: const Text(
                        'Show only available products',
                      ),
                      activeThumbColor: green,
                      value: tempStock,
                      onChanged: (value) {
                        setSheetState(() {
                          tempStock = value;
                        });
                      },
                    ),

                    const Divider(height: 20),

                    // Sorting
                    const Text(
                      'Sort By',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),

                    const SizedBox(height: 10),

                    DropdownButtonFormField<String>(
                      value: tempSort,
                      isExpanded: true,
                      decoration: InputDecoration(
                        contentPadding:
                        const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 12,
                        ),
                        border: OutlineInputBorder(
                          borderRadius:
                          BorderRadius.circular(12),
                        ),
                      ),
                      items: const [
                        DropdownMenuItem(
                          value: 'Recommended',
                          child: Text('Recommended'),
                        ),
                        DropdownMenuItem(
                          value: 'Price: Low to High',
                          child: Text('Price: Low to High'),
                        ),
                        DropdownMenuItem(
                          value: 'Price: High to Low',
                          child: Text('Price: High to Low'),
                        ),
                        DropdownMenuItem(
                          value: 'Name: A to Z',
                          child: Text('Name: A to Z'),
                        ),
                        DropdownMenuItem(
                          value: 'Highest Discount',
                          child: Text('Highest Discount'),
                        ),
                      ],
                      onChanged: (value) {
                        if (value != null) {
                          setSheetState(() {
                            tempSort = value;
                          });
                        }
                      },
                    ),

                    const SizedBox(height: 25),

                    // Action Buttons
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () {
                              setSheetState(() {
                                tempStock = false;
                                tempSort = 'Recommended';
                              });
                            },
                            style: OutlinedButton.styleFrom(
                              foregroundColor: green,
                              side: const BorderSide(
                                color: green,
                              ),
                              padding:
                              const EdgeInsets.symmetric(
                                vertical: 15,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius:
                                BorderRadius.circular(12),
                              ),
                            ),
                            child: const Text(
                              'Clear All',
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(width: 12),

                        Expanded(
                          child: ElevatedButton(
                            onPressed: () {
                              setState(() {
                                _onlyInStock = tempStock;
                                _selectedSort = tempSort;
                              });

                              _applyFilters();
                              Get.back();
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: green,
                              foregroundColor: Colors.white,
                              elevation: 0,
                              padding:
                              const EdgeInsets.symmetric(
                                vertical: 15,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius:
                                BorderRadius.circular(12),
                              ),
                            ),
                            child: const Text(
                              'Apply Filters',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
    );
  }


  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,

      appBar: AppBar(
        centerTitle: true,
        title: Text(widget.categoryName),
        backgroundColor: Colors.white,
        foregroundColor: green,
        elevation: 0,

        leading: Padding(
          padding: const EdgeInsets.only(left: 16),
          child: Center(
            child: SizedBox(
              height: 43,
              width: 44,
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
                    color: Colors.black,
                    size: 18,
                  ),
                ),
              ),
            ),
          ),
        ),
        actions: [
          IconButton(
            onPressed: () {
              Get.to(
                    () => const SearchScreen(),
              );
            },
            icon: const Icon(
              Icons.search,
              color: green,
            ),
            tooltip: 'Search Products',
          ),

          IconButton(
            onPressed: _showCategoryFilters,
            icon: const Icon(
              Icons.tune,
              color: green,
            ),
            tooltip: 'Filter & Sort',
          ),

          const SizedBox(width: 8),
        ],
      ),

      body: _isLoading
          ? const Center(
        child: CircularProgressIndicator(
          color: green,
        ),
      )
          : _error.isNotEmpty
          ? Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(_error),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: _loadProducts,
              child: const Text('Try Again'),
            ),
          ],
        ),
      )
          : _filteredProducts.isEmpty
          ? Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.inventory_2_outlined,
              size: 55,
              color: Colors.grey,
            ),
            const SizedBox(height: 10),
            const Text(
              'No products found.',
              style: TextStyle(
                color: Colors.grey,
                fontSize: 15,
              ),
            ),
            if (_onlyInStock ||
                _selectedSort != 'Recommended')
              TextButton(
                onPressed: _clearFilters,
                child: const Text(
                  'Clear Filters',
                  style: TextStyle(color: green),
                ),
              ),
          ],
        ),
      )
          : RefreshIndicator(
        onRefresh: _loadProducts,
        color: green,
        child: GridView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: _filteredProducts.length,
          gridDelegate:
          const SliverGridDelegateWithMaxCrossAxisExtent(
            maxCrossAxisExtent: 230,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 0.68,
          ),
          itemBuilder: (context, index) {
            final product =
            _filteredProducts[index];

            final name = _getName(product);

            final imageUrl =
            AppConstants.getImageUrl(
              product['image']?.toString(),
            );

            final price = _getPrice(product);
            final discount = _getDiscount(product);

            final stock = int.tryParse(
              product['stock']?.toString() ?? '',
            ) ??
                0;

            // Backend discount amount hai, percentage nahi.
            final finalPrice =
            (price - discount).clamp(0.0, price);

            return InkWell(
              borderRadius:
              BorderRadius.circular(18),
              onTap: () {
                Get.to(
                      () => ProductDetailsScreen(
                    product: product,
                  ),
                );
              },
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius:
                  BorderRadius.circular(18),
                ),
                clipBehavior: Clip.antiAlias,
                child: Column(
                  crossAxisAlignment:
                  CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: SizedBox(
                        width: double.infinity,
                        child: imageUrl.isEmpty
                            ? const Icon(
                          Icons
                              .shopping_basket_outlined,
                          size: 40,
                        )
                            : CachedNetworkImage(
                          imageUrl: imageUrl,
                          fit: BoxFit.cover,
                          errorWidget:
                              (context, url, error) {
                            return const Icon(
                              Icons
                                  .broken_image_outlined,
                              size: 40,
                            );
                          },
                        ),
                      ),
                    ),

                    Padding(
                      padding:
                      const EdgeInsets.all(10),
                      child: Column(
                        crossAxisAlignment:
                        CrossAxisAlignment.start,
                        children: [
                          Text(
                            name,
                            maxLines: 2,
                            overflow:
                            TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontWeight:
                              FontWeight.bold,
                            ),
                          ),

                          const SizedBox(height: 6),

                          Text(
                            '₹${finalPrice.toStringAsFixed(0)}',
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight:
                              FontWeight.bold,
                              color: green,
                            ),
                          ),

                          Text(
                            stock > 0
                                ? 'In stock: $stock'
                                : 'Out of stock',
                            style: TextStyle(
                              color: stock > 0
                                  ? Colors.green
                                  : Colors.red,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
