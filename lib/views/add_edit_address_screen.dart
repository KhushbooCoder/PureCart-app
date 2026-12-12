
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/address_controller.dart';

class AddEditAddressScreen extends StatefulWidget {
  final Map<String, dynamic>? address;

  const AddEditAddressScreen({
    super.key,
    this.address,
  });

  @override
  State<AddEditAddressScreen> createState() =>
      _AddEditAddressScreenState();
}

class _AddEditAddressScreenState
    extends State<AddEditAddressScreen> {
  final AddressController controller =
  Get.find<AddressController>();

  final _formKey = GlobalKey<FormState>();

  final fullNameController = TextEditingController();
  final phoneController = TextEditingController();
  final addressLine1Controller = TextEditingController();
  final addressLine2Controller = TextEditingController();
  final cityController = TextEditingController();
  final stateController = TextEditingController();
  final pincodeController = TextEditingController();
  final countryController = TextEditingController();

  String addressType = 'home';
  bool isDefault = false;

  bool get isEditing => widget.address != null;

  @override
  void initState() {
    super.initState();

    final address = widget.address;

    if (address != null) {
      fullNameController.text =
          (address['full_name'] ?? '').toString();
      phoneController.text =
          (address['phone'] ?? '').toString();
      addressLine1Controller.text =
          (address['address_line1'] ?? '').toString();
      addressLine2Controller.text =
          (address['address_line2'] ?? '').toString();
      cityController.text =
          (address['city'] ?? '').toString();
      stateController.text =
          (address['state'] ?? '').toString();
      pincodeController.text =
          (address['pincode'] ?? '').toString();
      countryController.text =
          (address['country'] ?? 'India').toString();

      addressType =
          (address['address_type'] ?? 'home').toString();

      isDefault = controller.isDefault(address);
    } else {
      countryController.text = 'India';
    }
  }

  @override
  void dispose() {
    fullNameController.dispose();
    phoneController.dispose();
    addressLine1Controller.dispose();
    addressLine2Controller.dispose();
    cityController.dispose();
    stateController.dispose();
    pincodeController.dispose();
    countryController.dispose();
    super.dispose();
  }

  String? validateRequired(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'This field is required';
    }
    return null;
  }

  Future<void> saveAddress() async {
    if (!_formKey.currentState!.validate()) return;

    final addressData = <String, dynamic>{
      'full_name': fullNameController.text.trim(),
      'phone': phoneController.text.trim(),
      'address_line1': addressLine1Controller.text.trim(),
      'address_line2': addressLine2Controller.text.trim(),
      'city': cityController.text.trim(),
      'state': stateController.text.trim(),
      'pincode': pincodeController.text.trim(),
      'country': countryController.text.trim(),
      'address_type': addressType,
      'is_default': isDefault,
    };

    bool success;

    if (isEditing) {
      final addressId = int.tryParse(
        widget.address!['id'].toString(),
      );

      if (addressId == null) {
        if (Get.isSnackbarOpen) {
          Get.closeCurrentSnackbar();
        }
        Get.snackbar('Error', 'Invalid address ID');
        return;
      }

      success = await controller.updateAddress(
        addressId,
        addressData,
      );
    } else {
      success = await controller.addAddress(addressData);
    }

    if (success && mounted) {
      Get.back();
      Future.delayed(const Duration(milliseconds: 300), () {
        Get.snackbar(
          'Success',
          isEditing ? 'Address updated successfully' : 'Address added successfully',
          snackPosition: SnackPosition.BOTTOM,
        );
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F8FA),
      appBar: AppBar(
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 0,
        automaticallyImplyLeading: false,
        leadingWidth: 60,

        leading: Padding(
          padding: const EdgeInsets.only(left: 16),
          child: Center(
            child: SizedBox(
              height: 43,
              width: 43,
              child: InkWell(
                onTap: () => Get.back(),
                borderRadius: BorderRadius.circular(10),
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: const Color(0xFFEAF0EB)),
                  ),
                  child: const Icon(
                    Icons.arrow_back_rounded,
                    size: 18,
                  ),
                ),
              ),
            ),
          ),
        ),
        title: Text(
          isEditing ? 'Edit Address' : 'Add Address',
          style: const TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
       // backgroundColor: Colors.white,
        foregroundColor: Colors.black,
       // elevation: 0,
      ),


      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _field(
              'Full Name',
              fullNameController,
              icon: Icons.person_outline,
            ),
            _field(
              'Phone Number',
              phoneController,
              icon: Icons.phone_outlined,
              keyboardType: TextInputType.phone,
              validator: (value) {
                if (value == null ||
                    !RegExp(r'^[0-9]{10}$').hasMatch(value.trim())) {
                  return 'Enter a valid 10-digit phone number';
                }
                return null;
              },
            ),
            _field(
              'Address Line 1',
              addressLine1Controller,
              icon: Icons.location_on_outlined,
            ),
            _field(
              'Address Line 2 (Optional)',
              addressLine2Controller,
              icon: Icons.map_outlined,
              required: false,
            ),
            _field('City', cityController),
            _field('State', stateController),
            _field(
              'PIN Code',
              pincodeController,
              keyboardType: TextInputType.number,
              validator: (value) {
                if (value == null ||
                    !RegExp(r'^[0-9]{6}$').hasMatch(value.trim())) {
                  return 'Enter a valid 6-digit PIN code';
                }
                return null;
              },
            ),
            _field('Country', countryController),

            const SizedBox(height: 8),

            const Text(
              'Address Type',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),

            DropdownButtonFormField<String>(
              initialValue: addressType,
              decoration: _decoration('Select address type'),
              items: const [
                DropdownMenuItem(
                  value: 'home',
                  child: Text('Home'),
                ),
                DropdownMenuItem(
                  value: 'work',
                  child: Text('Work'),
                ),
                DropdownMenuItem(
                  value: 'other',
                  child: Text('Other'),
                ),
              ],
              onChanged: (value) {
                if (value != null) {
                  setState(() => addressType = value);
                }
              },
            ),

            const SizedBox(height: 12),

            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              value: isDefault,
              activeColor: const Color(0xFF16A34A),
              title: const Text('Set as default address'),
              onChanged: (value) {
                setState(() => isDefault = value ?? false);
              },
            ),

            const SizedBox(height: 20),

            // Obx(
            //       () => SizedBox(
            //     height: 52,
            //     child: ElevatedButton(
            //       onPressed: controller.isSaving.value
            //           ? null
            //           : saveAddress,
            //       style: ElevatedButton.styleFrom(
            //         backgroundColor: const Color(0xFF16A34A),
            //         foregroundColor: Colors.white,
            //         shape: RoundedRectangleBorder(
            //           borderRadius: BorderRadius.circular(12),
            //         ),
            //       ),
            //       child: controller.isSaving.value
            //           ? const CircularProgressIndicator(
            //         color: Colors.white,
            //       )
            //           : Text(
            //         isEditing
            //             ? 'Update Address'
            //             : 'Save Address',
            //         style: const TextStyle(
            //           fontWeight: FontWeight.bold,
            //           fontSize: 16,
            //         ),
            //       ),
            //     ),
            //   ),
            // ),

            Obx(
                  () => SizedBox(
                height: 52,
                width: double.infinity,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: controller.isSaving.value
                        ? null
                        : const LinearGradient(
                      colors: [
                        Color(0xFF21B53A),
                        Color(0xFF0B7824),
                      ],
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                    ),
                    color: controller.isSaving.value
                        ? Colors.grey.shade400
                        : null,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: controller.isSaving.value
                        ? []
                        : [
                      BoxShadow(
                        color: const Color(0xFF07852B).withValues(alpha: 0.25),
                        blurRadius: 14,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  child: ElevatedButton(
                    onPressed: controller.isSaving.value ? null : saveAddress,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      disabledBackgroundColor: Colors.transparent,
                      shadowColor: Colors.transparent,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: controller.isSaving.value
                        ? const SizedBox(
                      height: 22,
                      width: 22,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2.5,
                      ),
                    )
                        : Text(
                      isEditing ? 'Update Address' : 'Save Address',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ),
                ),
              ),
            )
          ],
        ),
      ),
    );
  }

  Widget _field(
      String label,
      TextEditingController textController, {
        IconData? icon,
        TextInputType keyboardType = TextInputType.text,
        bool required = true,
        String? Function(String?)? validator,
      }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: TextFormField(
        controller: textController,
        keyboardType: keyboardType,
        decoration: _decoration(label, icon: icon),
        validator: required
            ? validator ?? validateRequired
            : validator,
      ),
    );
  }

  InputDecoration _decoration(
      String label, {
        IconData? icon,
      }) {
    return InputDecoration(
      labelText: label,
      prefixIcon: icon == null ? null : Icon(icon),
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.grey.shade200),
      ),
    );
  }
}
