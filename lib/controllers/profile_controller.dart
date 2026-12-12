
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../services/profile_service.dart';
import '../views/edit_profile_screen.dart';

class ProfileController extends GetxController {
  final ProfileService _profileService = ProfileService();

  final RxMap<String, dynamic> profile =
      <String, dynamic>{}.obs;

  final RxBool isLoading = false.obs;
  final RxBool isUpdating = false.obs;

  @override
  void onInit() {
    super.onInit();
    loadProfile();
  }

  // GET PROFILE
  Future<void> loadProfile() async {
    isLoading.value = true;

    try {
      final response = await _profileService.getProfile();

      if (_isSuccess(response)) {
        final data = response['data'] ?? response;

        if (data is Map) {
          profile.assignAll(
            Map<String, dynamic>.from(data),
          );
        }
      } else {
        _showError(
          response['message']?.toString() ??
              'Failed to load profile',
        );
      }
    } catch (e) {
      debugPrint('Load Profile Error: $e');
      _showError('Unable to load profile');
    } finally {
      isLoading.value = false;
    }
  }

  // REFRESH PROFILE
  Future<void> refreshProfile() => loadProfile();

  // UPDATE PROFILE
  Future<bool> updateProfile({
    required String name,
    required String phone,
  }) async {
    if (isUpdating.value) return false;

    isUpdating.value = true;

    try {
      final response = await _profileService.updateProfile(
        name: name,
        phone: phone,
      );

      if (_isSuccess(response)) {
        profile['name'] = name;
        profile['phone'] = phone;
        profile.refresh();

        return true;
      }

      _showError(
        response['message']?.toString() ??
            'Profile update failed',
      );

      return false;
    } catch (e) {
      debugPrint('Update Profile Error: $e');
      _showError('Something went wrong. Please try again.');
      return false;
    } finally {
      isUpdating.value = false;
    }
  }

  // OPEN EDIT PROFILE SCREEN
  Future<void> openEditProfile() async {
    final result = await Get.to<bool>(
          () => const EditProfileScreen(),
    );

    if (result == true) {
      if (Get.isSnackbarOpen) {
        Get.closeCurrentSnackbar();
      }

      Get.snackbar(
        'Success',
        'Profile updated successfully',
        snackPosition: SnackPosition.BOTTOM,
        margin: const EdgeInsets.all(16),
      );
    }
  }

  // CHECK API SUCCESS
  bool _isSuccess(Map<String, dynamic> response) {
    return response['success'] == true;
  }

  // ERROR SNACKBAR
  void _showError(String message) {
    if (Get.isSnackbarOpen) {
      Get.closeCurrentSnackbar();
    }

    Get.snackbar(
      'Error',
      message,
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.red.shade600,
      colorText: Colors.white,
      margin: const EdgeInsets.all(16),
    );
  }
}
