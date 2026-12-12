import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../routes/app_routes.dart';
import '../utils/shared_pref_helper.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool pushNotifications = true;
  bool darkMode = false;

  static const Color green = Color(0xFF2E7D32);
  static const Color lightGreen = Color(0xFFE8F5E9);
  static const Color background = Color(0xFFF7F8F5);
  static const Color textColor = Color(0xFF202B3D);
  static const Color mutedColor = Color(0xFF586D89);

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF172337),
        elevation: 0,
        toolbarHeight: 46,
        title: const Text(
          'Settings',
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),

      body: LayoutBuilder(
        builder: (context, constraints) {
          final isTablet = constraints.maxWidth >= 600;

          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 720),
              child: ListView(
                padding: EdgeInsets.fromLTRB(
                  isTablet ? 22 : 12,
                  14,
                  isTablet ? 22 : 12,
                  24,
                ),
                children: [

                  // PREFERENCES
                  const Padding(
                    padding: EdgeInsets.only(bottom: 10),
                    child: Text(
                      'PREFERENCES',
                      style: TextStyle(
                        fontSize: 11,
                        color: mutedColor,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 1,
                      ),
                    ),
                  ),

                  // Push Notifications
                  Container(
                    margin: const EdgeInsets.only(bottom: 7),
                    child: Material(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      clipBehavior: Clip.antiAlias,
                      child: SwitchListTile(
                        value: pushNotifications,
                        onChanged: (value) {
                          setState(() {
                            pushNotifications = value;
                          });
                        },
                        secondary: Container(
                          width: 34,
                          height: 34,
                          decoration: BoxDecoration(
                            color: lightGreen,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(
                            Icons.notifications_none,
                            color: green,
                            size: 19,
                          ),
                        ),
                        title: const Text(
                          'Push Notifications',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: textColor,
                          ),
                        ),
                        activeTrackColor: green,
                        inactiveTrackColor: const Color(0xFFC8E6C9),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12,
                        ),
                      ),
                    ),
                  ),

                  // Dark Mode
                  Container(
                    margin: const EdgeInsets.only(bottom: 26),
                    child: Material(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      clipBehavior: Clip.antiAlias,
                      child: SwitchListTile(
                        value: darkMode,
                        onChanged: (value) {
                          setState(() {
                            darkMode = value;
                          });
                        },
                        secondary: Container(
                          width: 34,
                          height: 34,
                          decoration: BoxDecoration(
                            color: lightGreen,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(
                            Icons.nightlight_outlined,
                            color: green,
                            size: 19,
                          ),
                        ),
                        title: const Text(
                          'Dark Mode',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: textColor,
                          ),
                        ),
                        activeTrackColor: green,
                        inactiveTrackColor: const Color(0xFFC8E6C9),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12,
                        ),
                      ),
                    ),
                  ),

                  // ACCOUNT
                  const Padding(
                    padding: EdgeInsets.only(bottom: 10),
                    child: Text(
                      'ACCOUNT',
                      style: TextStyle(
                        fontSize: 11,
                        color: mutedColor,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 1,
                      ),
                    ),
                  ),

                  const Padding(
                    padding: EdgeInsets.only(bottom: 10),
                    child: Text(
                      'SUPPORT',
                      style: TextStyle(
                        fontSize: 11,
                        color: mutedColor,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 1,
                      ),
                    ),
                  ),

                  // Help & Support
                  Container(
                    margin: const EdgeInsets.only(bottom: 7),
                    child: Material(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      clipBehavior: Clip.antiAlias,
                      child: ListTile(
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        leading: const Icon(
                          Icons.help_outline,
                          color: Color(0xFFFF9800),
                          size: 19,
                        ),
                        title: const Text(
                          'Help & Support',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: textColor,
                          ),
                        ),
                        trailing: const Icon(
                          Icons.chevron_right,
                          size: 20,
                          color: mutedColor,
                        ),
                        onTap: () {
                          if (Get.isSnackbarOpen) {
                            Get.closeCurrentSnackbar();
                          }

                          Get.snackbar(
                            'Help & Support',
                            'Help & Support feature is coming soon.',
                            snackPosition: SnackPosition.BOTTOM,
                          );
                        },
                      ),
                    ),
                  ),

                  // Privacy Policy
                  Container(
                    margin: const EdgeInsets.only(bottom: 26),
                    child: Material(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      clipBehavior: Clip.antiAlias,
                      child: ListTile(
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        leading: const Icon(
                          Icons.description_outlined,
                          color: Color(0xFF2583FF),
                          size: 19,
                        ),
                        title: const Text(
                          'Privacy Policy',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: textColor,
                          ),
                        ),
                        trailing: const Icon(
                          Icons.chevron_right,
                          size: 20,
                          color: mutedColor,
                        ),
                        onTap: () {
                          if (Get.isSnackbarOpen) {
                            Get.closeCurrentSnackbar();
                          }

                          Get.snackbar(
                            'Privacy Policy',
                            'Privacy Policy feature is coming soon.',
                            snackPosition: SnackPosition.BOTTOM,
                          );
                        },
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
