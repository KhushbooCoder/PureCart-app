import 'package:get/get.dart';

import '../services/home_service.dart';

class CategoriesController extends GetxController {
  final HomeService _homeService = HomeService();

  final isLoading = false.obs;
  final errorMessage = ''.obs;
  final categories = <dynamic>[].obs;

  @override
  void onInit() {
    super.onInit();
    loadCategories();
  }

  Future<void> loadCategories() async {
    isLoading.value = true;
    errorMessage.value = '';

    try {
      final response = await _homeService.getCategories();

      if (response['success'] == true) {
        categories.assignAll(response['data'] as List? ?? []);
      } else {
        errorMessage.value = response['message'] ?? 'Failed to load categories.';
      }
    } catch (e) {
      errorMessage.value = 'Failed to load categories.';
    } finally {
      isLoading.value = false;
    }
  }
}
