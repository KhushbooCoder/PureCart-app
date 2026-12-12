import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/profile_controller.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final ProfileController controller = Get.find<ProfileController>();

  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  late final TextEditingController nameController;
  late final TextEditingController phoneController;

  // PureCart Theme Colors
  static const Color primaryColor = Color(0xFF2E7D32);
  static const Color lightGreen = Color(0xFFE8F5E9);
  static const Color backgroundColor = Color(0xFFF7F8F5);
  static const Color textColor = Color(0xFF202B3D);
  static const Color mutedColor = Color(0xFF757575);

  @override
  void initState() {
    super.initState();

    nameController = TextEditingController(
      text: controller.profile['name']?.toString() ?? '',
    );

    phoneController = TextEditingController(
      text: controller.profile['phone']?.toString() ?? '',
    );
  }

  @override
  void dispose() {
    nameController.dispose();
    phoneController.dispose();
    super.dispose();
  }

  // CLOSE SCREEN
  void _closeScreen({bool? result}) {
    if (Get.isSnackbarOpen) {
      Get.closeCurrentSnackbar();
    }

    Navigator.of(context).pop(result);
  }

  // SAVE PROFILE
  Future<void> onSavePressed() async {
    if (controller.isUpdating.value) return;

    if (!formKey.currentState!.validate()) return;

    FocusScope.of(context).unfocus();

    final success = await controller.updateProfile(
      name: nameController.text.trim(),
      phone: phoneController.text.trim(),
    );

    if (!mounted) return;

    if (success) {
      _closeScreen(result: true);
    }
  }

  // CANCEL
  void onCancelPressed() {
    if (controller.isUpdating.value) return;

    _closeScreen();
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final isLoading = controller.isUpdating.value;

      final initial = nameController.text.trim().isNotEmpty
          ? nameController.text.trim()[0].toUpperCase()
          : 'C';

      return PopScope(
        canPop: !isLoading,
        child: Scaffold(
          backgroundColor: backgroundColor,
          appBar: AppBar(
            backgroundColor: backgroundColor,
            surfaceTintColor: Colors.transparent,
            elevation: 0,
            centerTitle: true,
            leading: IconButton(
              onPressed: isLoading ? null : onCancelPressed,
              icon: const Icon(
                Icons.arrow_back,
                color: textColor,
              ),
            ),
            title: const Text(
              'Edit Profile',
              style: TextStyle(
                color: textColor,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          body: SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final screenWidth = constraints.maxWidth;

                final horizontalPadding = screenWidth < 360
                    ? 16.0
                    : screenWidth < 600
                    ? 20.0
                    : 28.0;

                final avatarRadius = screenWidth < 360
                    ? 52.0
                    : screenWidth < 600
                    ? 60.0
                    : 65.0;

                return Form(
                  key: formKey,
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(
                        maxWidth: 560,
                      ),
                      child: ListView(
                        padding: EdgeInsets.fromLTRB(
                          horizontalPadding,
                          25,
                          horizontalPadding,
                          30,
                        ),
                        children: [
                          // AVATAR
                          Center(
                            child: Container(
                              padding: const EdgeInsets.all(5),
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: primaryColor.withValues(
                                    alpha: 0.25,
                                  ),
                                  width: 2,
                                ),
                              ),
                              child: CircleAvatar(
                                radius: avatarRadius,
                                backgroundColor: primaryColor,
                                child: Text(
                                  initial,
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: avatarRadius * 0.72,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ),
                          ),

                          SizedBox(
                            height: screenWidth < 600 ? 35 : 42,
                          ),

                          // FULL NAME
                          const Text(
                            'Full Name',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: textColor,
                            ),
                          ),

                          const SizedBox(height: 10),

                          TextFormField(
                            controller: nameController,
                            enabled: !isLoading,
                            textCapitalization:
                            TextCapitalization.words,
                            onChanged: (_) => setState(() {}),
                            decoration: _decoration(
                              'Enter your full name',
                              Icons.person_outline,
                            ),
                            validator: (value) {
                              if (value == null ||
                                  value.trim().isEmpty) {
                                return 'Please enter your name';
                              }

                              if (value.trim().length < 2) {
                                return 'Name must be at least 2 characters';
                              }

                              return null;
                            },
                          ),

                          const SizedBox(height: 24),

                          // PHONE NUMBER
                          const Text(
                            'Phone Number',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: textColor,
                            ),
                          ),

                          const SizedBox(height: 10),

                          TextFormField(
                            controller: phoneController,
                            enabled: !isLoading,
                            keyboardType: TextInputType.phone,
                            maxLength: 10,
                            decoration: _decoration(
                              'Enter your phone number',
                              Icons.phone_outlined,
                            ).copyWith(counterText: ''),
                            validator: (value) {
                              if (value == null ||
                                  value.trim().isEmpty) {
                                return 'Please enter your phone number';
                              }

                              if (!RegExp(r'^[0-9]{10}$')
                                  .hasMatch(value.trim())) {
                                return 'Enter a valid 10 digit phone number';
                              }

                              return null;
                            },
                          ),

                          const SizedBox(height: 35),

                          // SAVE CHANGES
                          SizedBox(
                            height: 56,
                            child: ElevatedButton(
                              onPressed:
                              isLoading ? null : onSavePressed,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: primaryColor,
                                foregroundColor: Colors.white,
                                disabledBackgroundColor:
                                primaryColor.withValues(
                                  alpha: 0.6,
                                ),
                                elevation: 0,
                                shape: RoundedRectangleBorder(
                                  borderRadius:
                                  BorderRadius.circular(14),
                                ),
                              ),
                              child: isLoading
                                  ? const SizedBox(
                                height: 24,
                                width: 24,
                                child:
                                CircularProgressIndicator(
                                  color: Colors.white,
                                  strokeWidth: 2.5,
                                ),
                              )
                                  : const Text(
                                'Save Changes',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 17,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),

                          const SizedBox(height: 15),

                          // CANCEL
                          SizedBox(
                            height: 54,
                            child: OutlinedButton(
                              onPressed:
                              isLoading ? null : onCancelPressed,
                              style: OutlinedButton.styleFrom(
                                foregroundColor: primaryColor,
                                side: BorderSide(
                                  color: primaryColor.withValues(
                                    alpha: 0.4,
                                  ),
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius:
                                  BorderRadius.circular(14),
                                ),
                              ),
                              child: const Text(
                                'Cancel',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      );
    });
  }

  // INPUT DECORATION
  InputDecoration _decoration(String hint, IconData icon) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(
        color: mutedColor,
        fontSize: 14,
      ),
      prefixIcon: Icon(
        icon,
        color: primaryColor,
        size: 21,
      ),
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 18,
        vertical: 19,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(
          color: Color(0xFFE5E7EB),
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(
          color: primaryColor,
          width: 1.5,
        ),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(
          color: Colors.red,
        ),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(
          color: Colors.red,
          width: 1.5,
        ),
      ),
    );
  }
}
