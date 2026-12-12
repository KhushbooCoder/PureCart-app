import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:pure_cart/views/settings_screen.dart';
import 'package:pure_cart/views/wishlist_screen.dart';

import '../controllers/profile_controller.dart';
import '../routes/app_routes.dart';
import '../utils/shared_pref_helper.dart';
import 'order_history_screen.dart';

class ProfileScreen extends GetView<ProfileController> {
  const ProfileScreen({super.key});

  static const Color primaryColor = Color(0xFF2E7D32);
  static const Color backgroundColor = Color(0xFFF7F8F5);
  static const Color textColor = Color(0xFF202B3D);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        centerTitle: true,
        backgroundColor: backgroundColor,
        elevation: 0,
        title: const Text(
          'Profile',
          style: TextStyle(
            color: textColor,
            fontSize: 25,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: Obx(() {
        if (controller.isLoading.value && controller.profile.isEmpty) {
          return const Center(
            child: CircularProgressIndicator(color: primaryColor),
          );
        }

        if (controller.profile.isEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.error_outline,
                    color: Colors.red,
                    size: 45,
                  ),
                  const SizedBox(height: 12),
                  const Text('Failed to load profile'),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    onPressed: controller.loadProfile,
                    child: const Text('Retry'),
                  ),
                ],
              ),
            ),
          );
        }

        final name =
            controller.profile['name']?.toString() ?? 'Customer';
        final email = controller.profile['email']?.toString() ?? '';
        final phone = controller.profile['phone']?.toString() ?? '';

        final initials = name
            .trim()
            .split(RegExp(r'\s+'))
            .where((part) => part.isNotEmpty)
            .take(2)
            .map((part) => part[0].toUpperCase())
            .join();

        return RefreshIndicator(
          onRefresh: controller.refreshProfile,
          color: primaryColor,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final width = constraints.maxWidth;

              final isSmallPhone = width < 360;
              final isTablet = width >= 600;

              final horizontalPadding = isSmallPhone
                  ? 12.0
                  : isTablet
                  ? 24.0
                  : 16.0;

              final avatarRadius = isTablet
                  ? 46.0
                  : isSmallPhone
                  ? 34.0
                  : 38.0;

              final tileIconSize = isTablet
                  ? 50.0
                  : isSmallPhone
                  ? 42.0
                  : 46.0;

              final tileFontSize = isSmallPhone ? 15.0 : 16.0;

              final tilePadding = isSmallPhone ? 12.0 : 16.0;

              return Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 600),
                  child: ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: EdgeInsets.fromLTRB(
                      horizontalPadding,
                      12,
                      horizontalPadding,
                      90,
                    ),
                    children: [
                      // Profile Header
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 16,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(22),
                        ),
                        child: Column(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(4),
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: const Color(0xFFDCEEDC),
                                  width: 2,
                                ),
                              ),
                              child: CircleAvatar(
                                radius: avatarRadius,
                                backgroundColor: primaryColor,
                                child: Text(
                                  initials.isEmpty ? 'C' : initials,
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: avatarRadius - 4,
                                    fontWeight: FontWeight.w400,
                                  ),
                                ),
                              ),
                            ),

                            const SizedBox(height: 12),

                            Text(
                              name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: textColor,
                                fontSize: isTablet
                                    ? 21
                                    : isSmallPhone
                                    ? 17
                                    : 19,
                                fontWeight: FontWeight.bold,
                              ),
                            ),

                            const SizedBox(height: 3),

                            Text(
                              email,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                color: Color(0xFF718096),
                                fontSize: 14,
                              ),
                            ),

                            const SizedBox(height: 2),

                            Text(
                              phone,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                color: Color(0xFF718096),
                                fontSize: 13,
                              ),
                            ),

                            const SizedBox(height: 10),

                            OutlinedButton.icon(
                              onPressed: controller.openEditProfile,
                              icon: const Icon(
                                Icons.edit_outlined,
                                size: 18,
                              ),
                              label: const Text('Edit Profile'),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: primaryColor,
                                side: const BorderSide(
                                  color: primaryColor,
                                ),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 18,
                                  vertical: 7,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(24),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 16),

                      // My Orders
                      _buildMenuTile(
                        title: 'My Orders',
                        icon: Icons.inventory_2_outlined,
                        iconColor: primaryColor,
                        iconBackground: const Color(0xFFE8F5E9),
                        iconSize: tileIconSize,
                        fontSize: tileFontSize,
                        horizontalPadding: tilePadding,
                        isSmallPhone: isSmallPhone,
                        isTablet: isTablet,
                        onTap: () {
                          Get.to(() => const OrderHistoryScreen());
                        },
                      ),

                      // My Addresses
                      _buildMenuTile(
                        title: 'My Addresses',
                        icon: Icons.location_on_outlined,
                        iconColor: const Color(0xFF27B58A),
                        iconBackground: const Color(0xFFEAF9F4),
                        iconSize: tileIconSize,
                        fontSize: tileFontSize,
                        horizontalPadding: tilePadding,
                        isSmallPhone: isSmallPhone,
                        isTablet: isTablet,
                        onTap: () {
                          Get.toNamed(AppRoutes.addresses);
                        },
                      ),

                      // Wishlist
                      _buildMenuTile(
                        title: 'Wishlist',
                        icon: Icons.favorite_border,
                        iconColor: const Color(0xFFED6670),
                        iconBackground: const Color(0xFFFFEFF0),
                        iconSize: tileIconSize,
                        fontSize: tileFontSize,
                        horizontalPadding: tilePadding,
                        isSmallPhone: isSmallPhone,
                        isTablet: isTablet,
                        onTap: () {
                          Get.to(() => const WishlistScreen());
                        },
                      ),


                      // Settings
                      _buildMenuTile(
                        title: 'Settings',
                        icon: Icons.settings_outlined,
                        iconColor: const Color(0xFF718096),
                        iconBackground: const Color(0xFFF0F2F5),
                        iconSize: tileIconSize,
                        fontSize: tileFontSize,
                        horizontalPadding: tilePadding,
                        isSmallPhone: isSmallPhone,
                        isTablet: isTablet,
                        onTap: () {
                          Get.to(() => const SettingsScreen());
                        },
                      ),

                      const SizedBox(height: 12),

                      // Logout Button
                      SizedBox(
                        height: isSmallPhone ? 44 : 46,
                        child: ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFFAEFF1),
                            foregroundColor: const Color(0xFFE0525C),
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20),
                            ),
                          ),
                          icon: Icon(
                            Icons.logout,
                            size: isSmallPhone ? 19 : 20,
                          ),
                          label: Text(
                            'Logout',
                            style: TextStyle(
                              fontSize: isSmallPhone ? 15 : 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          onPressed: () {
                            showDialog(
                              context: context,
                              builder: (dialogContext) => AlertDialog(
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                title: const Text(
                                  'Logout',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                content: const Text(
                                  'Are you sure you want to logout from your account?',
                                ),
                                actions: [
                                  TextButton(
                                    onPressed: () {
                                      Navigator.pop(dialogContext);
                                    },
                                    child: const Text(
                                      'Cancel',
                                      style: TextStyle(
                                        color: Colors.grey,
                                      ),
                                    ),
                                  ),
                                  ElevatedButton(
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.red,
                                      foregroundColor: Colors.white,
                                    ),
                                    onPressed: () async {
                                      Navigator.pop(dialogContext);
                                      await SharedPrefHelper.clearToken();
                                      Get.offAllNamed(AppRoutes.login);
                                    },
                                    child: const Text('Logout'),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        );
      }),
    );
  }

  // Responsive Menu Tile
  Widget _buildMenuTile({
    required String title,
    required IconData icon,
    required Color iconColor,
    required Color iconBackground,
    required double iconSize,
    required double fontSize,
    required double horizontalPadding,
    required bool isSmallPhone,
    required bool isTablet,
    required VoidCallback onTap,
  }) {
    final borderRadius = isSmallPhone ? 16.0 : 20.0;

    return Container(
      margin: EdgeInsets.only(
        bottom: isTablet ? 12 : 10,
      ),
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(borderRadius),
        clipBehavior: Clip.antiAlias,
        child: ListTile(
          visualDensity: VisualDensity.standard,
          minVerticalPadding: 8,
          contentPadding: EdgeInsets.symmetric(
            horizontal: horizontalPadding,
            vertical: 6,
          ),
          leading: Container(
            width: iconSize,
            height: iconSize,
            decoration: BoxDecoration(
              color: iconBackground,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(
              icon,
              color: iconColor,
              size: isSmallPhone ? 19 : 21,
            ),
          ),
          title: Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: fontSize,
              fontWeight: FontWeight.w600,
              color: textColor,
            ),
          ),
          trailing: Icon(
            Icons.chevron_right,
            size: isSmallPhone ? 22 : 24,
            color: const Color(0xFF64748B),
          ),
          onTap: onTap,
        ),
      ),
    );
  }
}