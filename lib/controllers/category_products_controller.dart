import 'package:get/get.dart';

import '../services/home_service.dart';

class CategoryProductsController extends GetxController {
  final HomeService _homeService = HomeService();

  final products = <dynamic>[].obs;
  final isLoading = false.obs;
  final errorMessage = ''.obs;

  late final int categoryId;
  late final String categoryName;

  @override
  void onInit() {
    super.onInit();

    categoryId = Get.arguments['categoryId'] as int;
    categoryName = Get.arguments['categoryName'] as String;

    loadProducts();
  }

  Future<void> loadProducts() async {
    isLoading.value = true;
    errorMessage.value = '';

    try {
      final response = await _homeService.getProductsByCategory(categoryId);

      if (response['success'] == true) {
        products.assignAll(response['data'] as List? ?? []);
      } else {
        errorMessage.value = response['message'] ?? 'Failed to load products.';
      }
    } catch (e) {
      errorMessage.value = 'Failed to load products.';
    } finally {
      isLoading.value = false;
    }
  }
}
