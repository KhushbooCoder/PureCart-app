

import 'package:get/get.dart';

import '../services/api_service.dart';

class CartController extends GetxController {
  final ApiService _api = ApiService();

  final cartItems = <Map<String, dynamic>>[].obs;
  final wishlistItems = <Map<String, dynamic>>[].obs;

  final isLoading = false.obs;
  final isUpdating = false.obs;

  // Prevent duplicate requests for the same product.
  final Set<String> _addingProductIds = <String>{};
  final Set<String> _wishlistRequests = <String>{};
  final Set<String> _updatingCartIds = <String>{};

  @override
  void onInit() {
    super.onInit();
    loadWishlist();
    loadCart();
  }

  int _toInt(dynamic value, {int fallback = 1}) {
    if (value == null) return fallback;
    if (value is num) return value.toInt();
    return int.tryParse(value.toString()) ?? fallback;
  }

  double _toDouble(dynamic value) {
    if (value == null) return 0.0;
    if (value is num) return value.toDouble();
    return double.tryParse(value.toString()) ?? 0.0;
  }

  bool _sameId(dynamic first, dynamic second) {
    if (first == null || second == null) return false;
    return first.toString() == second.toString();
  }

  String _errorText(dynamic error) {
    return error.toString().replaceFirst('Exception: ', '');
  }

  // Show one Snackbar at a time.
  void _showMessage(String title, String message) {
    if (Get.isSnackbarOpen) {
      Get.closeCurrentSnackbar();
    }

    Get.snackbar(
      title,
      message,
      snackPosition: SnackPosition.BOTTOM,
      duration: const Duration(seconds: 2),
    );
  }

  // Load the logged-in user's cart.
  // Set showError to false when another action handles the error.
  Future<bool> loadCart({bool showError = true}) async {
    isLoading.value = true;

    try {
      final response = await _api.get('/api/cart');

      if (response['success'] != true) {
        throw Exception(response['message'] ?? 'Could not load cart');
      }

      final data = response['data'];

      if (data is List) {
        cartItems.assignAll(
          data.whereType<Map>().map((rawItem) {
            final item = Map<String, dynamic>.from(rawItem);
            final product = item['product'];
            final normalized = product is Map
                ? <String, dynamic>{
                    ...Map<String, dynamic>.from(product),
                    ...item,
                  }
                : item;

            if (normalized['product_id'] == null && product is Map) {
              normalized['product_id'] = product['id'];
            }

            normalized['quantity'] = _toInt(normalized['quantity']);
            normalized['price'] = _toDouble(normalized['price']);

            return normalized;
          }),
        );
      } else {
        cartItems.clear();
      }

      return true;
    } catch (e) {
      if (showError) {
        _showMessage('Cart Error', _errorText(e));
      }
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  // Add a product to the backend cart.
  Future<bool> addToCart(Map<String, dynamic> product) async {
    final productId = product['product_id'] ?? product['id'];

    if (productId == null) {
      _showMessage('Error', 'Product ID is missing');
      return false;
    }

    final id = productId.toString();

    if (_addingProductIds.contains(id)) return false;

    _addingProductIds.add(id);
    isUpdating.value = true;

    try {
      final response = await _api.post(
        '/api/cart/add',
        body: {
          'product_id': productId,
          'quantity': _toInt(product['quantity']),
        },
      );

      if (response['success'] != true) {
        throw Exception(response['message'] ?? 'Could not add product');
      }

      // Do not show a second Snackbar if cart refresh fails.
      final refreshed = await loadCart(showError: false);

      if (refreshed) {
        _showMessage('Success', 'Product added to cart');
      } else {
        _showMessage(
          'Added',
          'Product was added. Cart could not be refreshed; reopen the cart.',
        );
      }
      return true;
    } catch (e) {
      _showMessage('Cart Error', _errorText(e));
      return false;
    } finally {
      _addingProductIds.remove(id);
      isUpdating.value =
          _addingProductIds.isNotEmpty || _updatingCartIds.isNotEmpty;
    }
  }

  Future<void> increaseQuantity(dynamic cartItemId) async {
    final index = cartItems.indexWhere(
      (item) => _sameId(item['id'], cartItemId),
    );

    if (index == -1) return;

    final newQuantity = _toInt(cartItems[index]['quantity']) + 1;
    await _updateQuantity(cartItemId, newQuantity);
  }

  Future<void> decreaseQuantity(dynamic cartItemId) async {
    final index = cartItems.indexWhere(
      (item) => _sameId(item['id'], cartItemId),
    );

    if (index == -1) return;

    final quantity = _toInt(cartItems[index]['quantity']);

    if (quantity <= 1) {
      await removeFromCart(cartItemId);
    } else {
      await _updateQuantity(cartItemId, quantity - 1);
    }
  }

  Future<void> _updateQuantity(dynamic cartItemId, int quantity) async {
    final id = cartItemId.toString();

    if (_updatingCartIds.contains(id)) return;

    _updatingCartIds.add(id);
    isUpdating.value = true;

    try {
      final response = await _api.put(
        '/api/cart/update/$cartItemId',
        body: {'quantity': quantity},
      );

      if (response['success'] != true) {
        throw Exception(response['message'] ?? 'Quantity update failed');
      }

      final index = cartItems.indexWhere(
        (item) => _sameId(item['id'], cartItemId),
      );

      if (index != -1) {
        final updated = Map<String, dynamic>.from(cartItems[index]);
        updated['quantity'] = quantity;
        cartItems[index] = updated;
      }
    } catch (e) {
      _showMessage('Cart Error', _errorText(e));
      await loadCart(showError: false);
    } finally {
      _updatingCartIds.remove(id);
      isUpdating.value =
          _addingProductIds.isNotEmpty || _updatingCartIds.isNotEmpty;
    }
  }

  Future<void> removeFromCart(dynamic cartItemId) async {
    final id = cartItemId.toString();

    if (_updatingCartIds.contains(id)) return;

    _updatingCartIds.add(id);
    isUpdating.value = true;

    try {
      final response = await _api.delete('/api/cart/remove/$cartItemId');

      if (response['success'] != true) {
        throw Exception(response['message'] ?? 'Could not remove product');
      }

      cartItems.removeWhere((item) => _sameId(item['id'], cartItemId));
    } catch (e) {
      _showMessage('Cart Error', _errorText(e));
      await loadCart(showError: false);
    } finally {
      _updatingCartIds.remove(id);
      isUpdating.value =
          _addingProductIds.isNotEmpty || _updatingCartIds.isNotEmpty;
    }
  }

  Future<void> clearCart() async {
    if (isUpdating.value) return;

    isUpdating.value = true;

    try {
      final response = await _api.delete('/api/cart/clear');

      if (response['success'] != true) {
        throw Exception(response['message'] ?? 'Could not clear cart');
      }

      cartItems.clear();
    } catch (e) {
      _showMessage('Cart Error', _errorText(e));
      await loadCart(showError: false);
    } finally {
      isUpdating.value =
          _addingProductIds.isNotEmpty || _updatingCartIds.isNotEmpty;
    }
  }

  double get total {
    return cartItems.fold<double>(0.0, (sum, item) {
      return sum + (_toDouble(item['price']) * _toInt(item['quantity']));
    });
  }

  // Load wishlist without displaying errors during initial startup.
  Future<bool> loadWishlist({bool showError = false}) async {
    try {
      final response = await _api.get('/api/wishlist');

      if (response['success'] != true) {
        throw Exception(response['message'] ?? 'Wishlist load failed');
      }

      final data = response['data'];

      if (data is List) {
        wishlistItems.assignAll(
          data.whereType<Map>().map((rawItem) {
            final item = Map<String, dynamic>.from(rawItem);
            final product = item['product'];
            final normalized = product is Map
                ? <String, dynamic>{
                    ...Map<String, dynamic>.from(product),
                    ...item,
                  }
                : item;

            if (normalized['product_id'] == null && product is Map) {
              normalized['product_id'] = product['id'];
            }
            return normalized;
          }),
        );
      } else {
        wishlistItems.clear();
      }

      return true;
    } catch (e) {
      if (showError) {
        _showMessage('Wishlist Error', _errorText(e));
      }
      return false;
    }
  }

  Future<void> addToWishlist(Map<String, dynamic> product) async {
    final productId = product['product_id'] ?? product['id'];

    if (productId == null) {
      _showMessage('Error', 'Product ID is missing');
      return;
    }

    final id = productId.toString();

    if (_wishlistRequests.contains(id)) return;

    _wishlistRequests.add(id);

    try {
      final response = await _api.post(
        '/api/wishlist/add',
        body: {'product_id': productId},
      );

      if (response['success'] != true) {
        throw Exception(response['message'] ?? 'Wishlist add failed');
      }

      await loadWishlist();

      _showMessage('Success', 'Product added to wishlist');
    } catch (e) {
      _showMessage('Wishlist Error', _errorText(e));
    } finally {
      _wishlistRequests.remove(id);
    }
  }

  Future<void> removeFromWishlist(dynamic wishlistId) async {
    final item = wishlistItems.firstWhereOrNull(
      (entry) => _sameId(entry['id'], wishlistId),
    );

    final productId = item?['product_id']?.toString();

    if (productId != null && _wishlistRequests.contains(productId)) {
      return;
    }

    if (productId != null) _wishlistRequests.add(productId);

    try {
      final response = await _api.delete('/api/wishlist/remove/$wishlistId');

      if (response['success'] != true) {
        throw Exception(response['message'] ?? 'Wishlist remove failed');
      }

      wishlistItems.removeWhere((entry) => _sameId(entry['id'], wishlistId));
    } catch (e) {
      _showMessage('Wishlist Error', _errorText(e));
    } finally {
      if (productId != null) _wishlistRequests.remove(productId);
    }
  }

  bool isWishlisted(dynamic productId) {
    return wishlistItems.any((item) {
      final nestedProduct = item['product'];
      final savedProductId =
          item['product_id'] ??
          (nestedProduct is Map ? nestedProduct['id'] : null);
      return _sameId(savedProductId, productId);
    });
  }

  Future<void> toggleWishlist(Map<String, dynamic> product) async {
    final productId = product['product_id'] ?? product['id'];

    if (productId == null) return;

    final id = productId.toString();

    if (_wishlistRequests.contains(id)) return;

    final existingItem = wishlistItems.firstWhereOrNull(
      (item) => _sameId(item['product_id'], productId),
    );

    if (existingItem != null) {
      await removeFromWishlist(existingItem['id']);
    } else {
      await addToWishlist(product);
    }
  }

  // Check if a product is already in the cart.
  bool isInCart(dynamic productId) {
    return cartItems.any((item) => _sameId(item['product_id'], productId));
  }

// Remove a cart item using product id.
  Future<void> removeFromCartByProductId(dynamic productId) async {
    final item = cartItems.firstWhereOrNull(
          (entry) => _sameId(entry['product_id'], productId),
    );

    if (item == null) return;

    await removeFromCart(item['id']);
  }
}
