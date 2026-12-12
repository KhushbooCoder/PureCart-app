

import '../utils/app_constants.dart';
import 'api_service.dart';

class HomeService {
  final ApiService _apiService = ApiService();

  // Get Categories
  Future<Map<String, dynamic>> getCategories() {
    return _apiService.get(AppConstants.categoryEndpoint);
  }

  // Get Products
  Future<Map<String, dynamic>> getProducts() {
    return _apiService.get(AppConstants.productEndpoint);
  }

  // Get Banners
  Future<Map<String, dynamic>> getBanners() {
    return _apiService.get(AppConstants.bannerEndpoint);
  }

  // Get Saved Addresses
  Future<Map<String, dynamic>> getAddresses() {
    return _apiService.get(AppConstants.addressEndpoint);
  }


  Future<Map<String, dynamic>> searchProducts(String query) {
    final endpoint =
        '${AppConstants.productSearchEndpoint}'
        '?q=${Uri.encodeQueryComponent(query)}';

    return _apiService.get(endpoint);
  }

  Future<Map<String, dynamic>> getProductsByCategory(int categoryId) {
    return _apiService.get(
      '${AppConstants.productCategoryEndpoint}/$categoryId',
    );
  }
}
