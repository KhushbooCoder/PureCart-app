//
//
// import 'dart:async';
//
// import 'package:get/get.dart';
// import 'package:shared_preferences/shared_preferences.dart';
//
// import '../services/home_service.dart';
//
// class HomeController extends GetxController {
//   final HomeService _homeService = HomeService();
//
//   // Loading states
//   final isLoading = false.obs;
//   final isCategoriesLoading = false.obs;
//   final isProductsLoading = false.obs;
//   final isBannersLoading = false.obs;
//   final isSearching = false.obs;
//
//   // Error messages
//   final errorMessage = ''.obs;
//   final searchErrorMessage = ''.obs;
//
//   // Search state
//   final searchQuery = ''.obs;
//
//   final searchSuggestions = <String>[].obs;
//   final recentSearches = <String>[].obs;
//
//   Timer? _searchDebounce;
//   int _searchRequestId = 0;
//
//
//   // API data
//   final categories = <dynamic>[].obs;
//   final products = <dynamic>[].obs;
//   final banners = <dynamic>[].obs;
//
//   // Delivery address
//   final RxMap<String, dynamic> selectedAddress =
//       <String, dynamic>{}.obs;
//
//
//   // Original products list
//   final allProducts = <dynamic>[].obs;
//
//   // Smart Filter State
//   final RxnInt selectedCategoryId = RxnInt();
//
//   final onlyInStock = false.obs;
//
//
//   final selectedSort = 'Recommended'.obs;
//
//
//
// // Unfiltered search results
//   final searchResultProducts = <dynamic>[].obs;
//
//   // Filtered products for Search Screen
//   final filteredSearchProducts = <dynamic>[].obs;
//
//   @override
//   void onInit() {
//     super.onInit();
//     loadRecentSearches();
//     loadHomeData();
//     loadDefaultAddress();
//   }
//
//
//
//   // Load all home screen data
//   Future<void> loadHomeData() async {
//     if (isLoading.value) return;
//
//     isLoading.value = true;
//     isCategoriesLoading.value = categories.isEmpty;
//     isProductsLoading.value = products.isEmpty;
//     isBannersLoading.value = banners.isEmpty;
//     errorMessage.value = '';
//
//     final errors = <String>[];
//     final stopwatch = Stopwatch()..start();
//
//     print('Home data loading started');
//
//     try {
//       await Future.wait([
//         _loadCategories(errors),
//         _loadProducts(errors),
//         _loadBanners(errors),
//       ]).timeout(const Duration(seconds: 20));
//
//       if (errors.isNotEmpty) {
//         errorMessage.value =
//         'Some store data could not be loaded. Please try again.';
//       }
//
//       print('Categories: ${categories.length}');
//       print('Products: ${products.length}');
//       print('Banners: ${banners.length}');
//       print('Total loading time: ${stopwatch.elapsedMilliseconds} ms');
//     } on TimeoutException {
//       errorMessage.value = 'Loading is taking too long. Please try again.';
//       print('Home data request timed out after 20 seconds.');
//     } catch (e, stackTrace) {
//       errorMessage.value = 'Unable to load store data.';
//       print('Home data error: $e');
//       print(stackTrace);
//     } finally {
//       stopwatch.stop();
//       isLoading.value = false;
//     }
//   }
//
//
//   // Load Default Delivery Address
//   Future<void> loadDefaultAddress() async {
//     try {
//       final response = await _homeService.getAddresses();
//
//       if (response['success'] == true) {
//         setDefaultAddress(response['addresses'] ?? []);
//       }
//     } catch (e) {
//       print('Address API Error: $e');
//     }
//   }
//
//   void setDefaultAddress(List<dynamic> addresses) {
//     final defaultAddress = addresses.firstWhereOrNull(
//           (address) =>
//       address['is_default'].toString() == '1',
//     );
//
//     if (defaultAddress != null) {
//       selectedAddress.value =
//       Map<String, dynamic>.from(defaultAddress);
//     } else if (addresses.isNotEmpty) {
//       selectedAddress.value =
//       Map<String, dynamic>.from(addresses.first);
//     } else {
//       selectedAddress.clear();
//     }
//   }
//
//   Future<void> _loadCategories(List<String> errors) async {
//     isCategoriesLoading.value = true;
//     try {
//       for (var attempt = 1; attempt <= 2; attempt++) {
//         try {
//           final response = await _homeService.getCategories();
//           categories.assignAll(_extractList(response));
//           return;
//         } catch (e) {
//           print('Category attempt $attempt failed: $e');
//           if (attempt == 2) {
//             errors.add('Category API failed: $e');
//           } else {
//             await Future.delayed(const Duration(seconds: 1));
//           }
//         }
//       }
//     } finally {
//       isCategoriesLoading.value = false;
//     }
//   }
//
//   // Fetch products
//   Future<void> _loadProducts(List<String> errors) async {
//     isProductsLoading.value = true;
//     try {
//       print('\n========== PRODUCT API REQUEST ==========');
//       final response = await _homeService.getProducts();
//       final data = _extractList(response);
//
//       allProducts.assignAll(data);
//       searchResultProducts.assignAll(data);
//       filteredSearchProducts.assignAll(data);
//
// // Only Home Screen products
//       applyFilters();
//
//       print('Products count: ${products.length}');
//       print('Product API completed successfully.');
//     } catch (e, stackTrace) {
//       errors.add('Product API failed: $e');
//       print('\n========== PRODUCT API ERROR ==========');
//       print('Error: $e');
//       print('Stack trace: $stackTrace');
//     } finally {
//       isProductsLoading.value = false;
//     }
//   }
//
//   // Fetch banners
//   Future<void> _loadBanners(List<String> errors) async {
//     isBannersLoading.value = true;
//     try {
//       print('\n========== BANNER API REQUEST ==========');
//       final response = await _homeService.getBanners();
//       final data = _extractList(response);
//       banners.assignAll(data);
//       print('Banners count: ${banners.length}');
//       print('Banner API completed successfully.');
//     } catch (e, stackTrace) {
//       errors.add('Banner API failed: $e');
//       print('\n========== BANNER API ERROR ==========');
//       print('Error: $e');
//       print('Stack trace: $stackTrace');
//     } finally {
//       isBannersLoading.value = false;
//     }
//   }
//
//   void searchProducts(String query) {
//     searchQuery.value = query;
//
//     _searchDebounce?.cancel();
//
//     final searchText = query.trim().toLowerCase();
//     searchErrorMessage.value = '';
//
//     if (searchText.isEmpty) {
//       _searchRequestId++;
//
//       isSearching.value = false;
//       searchSuggestions.clear();
//
//       searchResultProducts.assignAll(allProducts);
//       //prepareFilterPrice(allProducts);
//       //applyFilters();
//       applySearchFilters();
//
//       return;
//     }
//
//     // Local suggestions from already loaded products
//     searchSuggestions.assignAll(
//       allProducts
//           .where((item) {
//         final name = (item['name'] ??
//             item['product_name'] ??
//             '')
//             .toString()
//             .toLowerCase();
//
//         return name.contains(searchText);
//       })
//           .map((item) => (item['name'] ??
//           item['product_name'] ??
//           '')
//           .toString())
//           .where((name) => name.isNotEmpty)
//           .toSet()
//           .take(6)
//           .toList(),
//     );
//
//
//
//     if (searchText.length < 2) {
//       _searchRequestId++;
//
//       isSearching.value = false;
//
//       searchResultProducts.assignAll(allProducts);
//      // prepareFilterPrice(allProducts);
//       applyFilters();
//
//       return;
//     }
//
//     _searchDebounce = Timer(
//       const Duration(milliseconds: 400),
//           () {
//         _performProductSearch(query.trim());
//       },
//     );
//   }
//
//
//
//   double _getProductPrice(dynamic item) {
//     return double.tryParse(item['price']?.toString() ?? '') ?? 0;
//   }
//
//   double _getProductDiscount(dynamic item) {
//     return double.tryParse(item['discount']?.toString() ?? '') ?? 0;
//   }
//
//
//
//   void applyFilters() {
//     List<dynamic> result = allProducts.toList();
//
//     if (selectedCategoryId.value != null) {
//       result = result.where((item) {
//         final id = int.tryParse(item['category_id']?.toString() ?? '');
//         return id == selectedCategoryId.value;
//       }).toList();
//     }
//
//     if (onlyInStock.value) {
//       result = result.where((item) {
//         final stock = int.tryParse(item['stock']?.toString() ?? '') ?? 0;
//         return stock > 0;
//       }).toList();
//     }
//
//     switch (selectedSort.value) {
//       case 'Price: Low to High':
//         result.sort((a, b) =>
//             _getProductPrice(a).compareTo(_getProductPrice(b)));
//         break;
//
//       case 'Price: High to Low':
//         result.sort((a, b) =>
//             _getProductPrice(b).compareTo(_getProductPrice(a)));
//         break;
//
//       case 'Name: A to Z':
//         result.sort((a, b) {
//           final nameA = (a['name'] ?? a['product_name'] ?? '')
//               .toString()
//               .toLowerCase();
//           final nameB = (b['name'] ?? b['product_name'] ?? '')
//               .toString()
//               .toLowerCase();
//           return nameA.compareTo(nameB);
//         });
//         break;
//
//       case 'Highest Discount':
//         result.sort((a, b) =>
//             _getProductDiscount(b).compareTo(_getProductDiscount(a)));
//         break;
//     }
//
//     products.assignAll(result);
//   }
//
//   void applySearchFilters() {
//     List<dynamic> result = searchResultProducts.toList();
//
//     if (selectedCategoryId.value != null) {
//       result = result.where((item) {
//         final id = int.tryParse(item['category_id']?.toString() ?? '');
//         return id == selectedCategoryId.value;
//       }).toList();
//     }
//
//     if (onlyInStock.value) {
//       result = result.where((item) {
//         final stock = int.tryParse(item['stock']?.toString() ?? '') ?? 0;
//         return stock > 0;
//       }).toList();
//     }
//
//     switch (selectedSort.value) {
//       case 'Price: Low to High':
//         result.sort((a, b) =>
//             _getProductPrice(a).compareTo(_getProductPrice(b)));
//         break;
//
//       case 'Price: High to Low':
//         result.sort((a, b) =>
//             _getProductPrice(b).compareTo(_getProductPrice(a)));
//         break;
//
//       case 'Name: A to Z':
//         result.sort((a, b) {
//           final nameA = (a['name'] ?? a['product_name'] ?? '')
//               .toString()
//               .toLowerCase();
//           final nameB = (b['name'] ?? b['product_name'] ?? '')
//               .toString()
//               .toLowerCase();
//           return nameA.compareTo(nameB);
//         });
//         break;
//
//       case 'Highest Discount':
//         result.sort((a, b) =>
//             _getProductDiscount(b).compareTo(_getProductDiscount(a)));
//         break;
//     }
//
//     filteredSearchProducts.assignAll(result);
//   }
//
//   void clearFilters() {
//     selectedCategoryId.value = null;
//     onlyInStock.value = false;
//     selectedSort.value = 'Recommended';
//
//     applyFilters();
//   }
//
// // Actual Search API Call
//   Future<void> _performProductSearch(String query) async {
//     final requestId = ++_searchRequestId;
//
//     isSearching.value = true;
//     searchErrorMessage.value = '';
//
//     try {
//       print('Smart Search Query: $query');
//
//       final response = await _homeService.searchProducts(query);
//
//       // Ignore old API response
//       if (requestId != _searchRequestId) return;
//
//       if (response['success'] != true) {
//         throw Exception(
//           response['message'] ?? 'Search failed',
//         );
//       }
//
//
//
//       final data = _extractList(response);
//
//       searchResultProducts.assignAll(data);
//       applySearchFilters();
//
// // Save searched text in Recent Searches
//       await addRecentSearch(query);
//
//       print('Smart Search Results: ${data.length}');
//     } catch (e) {
//       if (requestId != _searchRequestId) return;
//
//       searchErrorMessage.value =
//       'Unable to search products. Please try again.';
//
//       print('Smart Search Error: $e');
//     } finally {
//       if (requestId == _searchRequestId) {
//         isSearching.value = false;
//       }
//     }
//   }
//
//
//
//   static const String recentSearchKey = 'purecart_recent_searches';
//
//   Future<void> loadRecentSearches() async {
//     final prefs = await SharedPreferences.getInstance();
//     final savedSearches = prefs.getStringList(recentSearchKey) ?? [];
//     recentSearches.assignAll(savedSearches);
//   }
//
//
//   Future<void> addRecentSearch(String query) async {
//     final value = query.trim();
//
//     if (value.isEmpty) return;
//
//     recentSearches.removeWhere(
//           (item) => item.toLowerCase() == value.toLowerCase(),
//     );
//
//     recentSearches.insert(0, value);
//
//     if (recentSearches.length > 8) {
//       recentSearches.removeLast();
//     }
//
//     final prefs = await SharedPreferences.getInstance();
//
//     await prefs.setStringList(
//       recentSearchKey,
//       recentSearches.toList(),
//     );
//   }
//
//   Future<void> removeRecentSearch(String query) async {
//     recentSearches.remove(query);
//
//     final prefs = await SharedPreferences.getInstance();
//     await prefs.setStringList(recentSearchKey, recentSearches.toList());
//   }
//
//   Future<void> clearRecentSearches() async {
//     recentSearches.clear();
//
//     final prefs = await SharedPreferences.getInstance();
//     await prefs.remove(recentSearchKey);
//   }
//
//   Future<void> searchNow(String query) async {
//     final value = query.trim();
//     if (value.isEmpty) return;
//
//     _searchDebounce?.cancel();
//
//     searchQuery.value = value;
//     await addRecentSearch(value);
//
//     await _performProductSearch(value);
//   }
//
//
//
//
//   void clearSearch() {
//     _searchDebounce?.cancel();
//     _searchRequestId++;
//
//     searchQuery.value = '';
//     searchSuggestions.clear();
//     searchErrorMessage.value = '';
//     isSearching.value = false;
//
//     searchResultProducts.assignAll(allProducts);
//     filteredSearchProducts.assignAll(allProducts);
//   }
//
//   @override
//   void onClose() {
//     _searchDebounce?.cancel();
//     super.onClose();
//   }
//
//   // // Extract list from API response
//
//   List<dynamic> _extractList(Map<String, dynamic> response) {
//     if (response['success'] != true) {
//       throw Exception(response['message'] ?? 'API request failed');
//     }
//
//     final data = response['data'];
//
//     if (data is List) {
//       return data;
//     }
//
//     for (final key in ['categories', 'products', 'banners', 'results']) {
//       if (response[key] is List) {
//         return response[key] as List<dynamic>;
//       }
//     }
//
//     throw FormatException(
//       'API response mein list nahi mili. '
//           'Keys: ${response.keys.toList()}',
//     );
//   }
// }


// import 'dart:async';
// import 'dart:convert';
//
// import 'package:get/get.dart';
// import 'package:shared_preferences/shared_preferences.dart';
//
// import '../services/home_service.dart';
//
// class HomeController extends GetxController {
//   final HomeService _homeService = HomeService();
//
//   // Loading states
//   final isLoading = false.obs;
//   final isCategoriesLoading = false.obs;
//   final isProductsLoading = false.obs;
//   final isBannersLoading = false.obs;
//   final isSearching = false.obs;
//
//   // Error messages
//   final errorMessage = ''.obs;
//   final searchErrorMessage = ''.obs;
//
//   // Search state
//   final searchQuery = ''.obs;
//
//   final searchSuggestions = <String>[].obs;
//   final recentSearches = <String>[].obs;
//
//   Timer? _searchDebounce;
//   int _searchRequestId = 0;
//
//
//   // API data
//   final categories = <dynamic>[].obs;
//   final products = <dynamic>[].obs;
//   final banners = <dynamic>[].obs;
//
//   // Delivery address
//   final RxMap<String, dynamic> selectedAddress =
//       <String, dynamic>{}.obs;
//
//
//   // Original products list
//   final allProducts = <dynamic>[].obs;
//
//   // Smart Filter State
//   final RxnInt selectedCategoryId = RxnInt();
//
//   final onlyInStock = false.obs;
//
//
//   final selectedSort = 'Recommended'.obs;
//
//   // Recently viewed products (home screen pe yahi dikhte hain)
//   static const String recentlyViewedKey = 'purecart_recently_viewed';
//   static const int maxRecentlyViewed = 10;
//   final recentlyViewed = <Map<String, dynamic>>[].obs;
//
//
//
// // Unfiltered search results
//   final searchResultProducts = <dynamic>[].obs;
//
//   // Filtered products for Search Screen
//   final filteredSearchProducts = <dynamic>[].obs;
//
//   @override
//   void onInit() {
//     super.onInit();
//     loadRecentSearches();
//     loadRecentlyViewed();
//     loadHomeData();
//     loadDefaultAddress();
//   }
//
//
//
//   // Load all home screen data
//   Future<void> loadHomeData() async {
//     if (isLoading.value) return;
//
//     isLoading.value = true;
//     isCategoriesLoading.value = categories.isEmpty;
//     isProductsLoading.value = products.isEmpty;
//     isBannersLoading.value = banners.isEmpty;
//     errorMessage.value = '';
//
//     final errors = <String>[];
//     final stopwatch = Stopwatch()..start();
//
//     print('Home data loading started');
//
//     try {
//       await Future.wait([
//         _loadCategories(errors),
//         _loadProducts(errors),
//         _loadBanners(errors),
//       ]).timeout(const Duration(seconds: 20));
//
//       if (errors.isNotEmpty) {
//         errorMessage.value =
//         'Some store data could not be loaded. Please try again.';
//       }
//
//       print('Categories: ${categories.length}');
//       print('Products: ${products.length}');
//       print('Banners: ${banners.length}');
//       print('Total loading time: ${stopwatch.elapsedMilliseconds} ms');
//     } on TimeoutException {
//       errorMessage.value = 'Loading is taking too long. Please try again.';
//       print('Home data request timed out after 20 seconds.');
//     } catch (e, stackTrace) {
//       errorMessage.value = 'Unable to load store data.';
//       print('Home data error: $e');
//       print(stackTrace);
//     } finally {
//       stopwatch.stop();
//       isLoading.value = false;
//     }
//   }
//
//
//   // Load Default Delivery Address
//   Future<void> loadDefaultAddress() async {
//     try {
//       final response = await _homeService.getAddresses();
//
//       if (response['success'] == true) {
//         setDefaultAddress(response['addresses'] ?? []);
//       }
//     } catch (e) {
//       print('Address API Error: $e');
//     }
//   }
//
//   void setDefaultAddress(List<dynamic> addresses) {
//     final defaultAddress = addresses.firstWhereOrNull(
//           (address) =>
//       address['is_default'].toString() == '1',
//     );
//
//     if (defaultAddress != null) {
//       selectedAddress.value =
//       Map<String, dynamic>.from(defaultAddress);
//     } else if (addresses.isNotEmpty) {
//       selectedAddress.value =
//       Map<String, dynamic>.from(addresses.first);
//     } else {
//       selectedAddress.clear();
//     }
//   }
//
//   Future<void> _loadCategories(List<String> errors) async {
//     isCategoriesLoading.value = true;
//     try {
//       for (var attempt = 1; attempt <= 2; attempt++) {
//         try {
//           final response = await _homeService.getCategories();
//           categories.assignAll(_extractList(response));
//           return;
//         } catch (e) {
//           print('Category attempt $attempt failed: $e');
//           if (attempt == 2) {
//             errors.add('Category API failed: $e');
//           } else {
//             await Future.delayed(const Duration(seconds: 1));
//           }
//         }
//       }
//     } finally {
//       isCategoriesLoading.value = false;
//     }
//   }
//
//   // Fetch products
//   Future<void> _loadProducts(List<String> errors) async {
//     isProductsLoading.value = true;
//     try {
//       print('\n========== PRODUCT API REQUEST ==========');
//       final response = await _homeService.getProducts();
//       final data = _extractList(response);
//
//       allProducts.assignAll(data);
//       searchResultProducts.assignAll(data);
//       filteredSearchProducts.assignAll(data);
//
// // Only Home Screen products
//       applyFilters();
//
//       // Recently viewed ko latest price/stock ke saath sync karo
//       _syncRecentlyViewed();
//
//       print('Products count: ${products.length}');
//       print('Product API completed successfully.');
//     } catch (e, stackTrace) {
//       errors.add('Product API failed: $e');
//       print('\n========== PRODUCT API ERROR ==========');
//       print('Error: $e');
//       print('Stack trace: $stackTrace');
//     } finally {
//       isProductsLoading.value = false;
//     }
//   }
//
//   // Fetch banners
//   Future<void> _loadBanners(List<String> errors) async {
//     isBannersLoading.value = true;
//     try {
//       print('\n========== BANNER API REQUEST ==========');
//       final response = await _homeService.getBanners();
//       final data = _extractList(response);
//       banners.assignAll(data);
//       print('Banners count: ${banners.length}');
//       print('Banner API completed successfully.');
//     } catch (e, stackTrace) {
//       errors.add('Banner API failed: $e');
//       print('\n========== BANNER API ERROR ==========');
//       print('Error: $e');
//       print('Stack trace: $stackTrace');
//     } finally {
//       isBannersLoading.value = false;
//     }
//   }
//
//   void searchProducts(String query) {
//     searchQuery.value = query;
//
//     _searchDebounce?.cancel();
//
//     final searchText = query.trim().toLowerCase();
//     searchErrorMessage.value = '';
//
//     if (searchText.isEmpty) {
//       _searchRequestId++;
//
//       isSearching.value = false;
//       searchSuggestions.clear();
//
//       searchResultProducts.assignAll(allProducts);
//       //prepareFilterPrice(allProducts);
//       //applyFilters();
//       applySearchFilters();
//
//       return;
//     }
//
//     // Local suggestions from already loaded products
//     searchSuggestions.assignAll(
//       allProducts
//           .where((item) {
//         final name = (item['name'] ??
//             item['product_name'] ??
//             '')
//             .toString()
//             .toLowerCase();
//
//         return name.contains(searchText);
//       })
//           .map((item) => (item['name'] ??
//           item['product_name'] ??
//           '')
//           .toString())
//           .where((name) => name.isNotEmpty)
//           .toSet()
//           .take(6)
//           .toList(),
//     );
//
//
//
//     if (searchText.length < 2) {
//       _searchRequestId++;
//
//       isSearching.value = false;
//
//       searchResultProducts.assignAll(allProducts);
//       // prepareFilterPrice(allProducts);
//       applyFilters();
//
//       return;
//     }
//
//     _searchDebounce = Timer(
//       const Duration(milliseconds: 400),
//           () {
//         _performProductSearch(query.trim());
//       },
//     );
//   }
//
//
//
//   double _getProductPrice(dynamic item) {
//     return double.tryParse(item['price']?.toString() ?? '') ?? 0;
//   }
//
//   double _getProductDiscount(dynamic item) {
//     return double.tryParse(item['discount']?.toString() ?? '') ?? 0;
//   }
//
//
//
//   void applyFilters() {
//     List<dynamic> result = allProducts.toList();
//
//     if (selectedCategoryId.value != null) {
//       result = result.where((item) {
//         final id = int.tryParse(item['category_id']?.toString() ?? '');
//         return id == selectedCategoryId.value;
//       }).toList();
//     }
//
//     if (onlyInStock.value) {
//       result = result.where((item) {
//         final stock = int.tryParse(item['stock']?.toString() ?? '') ?? 0;
//         return stock > 0;
//       }).toList();
//     }
//
//     switch (selectedSort.value) {
//       case 'Price: Low to High':
//         result.sort((a, b) =>
//             _getProductPrice(a).compareTo(_getProductPrice(b)));
//         break;
//
//       case 'Price: High to Low':
//         result.sort((a, b) =>
//             _getProductPrice(b).compareTo(_getProductPrice(a)));
//         break;
//
//       case 'Name: A to Z':
//         result.sort((a, b) {
//           final nameA = (a['name'] ?? a['product_name'] ?? '')
//               .toString()
//               .toLowerCase();
//           final nameB = (b['name'] ?? b['product_name'] ?? '')
//               .toString()
//               .toLowerCase();
//           return nameA.compareTo(nameB);
//         });
//         break;
//
//       case 'Highest Discount':
//         result.sort((a, b) =>
//             _getProductDiscount(b).compareTo(_getProductDiscount(a)));
//         break;
//     }
//
//     products.assignAll(result);
//   }
//
//   void applySearchFilters() {
//     List<dynamic> result = searchResultProducts.toList();
//
//     if (selectedCategoryId.value != null) {
//       result = result.where((item) {
//         final id = int.tryParse(item['category_id']?.toString() ?? '');
//         return id == selectedCategoryId.value;
//       }).toList();
//     }
//
//     if (onlyInStock.value) {
//       result = result.where((item) {
//         final stock = int.tryParse(item['stock']?.toString() ?? '') ?? 0;
//         return stock > 0;
//       }).toList();
//     }
//
//     switch (selectedSort.value) {
//       case 'Price: Low to High':
//         result.sort((a, b) =>
//             _getProductPrice(a).compareTo(_getProductPrice(b)));
//         break;
//
//       case 'Price: High to Low':
//         result.sort((a, b) =>
//             _getProductPrice(b).compareTo(_getProductPrice(a)));
//         break;
//
//       case 'Name: A to Z':
//         result.sort((a, b) {
//           final nameA = (a['name'] ?? a['product_name'] ?? '')
//               .toString()
//               .toLowerCase();
//           final nameB = (b['name'] ?? b['product_name'] ?? '')
//               .toString()
//               .toLowerCase();
//           return nameA.compareTo(nameB);
//         });
//         break;
//
//       case 'Highest Discount':
//         result.sort((a, b) =>
//             _getProductDiscount(b).compareTo(_getProductDiscount(a)));
//         break;
//     }
//
//     filteredSearchProducts.assignAll(result);
//   }
//
//   void clearFilters() {
//     selectedCategoryId.value = null;
//     onlyInStock.value = false;
//     selectedSort.value = 'Recommended';
//
//     applyFilters();
//   }
//
// // Actual Search API Call
//   Future<void> _performProductSearch(String query) async {
//     final requestId = ++_searchRequestId;
//
//     isSearching.value = true;
//     searchErrorMessage.value = '';
//
//     try {
//       print('Smart Search Query: $query');
//
//       final response = await _homeService.searchProducts(query);
//
//       // Ignore old API response
//       if (requestId != _searchRequestId) return;
//
//       if (response['success'] != true) {
//         throw Exception(
//           response['message'] ?? 'Search failed',
//         );
//       }
//
//
//
//       final data = _extractList(response);
//
//       searchResultProducts.assignAll(data);
//       applySearchFilters();
//
// // Save searched text in Recent Searches
//       await addRecentSearch(query);
//
//       print('Smart Search Results: ${data.length}');
//     } catch (e) {
//       if (requestId != _searchRequestId) return;
//
//       searchErrorMessage.value =
//       'Unable to search products. Please try again.';
//
//       print('Smart Search Error: $e');
//     } finally {
//       if (requestId == _searchRequestId) {
//         isSearching.value = false;
//       }
//     }
//   }
//
//
//
//   // ---------------- RECENTLY VIEWED ----------------
//
//   Future<void> loadRecentlyViewed() async {
//     try {
//       final prefs = await SharedPreferences.getInstance();
//       final saved = prefs.getStringList(recentlyViewedKey) ?? [];
//
//       final items = <Map<String, dynamic>>[];
//       for (final raw in saved) {
//         try {
//           final decoded = jsonDecode(raw);
//           if (decoded is Map) {
//             items.add(Map<String, dynamic>.from(decoded));
//           }
//         } catch (_) {
//           // kharab entry skip karo
//         }
//       }
//       recentlyViewed.assignAll(items);
//     } catch (e) {
//       print('Recently viewed load error: $e');
//     }
//   }
//
//   Future<void> addRecentlyViewed(Map<String, dynamic> product) async {
//     final id = product['id']?.toString() ?? '';
//     if (id.isEmpty) return;
//
//     recentlyViewed.removeWhere((p) => p['id']?.toString() == id);
//     recentlyViewed.insert(0, Map<String, dynamic>.from(product));
//
//     while (recentlyViewed.length > maxRecentlyViewed) {
//       recentlyViewed.removeLast();
//     }
//
//     await _saveRecentlyViewed();
//   }
//
//   Future<void> clearRecentlyViewed() async {
//     recentlyViewed.clear();
//     final prefs = await SharedPreferences.getInstance();
//     await prefs.remove(recentlyViewedKey);
//   }
//
//   Future<void> _saveRecentlyViewed() async {
//     try {
//       final prefs = await SharedPreferences.getInstance();
//       await prefs.setStringList(
//         recentlyViewedKey,
//         recentlyViewed.map((p) => jsonEncode(p)).toList(),
//       );
//     } catch (e) {
//       print('Recently viewed save error: $e');
//     }
//   }
//
//   // Server se aaye fresh data se purane saved products update karo
//   // aur jo product ab exist nahi karte unhe hata do.
//   void _syncRecentlyViewed() {
//     if (allProducts.isEmpty || recentlyViewed.isEmpty) return;
//
//     final updated = <Map<String, dynamic>>[];
//     for (final saved in recentlyViewed) {
//       final id = saved['id']?.toString();
//       final fresh = allProducts.firstWhereOrNull(
//             (p) => p['id']?.toString() == id,
//       );
//       if (fresh != null) {
//         updated.add(Map<String, dynamic>.from(fresh as Map));
//       }
//     }
//
//     recentlyViewed.assignAll(updated);
//     _saveRecentlyViewed();
//   }
//
//
//   static const String recentSearchKey = 'purecart_recent_searches';
//
//   Future<void> loadRecentSearches() async {
//     final prefs = await SharedPreferences.getInstance();
//     final savedSearches = prefs.getStringList(recentSearchKey) ?? [];
//     recentSearches.assignAll(savedSearches);
//   }
//
//
//   Future<void> addRecentSearch(String query) async {
//     final value = query.trim();
//
//     if (value.isEmpty) return;
//
//     recentSearches.removeWhere(
//           (item) => item.toLowerCase() == value.toLowerCase(),
//     );
//
//     recentSearches.insert(0, value);
//
//     if (recentSearches.length > 8) {
//       recentSearches.removeLast();
//     }
//
//     final prefs = await SharedPreferences.getInstance();
//
//     await prefs.setStringList(
//       recentSearchKey,
//       recentSearches.toList(),
//     );
//   }
//
//   Future<void> removeRecentSearch(String query) async {
//     recentSearches.remove(query);
//
//     final prefs = await SharedPreferences.getInstance();
//     await prefs.setStringList(recentSearchKey, recentSearches.toList());
//   }
//
//   Future<void> clearRecentSearches() async {
//     recentSearches.clear();
//
//     final prefs = await SharedPreferences.getInstance();
//     await prefs.remove(recentSearchKey);
//   }
//
//   Future<void> searchNow(String query) async {
//     final value = query.trim();
//     if (value.isEmpty) return;
//
//     _searchDebounce?.cancel();
//
//     searchQuery.value = value;
//     await addRecentSearch(value);
//
//     await _performProductSearch(value);
//   }
//
//
//
//
//   void clearSearch() {
//     _searchDebounce?.cancel();
//     _searchRequestId++;
//
//     searchQuery.value = '';
//     searchSuggestions.clear();
//     searchErrorMessage.value = '';
//     isSearching.value = false;
//
//     searchResultProducts.assignAll(allProducts);
//     filteredSearchProducts.assignAll(allProducts);
//   }
//
//   @override
//   void onClose() {
//     _searchDebounce?.cancel();
//     super.onClose();
//   }
//
//   // // Extract list from API response
//
//   List<dynamic> _extractList(Map<String, dynamic> response) {
//     if (response['success'] != true) {
//       throw Exception(response['message'] ?? 'API request failed');
//     }
//
//     final data = response['data'];
//
//     if (data is List) {
//       return data;
//     }
//
//     for (final key in ['categories', 'products', 'banners', 'results']) {
//       if (response[key] is List) {
//         return response[key] as List<dynamic>;
//       }
//     }
//
//     throw FormatException(
//       'API response mein list nahi mili. '
//           'Keys: ${response.keys.toList()}',
//     );
//   }
// }



//
// import 'dart:async';
// import 'dart:convert';
//
// import 'package:get/get.dart';
// import 'package:shared_preferences/shared_preferences.dart';
//
// import '../services/home_service.dart';
//
// class HomeController extends GetxController {
//   final HomeService _homeService = HomeService();
//
//   // Loading states
//   final isLoading = false.obs;
//   final isCategoriesLoading = false.obs;
//   final isProductsLoading = false.obs;
//   final isBannersLoading = false.obs;
//   final isSearching = false.obs;
//
//   // Error messages
//   final errorMessage = ''.obs;
//   final searchErrorMessage = ''.obs;
//
//   // Search state
//   final searchQuery = ''.obs;
//
//   final searchSuggestions = <String>[].obs;
//   final recentSearches = <String>[].obs;
//
//   Timer? _searchDebounce;
//   int _searchRequestId = 0;
//
//
//   // API data
//   final categories = <dynamic>[].obs;
//   final products = <dynamic>[].obs;
//   final banners = <dynamic>[].obs;
//
//   // Delivery address
//   final RxMap<String, dynamic> selectedAddress =
//       <String, dynamic>{}.obs;
//
//
//   // Original products list
//   final allProducts = <dynamic>[].obs;
//
//   // Smart Filter State
//   final RxnInt selectedCategoryId = RxnInt();
//
//   final onlyInStock = false.obs;
//
//
//   final selectedSort = 'Recommended'.obs;
//
//
//
// // Unfiltered search results
//   final searchResultProducts = <dynamic>[].obs;
//
//   // Filtered products for Search Screen
//   final filteredSearchProducts = <dynamic>[].obs;
//
//   // Recently viewed products (newest first)
//   static const String recentlyViewedKey = 'purecart_recently_viewed';
//   static const int _maxRecentlyViewed = 10;
//   final recentlyViewed = <Map<String, dynamic>>[].obs;
//
//   // First-time / new user ke liye horizontal "Top Picks"
//   List<dynamic> get topPicks {
//     final list = allProducts.where((item) {
//       final stock = int.tryParse(item['stock']?.toString() ?? '') ?? 0;
//       return stock > 0;
//     }).toList();
//
//     list.sort((a, b) =>
//         _getProductDiscount(b).compareTo(_getProductDiscount(a)));
//
//     return list.take(8).toList();
//   }
//
//   @override
//   void onInit() {
//     super.onInit();
//     loadRecentSearches();
//     loadRecentlyViewed();
//     loadHomeData();
//     loadDefaultAddress();
//   }
//
//
//
//   // Load all home screen data
//   Future<void> loadHomeData() async {
//     if (isLoading.value) return;
//
//     isLoading.value = true;
//     isCategoriesLoading.value = categories.isEmpty;
//     isProductsLoading.value = products.isEmpty;
//     isBannersLoading.value = banners.isEmpty;
//     errorMessage.value = '';
//
//     final errors = <String>[];
//     final stopwatch = Stopwatch()..start();
//
//     print('Home data loading started');
//
//     try {
//       await Future.wait([
//         _loadCategories(errors),
//         _loadProducts(errors),
//         _loadBanners(errors),
//       ]).timeout(const Duration(seconds: 20));
//
//       if (errors.isNotEmpty) {
//         errorMessage.value =
//         'Some store data could not be loaded. Please try again.';
//       }
//
//       print('Categories: ${categories.length}');
//       print('Products: ${products.length}');
//       print('Banners: ${banners.length}');
//       print('Total loading time: ${stopwatch.elapsedMilliseconds} ms');
//     } on TimeoutException {
//       errorMessage.value = 'Loading is taking too long. Please try again.';
//       print('Home data request timed out after 20 seconds.');
//     } catch (e, stackTrace) {
//       errorMessage.value = 'Unable to load store data.';
//       print('Home data error: $e');
//       print(stackTrace);
//     } finally {
//       stopwatch.stop();
//       isLoading.value = false;
//     }
//   }
//
//
//   // Load Default Delivery Address
//   Future<void> loadDefaultAddress() async {
//     try {
//       final response = await _homeService.getAddresses();
//
//       if (response['success'] == true) {
//         setDefaultAddress(response['addresses'] ?? []);
//       }
//     } catch (e) {
//       print('Address API Error: $e');
//     }
//   }
//
//   void setDefaultAddress(List<dynamic> addresses) {
//     final defaultAddress = addresses.firstWhereOrNull(
//           (address) =>
//       address['is_default'].toString() == '1',
//     );
//
//     if (defaultAddress != null) {
//       selectedAddress.value =
//       Map<String, dynamic>.from(defaultAddress);
//     } else if (addresses.isNotEmpty) {
//       selectedAddress.value =
//       Map<String, dynamic>.from(addresses.first);
//     } else {
//       selectedAddress.clear();
//     }
//   }
//
//   Future<void> _loadCategories(List<String> errors) async {
//     isCategoriesLoading.value = true;
//     try {
//       for (var attempt = 1; attempt <= 2; attempt++) {
//         try {
//           final response = await _homeService.getCategories();
//           categories.assignAll(_extractList(response));
//           return;
//         } catch (e) {
//           print('Category attempt $attempt failed: $e');
//           if (attempt == 2) {
//             errors.add('Category API failed: $e');
//           } else {
//             await Future.delayed(const Duration(seconds: 1));
//           }
//         }
//       }
//     } finally {
//       isCategoriesLoading.value = false;
//     }
//   }
//
//   // Fetch products
//   Future<void> _loadProducts(List<String> errors) async {
//     isProductsLoading.value = true;
//     try {
//       print('\n========== PRODUCT API REQUEST ==========');
//       final response = await _homeService.getProducts();
//       final data = _extractList(response);
//
//       allProducts.assignAll(data);
//       searchResultProducts.assignAll(data);
//       filteredSearchProducts.assignAll(data);
//       _syncRecentlyViewed();
//
// // Only Home Screen products
//       applyFilters();
//
//       print('Products count: ${products.length}');
//       print('Product API completed successfully.');
//     } catch (e, stackTrace) {
//       errors.add('Product API failed: $e');
//       print('\n========== PRODUCT API ERROR ==========');
//       print('Error: $e');
//       print('Stack trace: $stackTrace');
//     } finally {
//       isProductsLoading.value = false;
//     }
//   }
//
//   // Fetch banners
//   Future<void> _loadBanners(List<String> errors) async {
//     isBannersLoading.value = true;
//     try {
//       print('\n========== BANNER API REQUEST ==========');
//       final response = await _homeService.getBanners();
//       final data = _extractList(response);
//       banners.assignAll(data);
//       print('Banners count: ${banners.length}');
//       print('Banner API completed successfully.');
//     } catch (e, stackTrace) {
//       errors.add('Banner API failed: $e');
//       print('\n========== BANNER API ERROR ==========');
//       print('Error: $e');
//       print('Stack trace: $stackTrace');
//     } finally {
//       isBannersLoading.value = false;
//     }
//   }
//
//   void searchProducts(String query) {
//     searchQuery.value = query;
//
//     _searchDebounce?.cancel();
//
//     final searchText = query.trim().toLowerCase();
//     searchErrorMessage.value = '';
//
//     if (searchText.isEmpty) {
//       _searchRequestId++;
//
//       isSearching.value = false;
//       searchSuggestions.clear();
//
//       searchResultProducts.assignAll(allProducts);
//       //prepareFilterPrice(allProducts);
//       //applyFilters();
//       applySearchFilters();
//
//       return;
//     }
//
//     // Local suggestions from already loaded products
//     searchSuggestions.assignAll(
//       allProducts
//           .where((item) {
//         final name = (item['name'] ??
//             item['product_name'] ??
//             '')
//             .toString()
//             .toLowerCase();
//
//         return name.contains(searchText);
//       })
//           .map((item) => (item['name'] ??
//           item['product_name'] ??
//           '')
//           .toString())
//           .where((name) => name.isNotEmpty)
//           .toSet()
//           .take(6)
//           .toList(),
//     );
//
//
//
//     if (searchText.length < 2) {
//       _searchRequestId++;
//
//       isSearching.value = false;
//
//       searchResultProducts.assignAll(allProducts);
//       // prepareFilterPrice(allProducts);
//       applyFilters();
//
//       return;
//     }
//
//     _searchDebounce = Timer(
//       const Duration(milliseconds: 400),
//           () {
//         _performProductSearch(query.trim());
//       },
//     );
//   }
//
//
//
//   double _getProductPrice(dynamic item) {
//     return double.tryParse(item['price']?.toString() ?? '') ?? 0;
//   }
//
//   double _getProductDiscount(dynamic item) {
//     return double.tryParse(item['discount']?.toString() ?? '') ?? 0;
//   }
//
//
//
//   void applyFilters() {
//     List<dynamic> result = allProducts.toList();
//
//     if (selectedCategoryId.value != null) {
//       result = result.where((item) {
//         final id = int.tryParse(item['category_id']?.toString() ?? '');
//         return id == selectedCategoryId.value;
//       }).toList();
//     }
//
//     if (onlyInStock.value) {
//       result = result.where((item) {
//         final stock = int.tryParse(item['stock']?.toString() ?? '') ?? 0;
//         return stock > 0;
//       }).toList();
//     }
//
//     switch (selectedSort.value) {
//       case 'Price: Low to High':
//         result.sort((a, b) =>
//             _getProductPrice(a).compareTo(_getProductPrice(b)));
//         break;
//
//       case 'Price: High to Low':
//         result.sort((a, b) =>
//             _getProductPrice(b).compareTo(_getProductPrice(a)));
//         break;
//
//       case 'Name: A to Z':
//         result.sort((a, b) {
//           final nameA = (a['name'] ?? a['product_name'] ?? '')
//               .toString()
//               .toLowerCase();
//           final nameB = (b['name'] ?? b['product_name'] ?? '')
//               .toString()
//               .toLowerCase();
//           return nameA.compareTo(nameB);
//         });
//         break;
//
//       case 'Highest Discount':
//         result.sort((a, b) =>
//             _getProductDiscount(b).compareTo(_getProductDiscount(a)));
//         break;
//     }
//
//     products.assignAll(result);
//   }
//
//   void applySearchFilters() {
//     List<dynamic> result = searchResultProducts.toList();
//
//     if (selectedCategoryId.value != null) {
//       result = result.where((item) {
//         final id = int.tryParse(item['category_id']?.toString() ?? '');
//         return id == selectedCategoryId.value;
//       }).toList();
//     }
//
//     if (onlyInStock.value) {
//       result = result.where((item) {
//         final stock = int.tryParse(item['stock']?.toString() ?? '') ?? 0;
//         return stock > 0;
//       }).toList();
//     }
//
//     switch (selectedSort.value) {
//       case 'Price: Low to High':
//         result.sort((a, b) =>
//             _getProductPrice(a).compareTo(_getProductPrice(b)));
//         break;
//
//       case 'Price: High to Low':
//         result.sort((a, b) =>
//             _getProductPrice(b).compareTo(_getProductPrice(a)));
//         break;
//
//       case 'Name: A to Z':
//         result.sort((a, b) {
//           final nameA = (a['name'] ?? a['product_name'] ?? '')
//               .toString()
//               .toLowerCase();
//           final nameB = (b['name'] ?? b['product_name'] ?? '')
//               .toString()
//               .toLowerCase();
//           return nameA.compareTo(nameB);
//         });
//         break;
//
//       case 'Highest Discount':
//         result.sort((a, b) =>
//             _getProductDiscount(b).compareTo(_getProductDiscount(a)));
//         break;
//     }
//
//     filteredSearchProducts.assignAll(result);
//   }
//
//   void clearFilters() {
//     selectedCategoryId.value = null;
//     onlyInStock.value = false;
//     selectedSort.value = 'Recommended';
//
//     applyFilters();
//   }
//
// // Actual Search API Call
//   Future<void> _performProductSearch(String query) async {
//     final requestId = ++_searchRequestId;
//
//     isSearching.value = true;
//     searchErrorMessage.value = '';
//
//     try {
//       print('Smart Search Query: $query');
//
//       final response = await _homeService.searchProducts(query);
//
//       // Ignore old API response
//       if (requestId != _searchRequestId) return;
//
//       if (response['success'] != true) {
//         throw Exception(
//           response['message'] ?? 'Search failed',
//         );
//       }
//
//
//
//       final data = _extractList(response);
//
//       searchResultProducts.assignAll(data);
//       applySearchFilters();
//
// // Save searched text in Recent Searches
//       await addRecentSearch(query);
//
//       print('Smart Search Results: ${data.length}');
//     } catch (e) {
//       if (requestId != _searchRequestId) return;
//
//       searchErrorMessage.value =
//       'Unable to search products. Please try again.';
//
//       print('Smart Search Error: $e');
//     } finally {
//       if (requestId == _searchRequestId) {
//         isSearching.value = false;
//       }
//     }
//   }
//
//
//
//   // ---------------- RECENTLY VIEWED ----------------
//
//   Future<void> loadRecentlyViewed() async {
//     try {
//       final prefs = await SharedPreferences.getInstance();
//       final saved = prefs.getStringList(recentlyViewedKey) ?? [];
//
//       final items = <Map<String, dynamic>>[];
//       for (final raw in saved) {
//         try {
//           final decoded = jsonDecode(raw);
//           if (decoded is Map) {
//             items.add(Map<String, dynamic>.from(decoded));
//           }
//         } catch (_) {
//           // kharab saved entry skip karo
//         }
//       }
//       recentlyViewed.assignAll(items);
//       _syncRecentlyViewed();
//     } catch (e) {
//       print('Recently viewed load error: $e');
//     }
//   }
//
//   Future<void> addRecentlyViewed(Map<String, dynamic> product) async {
//     final id = product['id']?.toString();
//     if (id == null || id.isEmpty) return;
//
//     recentlyViewed.removeWhere((item) => item['id']?.toString() == id);
//     recentlyViewed.insert(0, Map<String, dynamic>.from(product));
//
//     while (recentlyViewed.length > _maxRecentlyViewed) {
//       recentlyViewed.removeLast();
//     }
//
//     await _saveRecentlyViewed();
//   }
//
//   Future<void> clearRecentlyViewed() async {
//     recentlyViewed.clear();
//     final prefs = await SharedPreferences.getInstance();
//     await prefs.remove(recentlyViewedKey);
//   }
//
//   Future<void> _saveRecentlyViewed() async {
//     try {
//       final prefs = await SharedPreferences.getInstance();
//       await prefs.setStringList(
//         recentlyViewedKey,
//         recentlyViewed.map((item) => jsonEncode(item)).toList(),
//       );
//     } catch (e) {
//       print('Recently viewed save error: $e');
//     }
//   }
//
//   // Saved products ko latest API data (price/stock) se update karo
//   // aur jo product ab store me nahi hai use hata do.
//   void _syncRecentlyViewed() {
//     if (allProducts.isEmpty || recentlyViewed.isEmpty) return;
//
//     final fresh = <String, dynamic>{
//       for (final item in allProducts) item['id'].toString(): item,
//     };
//
//     final synced = <Map<String, dynamic>>[];
//     for (final saved in recentlyViewed) {
//       final latest = fresh[saved['id']?.toString()];
//       if (latest != null) {
//         synced.add(Map<String, dynamic>.from(latest as Map));
//       }
//     }
//
//     recentlyViewed.assignAll(synced);
//     _saveRecentlyViewed();
//   }
//
//   static const String recentSearchKey = 'purecart_recent_searches';
//
//   Future<void> loadRecentSearches() async {
//     final prefs = await SharedPreferences.getInstance();
//     final savedSearches = prefs.getStringList(recentSearchKey) ?? [];
//     recentSearches.assignAll(savedSearches);
//   }
//
//
//   Future<void> addRecentSearch(String query) async {
//     final value = query.trim();
//
//     if (value.isEmpty) return;
//
//     recentSearches.removeWhere(
//           (item) => item.toLowerCase() == value.toLowerCase(),
//     );
//
//     recentSearches.insert(0, value);
//
//     if (recentSearches.length > 8) {
//       recentSearches.removeLast();
//     }
//
//     final prefs = await SharedPreferences.getInstance();
//
//     await prefs.setStringList(
//       recentSearchKey,
//       recentSearches.toList(),
//     );
//   }
//
//   Future<void> removeRecentSearch(String query) async {
//     recentSearches.remove(query);
//
//     final prefs = await SharedPreferences.getInstance();
//     await prefs.setStringList(recentSearchKey, recentSearches.toList());
//   }
//
//   Future<void> clearRecentSearches() async {
//     recentSearches.clear();
//
//     final prefs = await SharedPreferences.getInstance();
//     await prefs.remove(recentSearchKey);
//   }
//
//   Future<void> searchNow(String query) async {
//     final value = query.trim();
//     if (value.isEmpty) return;
//
//     _searchDebounce?.cancel();
//
//     searchQuery.value = value;
//     await addRecentSearch(value);
//
//     await _performProductSearch(value);
//   }
//
//
//
//
//   void clearSearch() {
//     _searchDebounce?.cancel();
//     _searchRequestId++;
//
//     searchQuery.value = '';
//     searchSuggestions.clear();
//     searchErrorMessage.value = '';
//     isSearching.value = false;
//
//     searchResultProducts.assignAll(allProducts);
//     filteredSearchProducts.assignAll(allProducts);
//   }
//
//   @override
//   void onClose() {
//     _searchDebounce?.cancel();
//     super.onClose();
//   }
//
//   // // Extract list from API response
//
//   List<dynamic> _extractList(Map<String, dynamic> response) {
//     if (response['success'] != true) {
//       throw Exception(response['message'] ?? 'API request failed');
//     }
//
//     final data = response['data'];
//
//     if (data is List) {
//       return data;
//     }
//
//     for (final key in ['categories', 'products', 'banners', 'results']) {
//       if (response[key] is List) {
//         return response[key] as List<dynamic>;
//       }
//     }
//
//     throw FormatException(
//       'API response mein list nahi mili. '
//           'Keys: ${response.keys.toList()}',
//     );
//   }
// }




import 'dart:async';
import 'dart:convert';

import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../services/home_service.dart';

class HomeController extends GetxController {
  final HomeService _homeService = HomeService();

  // Loading states
  final isLoading = false.obs;
  final isCategoriesLoading = false.obs;
  final isProductsLoading = false.obs;
  final isBannersLoading = false.obs;
  final isSearching = false.obs;

  // Error messages
  final errorMessage = ''.obs;
  final searchErrorMessage = ''.obs;

  // Search state
  final searchQuery = ''.obs;

  final searchSuggestions = <String>[].obs;
  final recentSearches = <String>[].obs;

  Timer? _searchDebounce;
  int _searchRequestId = 0;


  // API data
  final categories = <dynamic>[].obs;
  final products = <dynamic>[].obs;
  final banners = <dynamic>[].obs;

  // Delivery address
  final RxMap<String, dynamic> selectedAddress =
      <String, dynamic>{}.obs;


  // Original products list
  final allProducts = <dynamic>[].obs;

  // Smart Filter State
  final RxnInt selectedCategoryId = RxnInt();

  final onlyInStock = false.obs;


  final selectedSort = 'Recommended'.obs;



// Unfiltered search results
  final searchResultProducts = <dynamic>[].obs;

  // Filtered products for Search Screen
  final filteredSearchProducts = <dynamic>[].obs;

  // Recently viewed products (newest first)
  static const String recentlyViewedKey = 'purecart_recently_viewed';
  static const int _maxRecentlyViewed = 10;
  final recentlyViewed = <Map<String, dynamic>>[].obs;

  // First-time / new user ke liye horizontal "Top Picks"
  List<dynamic> get topPicks {
    final list = allProducts.where((item) {
      final stock = int.tryParse(item['stock']?.toString() ?? '') ?? 0;
      return stock > 0;
    }).toList();

    list.sort((a, b) =>
        _getProductDiscount(b).compareTo(_getProductDiscount(a)));

    return list.take(8).toList();
  }

  @override
  void onInit() {
    super.onInit();
    loadRecentSearches();
    loadRecentlyViewed();
    loadHomeData();
    loadDefaultAddress();
  }



  // Load all home screen data
  Future<void> loadHomeData() async {
    if (isLoading.value) return;

    isLoading.value = true;
    isCategoriesLoading.value = categories.isEmpty;
    isProductsLoading.value = products.isEmpty;
    isBannersLoading.value = banners.isEmpty;
    errorMessage.value = '';

    final errors = <String>[];
    final stopwatch = Stopwatch()..start();

    print('Home data loading started');

    try {
      await Future.wait([
        _loadCategories(errors),
        _loadProducts(errors),
        _loadBanners(errors),
      ]).timeout(const Duration(seconds: 20));

      if (errors.isNotEmpty) {
        errorMessage.value =
        'Some store data could not be loaded. Please try again.';
      }

      print('Categories: ${categories.length}');
      print('Products: ${products.length}');
      print('Banners: ${banners.length}');
      print('Total loading time: ${stopwatch.elapsedMilliseconds} ms');
    } on TimeoutException {
      errorMessage.value = 'Loading is taking too long. Please try again.';
      print('Home data request timed out after 20 seconds.');
    } catch (e, stackTrace) {
      errorMessage.value = 'Unable to load store data.';
      print('Home data error: $e');
      print(stackTrace);
    } finally {
      stopwatch.stop();
      isLoading.value = false;
    }
  }


  // Load Default Delivery Address
  Future<void> loadDefaultAddress() async {
    try {
      final response = await _homeService.getAddresses();

      if (response['success'] == true) {
        setDefaultAddress(response['addresses'] ?? []);
      }
    } catch (e) {
      print('Address API Error: $e');
    }
  }

  void setDefaultAddress(List<dynamic> addresses) {
    final defaultAddress = addresses.firstWhereOrNull(
          (address) =>
      address['is_default'].toString() == '1',
    );

    if (defaultAddress != null) {
      selectedAddress.value =
      Map<String, dynamic>.from(defaultAddress);
    } else if (addresses.isNotEmpty) {
      selectedAddress.value =
      Map<String, dynamic>.from(addresses.first);
    } else {
      selectedAddress.clear();
    }
  }

  Future<void> _loadCategories(List<String> errors) async {
    isCategoriesLoading.value = true;
    try {
      for (var attempt = 1; attempt <= 2; attempt++) {
        try {
          final response = await _homeService.getCategories();
          categories.assignAll(_extractList(response));
          return;
        } catch (e) {
          print('Category attempt $attempt failed: $e');
          if (attempt == 2) {
            errors.add('Category API failed: $e');
          } else {
            await Future.delayed(const Duration(seconds: 1));
          }
        }
      }
    } finally {
      isCategoriesLoading.value = false;
    }
  }

  // Fetch products
  Future<void> _loadProducts(List<String> errors) async {
    isProductsLoading.value = true;
    try {
      print('\n========== PRODUCT API REQUEST ==========');
      final response = await _homeService.getProducts();
      final data = _extractList(response);

      allProducts.assignAll(data);
      searchResultProducts.assignAll(data);
      filteredSearchProducts.assignAll(data);
      _syncRecentlyViewed();

// Only Home Screen products
      applyFilters();

      print('Products count: ${products.length}');
      print('Product API completed successfully.');
    } catch (e, stackTrace) {
      errors.add('Product API failed: $e');
      print('\n========== PRODUCT API ERROR ==========');
      print('Error: $e');
      print('Stack trace: $stackTrace');
    } finally {
      isProductsLoading.value = false;
    }
  }

  // Fetch banners
  Future<void> _loadBanners(List<String> errors) async {
    isBannersLoading.value = true;
    try {
      print('\n========== BANNER API REQUEST ==========');
      final response = await _homeService.getBanners();
      final data = _extractList(response);
      banners.assignAll(data);
      print('Banners count: ${banners.length}');
      print('Banner API completed successfully.');
    } catch (e, stackTrace) {
      errors.add('Banner API failed: $e');
      print('\n========== BANNER API ERROR ==========');
      print('Error: $e');
      print('Stack trace: $stackTrace');
    } finally {
      isBannersLoading.value = false;
    }
  }

  void searchProducts(String query) {
    searchQuery.value = query;

    _searchDebounce?.cancel();

    final searchText = query.trim().toLowerCase();
    searchErrorMessage.value = '';

    if (searchText.isEmpty) {
      _searchRequestId++;

      isSearching.value = false;
      searchSuggestions.clear();

      searchResultProducts.assignAll(allProducts);
      //prepareFilterPrice(allProducts);
      //applyFilters();
      applySearchFilters();

      return;
    }

    // Local suggestions from already loaded products
    searchSuggestions.assignAll(
      allProducts
          .where((item) {
        final name = (item['name'] ??
            item['product_name'] ??
            '')
            .toString()
            .toLowerCase();

        return name.contains(searchText);
      })
          .map((item) => (item['name'] ??
          item['product_name'] ??
          '')
          .toString())
          .where((name) => name.isNotEmpty)
          .toSet()
          .take(6)
          .toList(),
    );



    if (searchText.length < 2) {
      _searchRequestId++;

      isSearching.value = false;

      searchResultProducts.assignAll(allProducts);
      // prepareFilterPrice(allProducts);
      applyFilters();

      return;
    }

    _searchDebounce = Timer(
      const Duration(milliseconds: 400),
          () {
        _performProductSearch(query.trim());
      },
    );
  }



  double _getProductPrice(dynamic item) {
    return double.tryParse(item['price']?.toString() ?? '') ?? 0;
  }

  double _getProductDiscount(dynamic item) {
    return double.tryParse(item['discount']?.toString() ?? '') ?? 0;
  }



  void applyFilters() {
    List<dynamic> result = allProducts.toList();

    if (selectedCategoryId.value != null) {
      result = result.where((item) {
        final id = int.tryParse(item['category_id']?.toString() ?? '');
        return id == selectedCategoryId.value;
      }).toList();
    }

    if (onlyInStock.value) {
      result = result.where((item) {
        final stock = int.tryParse(item['stock']?.toString() ?? '') ?? 0;
        return stock > 0;
      }).toList();
    }

    switch (selectedSort.value) {
      case 'Price: Low to High':
        result.sort((a, b) =>
            _getProductPrice(a).compareTo(_getProductPrice(b)));
        break;

      case 'Price: High to Low':
        result.sort((a, b) =>
            _getProductPrice(b).compareTo(_getProductPrice(a)));
        break;

      case 'Name: A to Z':
        result.sort((a, b) {
          final nameA = (a['name'] ?? a['product_name'] ?? '')
              .toString()
              .toLowerCase();
          final nameB = (b['name'] ?? b['product_name'] ?? '')
              .toString()
              .toLowerCase();
          return nameA.compareTo(nameB);
        });
        break;

      case 'Highest Discount':
        result.sort((a, b) =>
            _getProductDiscount(b).compareTo(_getProductDiscount(a)));
        break;
    }

    products.assignAll(result);
  }

  void applySearchFilters() {
    List<dynamic> result = searchResultProducts.toList();

    if (selectedCategoryId.value != null) {
      result = result.where((item) {
        final id = int.tryParse(item['category_id']?.toString() ?? '');
        return id == selectedCategoryId.value;
      }).toList();
    }

    if (onlyInStock.value) {
      result = result.where((item) {
        final stock = int.tryParse(item['stock']?.toString() ?? '') ?? 0;
        return stock > 0;
      }).toList();
    }

    switch (selectedSort.value) {
      case 'Price: Low to High':
        result.sort((a, b) =>
            _getProductPrice(a).compareTo(_getProductPrice(b)));
        break;

      case 'Price: High to Low':
        result.sort((a, b) =>
            _getProductPrice(b).compareTo(_getProductPrice(a)));
        break;

      case 'Name: A to Z':
        result.sort((a, b) {
          final nameA = (a['name'] ?? a['product_name'] ?? '')
              .toString()
              .toLowerCase();
          final nameB = (b['name'] ?? b['product_name'] ?? '')
              .toString()
              .toLowerCase();
          return nameA.compareTo(nameB);
        });
        break;

      case 'Highest Discount':
        result.sort((a, b) =>
            _getProductDiscount(b).compareTo(_getProductDiscount(a)));
        break;
    }

    filteredSearchProducts.assignAll(result);
  }

  void clearFilters() {
    selectedCategoryId.value = null;
    onlyInStock.value = false;
    selectedSort.value = 'Recommended';

    applyFilters();
  }

// Actual Search API Call
  Future<void> _performProductSearch(String query) async {
    final requestId = ++_searchRequestId;

    isSearching.value = true;
    searchErrorMessage.value = '';

    try {
      print('Smart Search Query: $query');

      final response = await _homeService.searchProducts(query);

      // Ignore old API response
      if (requestId != _searchRequestId) return;

      if (response['success'] != true) {
        throw Exception(
          response['message'] ?? 'Search failed',
        );
      }



      final data = _extractList(response);

      searchResultProducts.assignAll(data);
      applySearchFilters();

// Save searched text in Recent Searches
      await addRecentSearch(query);

      print('Smart Search Results: ${data.length}');
    } catch (e) {
      if (requestId != _searchRequestId) return;

      searchErrorMessage.value =
      'Unable to search products. Please try again.';

      print('Smart Search Error: $e');
    } finally {
      if (requestId == _searchRequestId) {
        isSearching.value = false;
      }
    }
  }



  // ---------------- RECENTLY VIEWED ----------------

  Future<void> loadRecentlyViewed() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final saved = prefs.getStringList(recentlyViewedKey) ?? [];

      final items = <Map<String, dynamic>>[];
      for (final raw in saved) {
        try {
          final decoded = jsonDecode(raw);
          if (decoded is Map) {
            items.add(Map<String, dynamic>.from(decoded));
          }
        } catch (_) {
          // kharab saved entry skip karo
        }
      }
      recentlyViewed.assignAll(items);
      _syncRecentlyViewed();
    } catch (e) {
      print('Recently viewed load error: $e');
    }
  }

  Future<void> addRecentlyViewed(Map<String, dynamic> product) async {
    final id = product['id']?.toString();
    if (id == null || id.isEmpty) return;

    recentlyViewed.removeWhere((item) => item['id']?.toString() == id);
    recentlyViewed.insert(0, Map<String, dynamic>.from(product));

    while (recentlyViewed.length > _maxRecentlyViewed) {
      recentlyViewed.removeLast();
    }

    await _saveRecentlyViewed();
  }

  Future<void> clearRecentlyViewed() async {
    recentlyViewed.clear();
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(recentlyViewedKey);
  }

  Future<void> _saveRecentlyViewed() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(
        recentlyViewedKey,
        recentlyViewed.map((item) => jsonEncode(item)).toList(),
      );
    } catch (e) {
      print('Recently viewed save error: $e');
    }
  }

  // Saved products ko latest API data (price/stock) se update karo
  // aur jo product ab store me nahi hai use hata do.
  void _syncRecentlyViewed() {
    if (allProducts.isEmpty || recentlyViewed.isEmpty) return;

    final fresh = <String, dynamic>{
      for (final item in allProducts) item['id'].toString(): item,
    };

    final synced = <Map<String, dynamic>>[];
    for (final saved in recentlyViewed) {
      final latest = fresh[saved['id']?.toString()];
      if (latest != null) {
        synced.add(Map<String, dynamic>.from(latest as Map));
      }
    }

    recentlyViewed.assignAll(synced);
    _saveRecentlyViewed();
  }

  static const String recentSearchKey = 'purecart_recent_searches';

  Future<void> loadRecentSearches() async {
    final prefs = await SharedPreferences.getInstance();
    final savedSearches = prefs.getStringList(recentSearchKey) ?? [];
    recentSearches.assignAll(savedSearches);
  }


  Future<void> addRecentSearch(String query) async {
    final value = query.trim();

    if (value.isEmpty) return;

    recentSearches.removeWhere(
          (item) => item.toLowerCase() == value.toLowerCase(),
    );

    recentSearches.insert(0, value);

    if (recentSearches.length > 8) {
      recentSearches.removeLast();
    }

    final prefs = await SharedPreferences.getInstance();

    await prefs.setStringList(
      recentSearchKey,
      recentSearches.toList(),
    );
  }

  Future<void> removeRecentSearch(String query) async {
    recentSearches.remove(query);

    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(recentSearchKey, recentSearches.toList());
  }

  Future<void> clearRecentSearches() async {
    recentSearches.clear();

    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(recentSearchKey);
  }

  Future<void> searchNow(String query) async {
    final value = query.trim();
    if (value.isEmpty) return;

    _searchDebounce?.cancel();

    searchQuery.value = value;
    await addRecentSearch(value);

    await _performProductSearch(value);
  }




  void clearSearch() {
    _searchDebounce?.cancel();
    _searchRequestId++;

    searchQuery.value = '';
    searchSuggestions.clear();
    searchErrorMessage.value = '';
    isSearching.value = false;

    searchResultProducts.assignAll(allProducts);
    filteredSearchProducts.assignAll(allProducts);
  }

  @override
  void onClose() {
    _searchDebounce?.cancel();
    super.onClose();
  }

  // // Extract list from API response

  List<dynamic> _extractList(Map<String, dynamic> response) {
    if (response['success'] != true) {
      throw Exception(response['message'] ?? 'API request failed');
    }

    final data = response['data'];

    if (data is List) {
      return data;
    }

    for (final key in ['categories', 'products', 'banners', 'results']) {
      if (response[key] is List) {
        return response[key] as List<dynamic>;
      }
    }

    throw FormatException(
      'API response mein list nahi mili. '
          'Keys: ${response.keys.toList()}',
    );
  }
}
