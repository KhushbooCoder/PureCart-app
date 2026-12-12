

import 'user_model.dart';

class AuthModel {
  final bool success;
  final String message;
  final String? token;
  final String? refreshToken;
  final UserModel? user;

  AuthModel({
    required this.success,
    required this.message,
    this.token,
    this.refreshToken,
    this.user,
  });

  factory AuthModel.fromJson(Map<String, dynamic> json) {
    // Backend auth responses may put tokens under data or at the root.
    final dataValue = json['data'];
    final data = dataValue is Map
        ? Map<String, dynamic>.from(dataValue)
        : <String, dynamic>{};
    final userValue = json['user'] ?? data['user'];
    final userData = userValue is Map
        ? Map<String, dynamic>.from(userValue)
        : null;

    final accessToken = json['access_token'] ??
        json['token'] ??
        json['accessToken'] ??
        data['access_token'] ??
        data['token'] ??
        data['accessToken'];
    final refresh = json['refresh_token'] ??
        json['refreshToken'] ??
        data['refresh_token'] ??
        data['refreshToken'];

    final status = json['success'] == true ||
        json['status'] == true ||
        json['status'] == 'success' ||
        json['status'] == 200;

    return AuthModel(
      success: status,
      message: json['message']?.toString() ?? '',
      token: accessToken?.toString(),
      refreshToken: refresh?.toString(),
      user: userData == null ? null : UserModel.fromJson(userData),
    );
  }
}
