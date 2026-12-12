

import 'api_service.dart';

class ProfileService {
  final ApiService _apiService = ApiService();

  // GET PROFILE
  Future<Map<String, dynamic>> getProfile() {
    return _apiService.get('/api/customer/profile');
  }

  // UPDATE PROFILE
  Future<Map<String, dynamic>> updateProfile({
    required String name,
    required String phone,
  }) {
    return _apiService.put(
      '/api/customer/profile',
      body: {
        'name': name,
        'phone': phone,
      },
    );
  }
}
