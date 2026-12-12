


import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:http/io_client.dart';

import '../routes/app_routes.dart';
import '../utils/app_constants.dart';
import '../utils/shared_pref_helper.dart';

class ApiService {
  static final ApiService _instance = ApiService._internal();

  factory ApiService() => _instance;

  ApiService._internal();

  late final http.Client _client = _buildClient();

  Future<bool>? _refreshFuture;

  bool _redirectingToLogin = false;

  static const Duration _timeout = Duration(seconds: 25);

  http.Client _buildClient() {
    final ioClient = HttpClient()
      ..maxConnectionsPerHost = 6
      ..idleTimeout = const Duration(seconds: 20);

    return IOClient(ioClient);
  }

  Future<Map<String, dynamic>> get(String endpoint) {
    return _sendRequest(endpoint, method: 'GET');
  }

  Future<Map<String, dynamic>> post(
      String endpoint, {
        required Map<String, dynamic> body,
      }) {
    return _sendRequest(
      endpoint,
      method: 'POST',
      body: body,
    );
  }

  Future<Map<String, dynamic>> put(
      String endpoint, {
        required Map<String, dynamic> body,
      }) {
    return _sendRequest(
      endpoint,
      method: 'PUT',
      body: body,
    );
  }

  Future<Map<String, dynamic>> delete(String endpoint) {
    return _sendRequest(endpoint, method: 'DELETE');
  }

  Future<Map<String, dynamic>> _sendRequest(
      String endpoint, {
        required String method,
        Map<String, dynamic>? body,
      }) async {
    final uri = Uri.parse('${AppConstants.baseUrl}$endpoint');

    final stopwatch = Stopwatch()..start();

    try {
      var token = await SharedPrefHelper.getToken();

      // Do not attach old token to authentication endpoints.
      final isAuthEndpoint =
          endpoint == AppConstants.loginEndpoint ||
              endpoint == AppConstants.registerEndpoint ||
              endpoint == AppConstants.refreshTokenEndpoint;

      if (isAuthEndpoint) {
        token = null;
      }

      print('========== API REQUEST ==========');
      print('Method: $method');
      print('URL: $uri');

      var response = await _executeRequest(
        uri,
        method: method,
        body: body,
        token: token,
      );

      // Handle expired access token.
      if (response.statusCode == 401 && !isAuthEndpoint) {
        print('Access token expired. Refreshing token...');

        final refreshed = await _refreshAccessToken();

        if (refreshed) {
          token = await SharedPrefHelper.getToken();

          print('Retrying original API request...');

          response = await _executeRequest(
            uri,
            method: method,
            body: body,
            token: token,
          );

          if (response.statusCode == 401) {
            print('API still returning 401 after refresh.');
            await _expireSession();
          }
        } else {
          print('Token refresh failed.');
          await _expireSession();
        }
      }

      print(
        'API RESPONSE: $method $uri | '
            'Status: ${response.statusCode} | '
            'Time: ${stopwatch.elapsedMilliseconds} ms',
      );

      if (response.statusCode < 200 ||
          response.statusCode >= 300) {
        print('API ERROR STATUS: ${response.statusCode}');
        print('API ERROR BODY: ${response.body}');

        throw Exception(_extractError(response));
      }

      final dynamic decoded;

      try {
        decoded = jsonDecode(response.body);
      } on FormatException catch (error) {
        print('JSON FORMAT ERROR: $error');

        throw Exception(
          'Server returned an invalid JSON response.',
        );
      }

      if (decoded is Map<String, dynamic>) {
        return decoded;
      }

      throw Exception(
        'Unexpected response format. Expected a JSON object.',
      );
    } on TimeoutException catch (error, stackTrace) {
      print('========== API TIMEOUT ERROR ==========');
      print(error);
      print(stackTrace);

      throw Exception(
        'Server response is taking too long. Please try again.',
      );
    } on SocketException catch (error, stackTrace) {
      print('========== API SOCKET ERROR ==========');
      print(error);
      print(stackTrace);

      throw Exception(
        'Network connection failed: ${error.message}',
      );
    } on HandshakeException catch (error, stackTrace) {
      print('========== API SSL ERROR ==========');
      print(error);
      print(stackTrace);

      throw Exception(
        'SSL connection failed: ${error.message}',
      );
    } on http.ClientException catch (error, stackTrace) {
      print('========== API CLIENT ERROR ==========');
      print(error);
      print(stackTrace);

      throw Exception(
        'HTTP client error: ${error.message}',
      );
    } catch (error, stackTrace) {
      print('========== API UNKNOWN ERROR ==========');
      print(error);
      print(stackTrace);

      rethrow;
    } finally {
      stopwatch.stop();
    }
  }

  Future<http.Response> _executeRequest(
      Uri uri, {
        required String method,
        required String? token,
        Map<String, dynamic>? body,
      }) async {
    final headers = <String, String>{
      'Accept': 'application/json',
      'Content-Type': 'application/json',
      if (token != null && token.trim().isNotEmpty)
        'Authorization': 'Bearer ${token.trim()}',
    };

    switch (method) {
      case 'GET':
        return _client
            .get(uri, headers: headers)
            .timeout(_timeout);

      case 'POST':
        return _client
            .post(
          uri,
          headers: headers,
          body: jsonEncode(body ?? {}),
        )
            .timeout(_timeout);

      case 'PUT':
        return _client
            .put(
          uri,
          headers: headers,
          body: jsonEncode(body ?? {}),
        )
            .timeout(_timeout);

      case 'DELETE':
        return _client
            .delete(uri, headers: headers)
            .timeout(_timeout);

      default:
        throw Exception('Unsupported HTTP method: $method');
    }
  }

  // Prevent multiple simultaneous refresh requests.
  Future<bool> _refreshAccessToken() {
    final runningRefresh = _refreshFuture;

    if (runningRefresh != null) {
      return runningRefresh;
    }

    final refreshTask = _performRefresh();

    _refreshFuture = refreshTask;

    return refreshTask.whenComplete(() {
      _refreshFuture = null;
    });
  }

  Future<bool> _performRefresh() async {
    final refreshToken =
    await SharedPrefHelper.getRefreshToken();

    if (refreshToken == null ||
        refreshToken.trim().isEmpty) {
      print('Refresh token not found.');
      return false;
    }

    try {
      final uri = Uri.parse(
        '${AppConstants.baseUrl}'
            '${AppConstants.refreshTokenEndpoint}',
      );

      print('========== REFRESH TOKEN REQUEST ==========');
      print('URL: $uri');

      final response = await _client
          .post(
        uri,
        headers: const {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'refresh_token': refreshToken,
        }),
      )
          .timeout(_timeout);

      print(
        'REFRESH API STATUS: ${response.statusCode}',
      );

      if (response.statusCode == 401 ||
          response.statusCode == 403) {
        print('Refresh token invalid or expired.');
        return false;
      }

      if (response.statusCode < 200 ||
          response.statusCode >= 300) {
        print(
          'Refresh API server error: ${response.statusCode}',
        );

        throw Exception(
          'Token refresh service unavailable '
              '(${response.statusCode}).',
        );
      }

      final decoded = jsonDecode(response.body);

      if (decoded is! Map) {
        print('Invalid refresh API response format.');
        return false;
      }

      final root = Map<String, dynamic>.from(decoded);

      final dataValue = root['data'];

      final data = dataValue is Map
          ? Map<String, dynamic>.from(dataValue)
          : <String, dynamic>{};

      final newAccessToken =
          root['access_token'] ??
              root['token'] ??
              data['access_token'] ??
              data['token'];

      final rotatedRefreshToken =
          root['refresh_token'] ??
              data['refresh_token'];

      if (newAccessToken == null ||
          newAccessToken.toString().trim().isEmpty) {
        print(
          'Refresh response does not contain access_token.',
        );
        return false;
      }

      await SharedPrefHelper.saveAuthTokens(
        accessToken: newAccessToken.toString(),
        refreshToken: rotatedRefreshToken?.toString(),
      );

      print('Access token refreshed successfully.');

      return true;
    } on TimeoutException catch (error, stackTrace) {
      print('========== REFRESH TIMEOUT ERROR ==========');
      print(error);
      print(stackTrace);
      rethrow;
    } on SocketException catch (error, stackTrace) {
      print('========== REFRESH SOCKET ERROR ==========');
      print(error);
      print(stackTrace);
      rethrow;
    } on HandshakeException catch (error, stackTrace) {
      print('========== REFRESH SSL ERROR ==========');
      print(error);
      print(stackTrace);
      rethrow;
    } on http.ClientException catch (error, stackTrace) {
      print('========== REFRESH CLIENT ERROR ==========');
      print(error);
      print(stackTrace);
      rethrow;
    } on FormatException catch (error, stackTrace) {
      print('========== REFRESH JSON ERROR ==========');
      print(error);
      print(stackTrace);
      return false;
    } catch (error, stackTrace) {
      print('========== REFRESH UNKNOWN ERROR ==========');
      print(error);
      print(stackTrace);
      rethrow;
    }
  }

  // Clear session and redirect to login.
  Future<void> _expireSession() async {
    await SharedPrefHelper.clearToken();

    if (_redirectingToLogin) return;

    _redirectingToLogin = true;

    try {
      if (Get.currentRoute != AppRoutes.login) {
        Get.offAllNamed(AppRoutes.login);
      }
    } catch (error) {
      print('Login navigation error: $error');
    } finally {
      Future<void>.delayed(
        const Duration(seconds: 2),
            () {
          _redirectingToLogin = false;
        },
      );
    }
  }

  String _extractError(http.Response response) {
    try {
      final data = jsonDecode(response.body);

      if (data is Map && data['message'] != null) {
        return data['message'].toString();
      }
    } catch (error) {
      print('Unable to decode API error response: $error');
    }

    return 'Request failed (${response.statusCode}).';
  }
}
