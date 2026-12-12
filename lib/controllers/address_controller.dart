import 'package:get/get.dart';

import '../services/address_service.dart';

class AddressController extends GetxController {
  final AddressService _addressService = AddressService();

  // Observable state
  final RxList<Map<String, dynamic>> addresses =
      <Map<String, dynamic>>[].obs;

  final RxBool isLoading = false.obs;
  final RxBool isSaving = false.obs;
  final RxString errorMessage = ''.obs;

  @override
  void onInit() {
    super.onInit();
    fetchAddresses();
  }

  void _showSnackbar(String title, String message) {
    if (Get.isSnackbarOpen) {
      Get.closeCurrentSnackbar();
    }
    Get.snackbar(title, message, snackPosition: SnackPosition.BOTTOM);
  }

  // // Fetch address list
  // Future<void> fetchAddresses() async {
  //   try {
  //     isLoading.value = true;
  //     errorMessage.value = '';
  //
  //     final result = await _addressService.getAddresses();
  //
  //     addresses.assignAll(result);
  //   } catch (e) {
  //     errorMessage.value = e.toString().replaceFirst('Exception: ', '');
  //     _showSnackbar('Error', errorMessage.value);
  //   } finally {
  //     isLoading.value = false;
  //   }
  // }

  Future<void>? _fetchAddressesTask;

  Future<void> fetchAddresses() {
    if (_fetchAddressesTask != null) return _fetchAddressesTask!;
    final task = _fetchAddresses();
    _fetchAddressesTask = task;
    return task.whenComplete(() {
      _fetchAddressesTask = null;
    });
  }

  Future<void> _fetchAddresses() async {
    try {
      isLoading.value = true;
      errorMessage.value = '';

      final result = await _addressService.getAddresses();

      // Convert addresses into a new list.
      final List<Map<String, dynamic>> addressList =
      result.map((address) => Map<String, dynamic>.from(address)).toList();

      if (addressList.isNotEmpty) {
        // Find the first default address.
        int defaultIndex = addressList.indexWhere((address) {
          return isDefault(address);
        });

        // If no default exists, select the first address.
        if (defaultIndex == -1) {
          defaultIndex = 0;
        }

        // Keep only one default address.
        for (int i = 0; i < addressList.length; i++) {
          addressList[i]['is_default'] = i == defaultIndex ? 1 : 0;
        }
      }

      addresses.assignAll(addressList);
    } catch (e) {
      errorMessage.value = e.toString().replaceFirst('Exception: ', '');
      _showSnackbar('Error', errorMessage.value);
    } finally {
      isLoading.value = false;
    }
  }

  // // Add address
  // Future<bool> addAddress(
  //     Map<String, dynamic> addressData,
  //     ) async {
  //   try {
  //     isSaving.value = true;
  //
  //     await _addressService.addAddress(
  //       addressData: addressData,
  //     );
  //
  //     await fetchAddresses();
  //
  //     _showSnackbar('Success', 'Address added successfully');
  //     return true;
  //   } catch (e) {
  //     _showSnackbar(
  //       'Error',
  //       e.toString().replaceFirst('Exception: ', ''),
  //     );
  //     return false;
  //   } finally {
  //     isSaving.value = false;
  //   }
  // }

  Future<bool> addAddress(Map<String, dynamic> addressData) async {
    try {
      isSaving.value = true;
      await _addressService.addAddress(addressData: addressData);
      await fetchAddresses();
      return true; // snackbar यहाँ से हटा दिया
    } catch (e) {
      _showSnackbar('Error', e.toString().replaceFirst('Exception: ', ''));
      return false;
    } finally {
      isSaving.value = false;
    }
  }

  // Update address
  Future<bool> updateAddress(
      int addressId,
      Map<String, dynamic> addressData,
      ) async {
    try {
      isSaving.value = true;

      await _addressService.updateAddress(
        addressId: addressId,
        addressData: addressData,
      );

      await fetchAddresses();

      //_showSnackbar('Success', 'Address updated successfully');
      return true;
    } catch (e) {
      _showSnackbar(
        'Error',
        e.toString().replaceFirst('Exception: ', ''),
      );
      return false;
    } finally {
      isSaving.value = false;
    }
  }

  // Delete address
  Future<bool> deleteAddress(int addressId) async {
    try {
      await _addressService.deleteAddress(
        addressId: addressId,
      );

      await fetchAddresses();

      _showSnackbar('Success', 'Address deleted successfully');
      return true;
    } catch (e) {
      _showSnackbar(
        'Error',
        e.toString().replaceFirst('Exception: ', ''),
      );
      return false;
    }
  }

  // Set default address
  Future<bool> setDefaultAddress(int addressId) async {
    try {
      await _addressService.setDefaultAddress(
        addressId: addressId,
      );

      await fetchAddresses();

      _showSnackbar('Success', 'Default address updated');
      return true;
    } catch (e) {
      _showSnackbar(
        'Error',
        e.toString().replaceFirst('Exception: ', ''),
      );
      return false;
    }
  }

  // Check whether an address is default
  bool isDefault(Map<String, dynamic> address) {
    final value = address['is_default'];

    return value == true || value == 1 || value == '1';
  }
}
