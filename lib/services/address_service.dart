
import '../utils/app_constants.dart';
import 'api_service.dart';

class AddressService {
  final ApiService _apiService = ApiService();

  // Fetch all addresses
  Future<List<Map<String, dynamic>>> getAddresses() async {
    final response = await _apiService.get(AppConstants.getAddressesEndpoint);

    if (response['success'] != true) {
      throw Exception(response['message'] ?? 'Failed to fetch addresses');
    }

    final addresses = response['addresses'];

    if (addresses is! List) {
      throw Exception('Invalid address response from server');
    }

    return addresses
        .whereType<Map>()
        .map((address) => Map<String, dynamic>.from(address))
        .toList();
  }

  // Add new address
  Future<Map<String, dynamic>> addAddress({
    required Map<String, dynamic> addressData,
  }) async {
    final response = await _apiService.post(
      AppConstants.addAddressEndpoint,
      body: addressData,
    );

    if (response['success'] != true) {
      throw Exception(response['message'] ?? 'Failed to add address');
    }

    return response;
  }

  // // Update address
  // Future<Map<String, dynamic>> updateAddress({
  //   required int addressId,
  //   required Map<String, dynamic> addressData,
  // }) async {
  //   final response = await _apiService.put(
  //     AppConstants.updateAddressEndpoint(addressId),
  //     body: addressData,
  //   );
  //
  //   if (response['success'] != true) {
  //     throw Exception(response['message'] ?? 'Failed to update address');
  //   }
  //
  //   return response;
  // }

  // Update address
  Future<Map<String, dynamic>> updateAddress({
    required int addressId,
    required Map<String, dynamic> addressData,
  }) async {
    final response = await _apiService.put(
      AppConstants.updateAddressEndpoint(addressId),
      body: addressData,
    );

    if (response['success'] != true) {
      throw Exception(response['message'] ?? 'Failed to update address');
    }

    return response;
  }

  // Delete address
  Future<Map<String, dynamic>> deleteAddress({required int addressId}) async {
    final response = await _apiService.delete(
      AppConstants.deleteAddressEndpoint(addressId),
    );

    if (response['success'] != true) {
      throw Exception(response['message'] ?? 'Failed to delete address');
    }

    return response;
  }

  // Set default address
  Future<Map<String, dynamic>> setDefaultAddress({
    required int addressId,
  }) async {
    final response = await _apiService.put(
      AppConstants.setDefaultAddressEndpoint(addressId),
      body: {},
    );

    if (response['success'] != true) {
      throw Exception(response['message'] ?? 'Failed to set default address');
    }

    return response;
  }
}
