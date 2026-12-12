



import '../models/auth_model.dart';
import '../utils/app_constants.dart';
import 'api_service.dart';

class AuthService {
  final ApiService _apiService = ApiService();

  // Login API
  Future<AuthModel> login({
    required String email,
    required String password,
  }) async {
    final response = await _apiService.post(
      AppConstants.loginEndpoint,
      body: {
        'email': email,
        'password': password,
      },
    );

    return AuthModel.fromJson(response);
  }

  // Signup API
  Future<AuthModel> signup({
    required String name,
    required String email,
    required String mobile,
    required String password,
  }) async {
    final response = await _apiService.post(
      AppConstants.registerEndpoint,
      body: {
        'name': name,
        'email': email,
        'mobile': mobile,
        'password': password,
      },
    );

    return AuthModel.fromJson(response);

  }
}
