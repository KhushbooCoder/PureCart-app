
import 'package:shared_preferences/shared_preferences.dart';
import 'app_constants.dart';

class SharedPrefHelper {
  static const String refreshTokenKey = 'refresh_token';

  static Future<void> saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(AppConstants.tokenKey, token.trim());
  }

  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(AppConstants.tokenKey);
  }

  static Future<void> saveRefreshToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(refreshTokenKey, token.trim());
  }

  static Future<String?> getRefreshToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(refreshTokenKey);
  }

  static Future<void> saveAuthTokens({
    required String accessToken,
    String? refreshToken,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(AppConstants.tokenKey, accessToken.trim());
    if (refreshToken != null && refreshToken.trim().isNotEmpty) {
      await prefs.setString(refreshTokenKey, refreshToken.trim());
    }
  }

  static Future<void> clearToken() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(AppConstants.tokenKey);
    await prefs.remove(refreshTokenKey);
    await prefs.remove(AppConstants.isLoggedInKey);
  }

  static Future<bool> isLoggedIn() async {
    final accessToken = await getToken();
    final refreshToken = await getRefreshToken();
    return accessToken != null &&
        accessToken.trim().isNotEmpty &&
        refreshToken != null &&
        refreshToken.trim().isNotEmpty;
  }
}
