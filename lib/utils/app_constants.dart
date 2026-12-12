


class AppConstants {
  // Backend base URL
  static const String baseUrl = 'https://purecart.edugaondev.com';

  // Image base URL
  static const String imageBaseUrl = 'https://purecart.edugaondev.com';

  // Authentication APIs
  static const String loginEndpoint = '/api/auth/login';
  static const String registerEndpoint = '/api/auth/register';
  static const String refreshTokenEndpoint = '/api/auth/refresh-token';

  // Home APIs
  static const String categoryEndpoint = '/api/category';
  static const String productEndpoint = '/api/product';
  static const String bannerEndpoint = '/api/banner';

  // Search API
  // static const String productSearchEndpoint =
  //     '/api/product/search';

  static const String productSearchEndpoint = '/api/product/search';
  static const String productCategoryEndpoint = '/api/product/category';

  // Address APIs
  static const String addressEndpoint = '/api/customer/addresses';
  static const String addAddressEndpoint = addressEndpoint;
  static const String getAddressesEndpoint = addressEndpoint;
  static String updateAddressEndpoint(int id) => '$addressEndpoint/$id';
  static String deleteAddressEndpoint(int id) => '$addressEndpoint/$id';
  static String setDefaultAddressEndpoint(int id) =>
      '$addressEndpoint/$id/default';

  // Order APIs
  static const String placeCodEndpoint = '/api/order/place-cod';
  static const String createPaymentEndpoint = '/api/order/create-payment';
  static const String verifyPaymentEndpoint = '/api/order/verify-payment';
  static const String myOrdersEndpoint = '/api/order/my-orders';
  static String orderDetailsEndpoint(int id) => '/api/order/$id';
  static String trackOrderEndpoint(int id) => '/api/order/track/$id';
  static String cancelOrderEndpoint(int id) => '/api/order/cancel/$id';

  // SharedPreferences keys
  static const String tokenKey = 'token';
  static const String userIdKey = 'userId';
  static const String userNameKey = 'userName';
  static const String isLoggedInKey = 'isLoggedIn';

  // Convert image path into complete URL

  static String getImageUrl(String? image) {
    if (image == null || image.trim().isEmpty) return '';

    final value = image.trim();

    if (value.startsWith('http://') || value.startsWith('https://')) {
      return value;
    }

    final path = value.startsWith('/') ? value : '/$value';

    // Category aur banner paths ko uploads path par normalize karein.
    final normalizedPath = path.startsWith('/api/uploads/')
        ? path.replaceFirst('/api/uploads/', '/uploads/')
        : path;

    return '$imageBaseUrl$normalizedPath';
  }
}
