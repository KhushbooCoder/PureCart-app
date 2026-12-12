import 'package:get/get.dart';

import 'home_controller.dart';

/// "All Products" screen ka search + filter + sort.
/// Data HomeController.allProducts se aata hai (alag API call nahi).
class ProductsController extends GetxController {
  final HomeController _home = Get.find<HomeController>();

  // Search
  final searchQuery = ''.obs;

  // Applied filters (list me ye lag chuke hain)
  final RxnInt selectedCategoryId = RxnInt();
  final onlyInStock = false.obs;
  final selectedSort = 'Recommended'.obs;

  // Bottom sheet ke andar ki draft values (Apply dabane par hi lagti hain)
  final RxnInt draftCategoryId = RxnInt();
  final draftInStock = false.obs;
  final draftSort = 'Recommended'.obs;

  // Screen pe dikhne wale products
  final visibleProducts = <dynamic>[].obs;

  static const sortOptions = <String>[
    'Recommended',
    'Price: Low to High',
    'Price: High to Low',
    'Name: A to Z',
    'Highest Discount',
  ];

  @override
  void onInit() {
    super.onInit();

    applyFilters();

    // Pull-to-refresh / API load hone par list apne aap update ho
    ever(_home.allProducts, (_) => applyFilters());
  }

  int get activeFilterCount {
    var count = 0;
    if (selectedCategoryId.value != null) count++;
    if (onlyInStock.value) count++;
    if (selectedSort.value != 'Recommended') count++;
    return count;
  }

  void setSearch(String value) {
    searchQuery.value = value;
    applyFilters();
  }

  void clearSearch() => setSearch('');

  // Sheet khulte waqt applied values draft me copy karo
  void loadDraftFromApplied() {
    draftCategoryId.value = selectedCategoryId.value;
    draftInStock.value = onlyInStock.value;
    draftSort.value = selectedSort.value;
  }

  void applyDraft() {
    selectedCategoryId.value = draftCategoryId.value;
    onlyInStock.value = draftInStock.value;
    selectedSort.value = draftSort.value;
    applyFilters();
  }

  void clearDraft() {
    draftCategoryId.value = null;
    draftInStock.value = false;
    draftSort.value = 'Recommended';
  }

  void clearAllFilters() {
    clearDraft();
    selectedCategoryId.value = null;
    onlyInStock.value = false;
    selectedSort.value = 'Recommended';
    applyFilters();
  }

  void applyFilters() {
    List<dynamic> result = _home.allProducts.toList();

    final query = searchQuery.value.trim().toLowerCase();
    if (query.isNotEmpty) {
      result = result.where((item) {
        final name =
        (item['name'] ?? item['product_name'] ?? '').toString().toLowerCase();
        return name.contains(query);
      }).toList();
    }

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
        result.sort((a, b) => _price(a).compareTo(_price(b)));
        break;
      case 'Price: High to Low':
        result.sort((a, b) => _price(b).compareTo(_price(a)));
        break;
      case 'Name: A to Z':
        result.sort((a, b) => _name(a).compareTo(_name(b)));
        break;
      case 'Highest Discount':
        result.sort((a, b) => _discount(b).compareTo(_discount(a)));
        break;
    }

    visibleProducts.assignAll(result);
  }

  double _price(dynamic item) =>
      double.tryParse(item['price']?.toString() ?? '') ?? 0;

  double _discount(dynamic item) =>
      double.tryParse(item['discount']?.toString() ?? '') ?? 0;

  String _name(dynamic item) =>
      (item['name'] ?? item['product_name'] ?? '').toString().toLowerCase();
}