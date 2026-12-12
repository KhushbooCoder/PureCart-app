

import 'package:get/get.dart';

import '../routes/app_routes.dart';
import '../services/auth_service.dart';
import '../utils/shared_pref_helper.dart';

class AuthController extends GetxController {
  final AuthService _authService = AuthService();

  // Loading state
  final RxBool isLoading = false.obs;

  // Password visibility state
  final RxBool isPasswordVisible = false.obs;

  // Login API
  Future<void> login({
    required String email,
    required String password,
  }) async {
    if (isLoading.value) return;

    isLoading.value = true;

    try {
      final result = await _authService.login(
        email: email.trim(),
        password: password,
      );

      if (!result.success) {
        Get.snackbar(
          'Login Failed',
          result.message.isNotEmpty
              ? result.message
              : 'Please check your login details.',
          snackPosition: SnackPosition.BOTTOM,
        );
        return;
      }

      // Read access token from login response.
      final token = result.token;

      if (token == null || token.isEmpty) {
        Get.snackbar(
          'Login Error',
          'Login response did not contain a valid access token.',
          snackPosition: SnackPosition.BOTTOM,
        );
        return;
      }

      final refreshToken = result.refreshToken;
      if (refreshToken == null || refreshToken.trim().isEmpty) {
        Get.snackbar(
          'Login Error',
          'Server did not provide a refresh token. Please contact support.',
          snackPosition: SnackPosition.BOTTOM,
        );
        return;
      }

      // Save both tokens for automatic session renewal.
      await SharedPrefHelper.saveAuthTokens(
        accessToken: token,
        refreshToken: refreshToken,
      );

      print('Login successful.');
      print('Access token saved: true');
      print('Refresh token saved: true');

      Get.snackbar(
        'Success',
        result.message.isNotEmpty
            ? result.message
            : 'Login successful!',
        snackPosition: SnackPosition.BOTTOM,
      );

      Get.offAllNamed(AppRoutes.home);
    } catch (error, stackTrace) {
      print('Login error: $error');
      print(stackTrace);

      Get.snackbar(
        'Login Error',
        _getErrorMessage(error),
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isLoading.value = false;
    }
  }

  // Signup API
  Future<void> signup({
    required String name,
    required String email,
    required String mobile,
    required String password,
  }) async {
    if (isLoading.value) return;

    isLoading.value = true;

    try {
      final result = await _authService.signup(
        name: name.trim(),
        email: email.trim(),
        mobile: mobile.trim(),
        password: password,
      );

      if (!result.success) {
        Get.snackbar(
          'Signup Failed',
          result.message.isNotEmpty
              ? result.message
              : 'Unable to create account.',
          snackPosition: SnackPosition.BOTTOM,
        );
        return;
      }

      Get.snackbar(
        'Success',
        result.message.isNotEmpty
            ? result.message
            : 'Registration successful! Please login.',
        snackPosition: SnackPosition.BOTTOM,
      );

      Get.offAllNamed(AppRoutes.login);
    } catch (error, stackTrace) {
      print('Signup error: $error');
      print(stackTrace);

      Get.snackbar(
        'Signup Error',
        _getErrorMessage(error),
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isLoading.value = false;
    }
  }

  // Convert exceptions into readable messages.
  String _getErrorMessage(Object error) {
    return error.toString().replaceFirst(
      'Exception: ',
      '',
    );
  }

  // Toggle password visibility.
  void togglePasswordVisibility() {
    isPasswordVisible.value = !isPasswordVisible.value;
  }
}