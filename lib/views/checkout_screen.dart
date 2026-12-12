import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/address_controller.dart';
import '../controllers/cart_controller.dart';
import '../controllers/order_controller.dart';
import '../routes/app_routes.dart';
import '../utils/app_constants.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final OrderController orderController = Get.isRegistered<OrderController>()
      ? Get.find<OrderController>()
      : Get.put(OrderController());

  final AddressController addressController =
  Get.isRegistered<AddressController>()
      ? Get.find<AddressController>()
      : Get.put(AddressController());

  final CartController cartController = Get.isRegistered<CartController>()
      ? Get.find<CartController>()
      : Get.put(CartController());

  final RxnInt selectedAddressId = RxnInt();

  String paymentMethod = 'cod';
  String checkoutType = 'cart';
  bool _isSubmitting = false;
  bool _showAllAddresses = false;

  Map<String, dynamic> buyNowProduct = {};
  int buyNowQuantity = 1;

  static const Color primaryGreen = Color(0xFF07852B);
  static const Color lightGreen = Color(0xFFEAF8EC);
  static const Color pageBackground = Color(0xFFF7FAF8);

  double _screenWidth(BuildContext context) => MediaQuery.sizeOf(context).width;

  bool _isCompact(BuildContext context) => _screenWidth(context) < 380;

  bool _isTablet(BuildContext context) => _screenWidth(context) >= 600;

  @override
  void initState() {
    super.initState();

    final arguments = Get.arguments;
    if (arguments is Map) {
      checkoutType = arguments['type']?.toString() ?? 'cart';
      if (arguments['product'] is Map) {
        buyNowProduct =
        Map<String, dynamic>.from(arguments['product'] as Map);
      }
      buyNowQuantity =
          int.tryParse(arguments['quantity']?.toString() ?? '') ?? 1;
      if (buyNowQuantity < 1) buyNowQuantity = 1;
    }

    _loadAddresses();
  }

  Future<void> _loadAddresses() async {
    await addressController.fetchAddresses();
    if (!mounted || addressController.addresses.isEmpty) return;

    final defaultAddress = addressController.addresses.firstWhereOrNull(
          (address) => addressController.isDefault(address),
    );
    final selected = defaultAddress ?? addressController.addresses.first;
    selectedAddressId.value =
        int.tryParse(selected['id']?.toString() ?? '');
  }

  double _toDouble(dynamic value) =>
      double.tryParse(value?.toString() ?? '') ?? 0;

  int _toInt(dynamic value, {int fallback = 1}) =>
      int.tryParse(value?.toString() ?? '') ?? fallback;

  List<Map<String, dynamic>> get _products {
    if (checkoutType == 'buyNow') {
      return [
        {
          ...buyNowProduct,
          'quantity': buyNowQuantity,
        }
      ];
    }
    return cartController.cartItems.toList();
  }

  double get _subtotal {
    if (checkoutType == 'buyNow') {
      return _toDouble(buyNowProduct['price']) * buyNowQuantity;
    }
    return cartController.total;
  }

  double _deliveryCharge(double subtotal) {
    if (subtotal >= 500) return 0;
    if (subtotal >= 300) return 25;
    return 40;
  }

  String _addressText(Map<String, dynamic> address) {
    return [
      address['address_line1'],
      address['address_line2'],
      address['city'],
      address['state'],
      address['pincode'],
      address['country'],
    ]
        .where((value) =>
    value != null && value.toString().trim().isNotEmpty)
        .join(', ');
  }

  Future<void> _openAddAddress({Map<String, dynamic>? address}) async {
    await Get.toNamed(
      AppRoutes.addEditAddress,
      arguments: address,
    );
    await _loadAddresses();
  }

  Future<void> _placeOrder() async {
    if (_isSubmitting || orderController.isVerifyingPayment.value) return;

    final addressId = selectedAddressId.value;
    if (addressId == null) {
      Get.snackbar(
        'Address Required',
        'Please select a delivery address',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      if (paymentMethod == 'razorpay') {
        int? productId;
        if (checkoutType == 'buyNow') {
          productId = int.tryParse(buyNowProduct['id']?.toString() ?? '');
          if (productId == null) {
            Get.snackbar('Error', 'Invalid product');
            return;
          }
        }

        await orderController.startRazorpayPayment(
          addressId: addressId,
          productId: productId,
          quantity: checkoutType == 'buyNow' ? buyNowQuantity : null,
        );
        return;
      }

      Map<String, dynamic>? response;
      if (checkoutType == 'cart') {
        response = await orderController.placeCartCod(
          addressId: addressId,
        );
      } else {
        final productId =
        int.tryParse(buyNowProduct['id']?.toString() ?? '');
        if (productId == null) {
          Get.snackbar('Error', 'Invalid product');
          return;
        }

        response = await orderController.placeBuyNowCod(
          addressId: addressId,
          productId: productId,
          quantity: buyNowQuantity,
        );
      }

      if (response?['success'] == true) {
        if (checkoutType == 'cart') {
          await cartController.loadCart();
        }
        Get.offAllNamed(
          AppRoutes.orderSuccess,
          arguments: response,
        );
      } else {
        Get.snackbar(
          'Order Failed',
          response?['message'] ?? 'Unable to place order',
          snackPosition: SnackPosition.BOTTOM,
        );
      }
    } catch (e) {
      Get.snackbar('Error', e.toString());
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  Widget _sectionTitle(
      IconData icon,
      String title, {
        Widget? trailing,
      }) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 360;
        return Row(
          children: [
            Icon(icon, color: primaryGreen, size: compact ? 22 : 25),
            SizedBox(width: compact ? 9 : 12),
            Expanded(
              child: Text(
                title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: compact ? 15 : 18,
                  fontWeight: FontWeight.w800,
                  color: const Color(0xFF172B32),
                ),
              ),
            ),
            if (trailing != null) ...[
              const SizedBox(width: 6),
              trailing,
            ],
          ],
        );
      },
    );
  }

  String _productImageUrl(Map<String, dynamic> item) {
    final nested = item['product'];
    final product = nested is Map
        ? Map<String, dynamic>.from(nested)
        : <String, dynamic>{};

    dynamic rawImage;
    for (final source in [item, product]) {
      for (final key in [
        'image',
        'image_url',
        'product_image',
        'thumbnail',
        'photo',
      ]) {
        final value = source[key];
        if (value != null && value.toString().trim().isNotEmpty) {
          rawImage = value;
          break;
        }
      }
      if (rawImage != null) break;

      final images = source['images'];
      if (images is List && images.isNotEmpty) {
        final first = images.first;
        if (first is Map) {
          rawImage = first['url'] ?? first['image'] ?? first['path'];
        } else {
          rawImage = first;
        }
        if (rawImage != null && rawImage.toString().trim().isNotEmpty) {
          break;
        }
        rawImage = null;
      }
    }

    final raw = rawImage?.toString().trim();
    if (raw == null || raw.isEmpty || raw.toLowerCase() == 'null') {
      debugPrint('Checkout product image missing. Item keys: ${item.keys.toList()}');
      debugPrint('Checkout nested product keys: ${product.keys.toList()}');
      return '';
    }

    final resolved = AppConstants.getImageUrl(raw);
    debugPrint('Checkout product image URL: $resolved');
    return resolved;
  }

  Widget _productImage(String imageUrl) {
    final width = Get.context == null ? 400.0 : _screenWidth(Get.context!);
    final imageSize = width < 360 ? 78.0 : width < 600 ? 92.0 : 112.0;
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: SizedBox(
        width: imageSize,
        height: imageSize,
        child: imageUrl.trim().isEmpty
            ? _imageFallback()
            : Image.network(
          imageUrl,
          fit: BoxFit.contain,
          loadingBuilder: (context, child, progress) {
            if (progress == null) return child;
            return Container(
              color: lightGreen,
              alignment: Alignment.center,
              child: const SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: primaryGreen,
                ),
              ),
            );
          },
          errorBuilder: (context, error, stackTrace) {
            debugPrint('Checkout image load failed: $imageUrl | $error');
            return _imageFallback();
          },
        ),
      ),
    );
  }

  Widget _imageFallback() {
    return Container(
      color: const Color(0xFFF0F4F0),
      alignment: Alignment.center,
      child: const Icon(
        Icons.shopping_bag_outlined,
        color: primaryGreen,
        size: 36,
      ),
    );
  }

  Widget _productCard(Map<String, dynamic> product) {
    final name = (product['name'] ??
        product['product_name'] ??
        'Product')
        .toString();
    final price = _toDouble(product['price']);
    final quantity = _toInt(product['quantity']);
    final image = _productImageUrl(product);
    final mrp = _toDouble(
      product['mrp'] ?? product['original_price'] ?? product['compare_price'],
    );

    final screenWidth = Get.context == null ? 400.0 : _screenWidth(Get.context!);
    final compact = screenWidth < 380;
    final tablet = screenWidth >= 600;

    return Container(
      margin: const EdgeInsets.only(top: 12),
      padding: EdgeInsets.all(compact ? 10 : tablet ? 18 : 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFEAF0EC)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0D183B2A),
            blurRadius: 14,
            offset: Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        children: [
          _productImage(image),
          SizedBox(width: compact ? 10 : 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: compact ? 14 : tablet ? 18 : 16,
                    fontWeight: FontWeight.w800,
                    color: const Color(0xFF111827),
                  ),
                ),
                const SizedBox(height: 5),
                Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 9,
                  children: [
                    Text(
                      '₹${price.toStringAsFixed(2)}',
                      style: TextStyle(
                        fontSize: compact ? 16 : 18,
                        fontWeight: FontWeight.w900,
                        color: primaryGreen,
                      ),
                    ),
                    if (mrp > price)
                      Text(
                        '₹${mrp.toStringAsFixed(2)}',
                        style: const TextStyle(
                          color: Colors.grey,
                          decoration: TextDecoration.lineThrough,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  'Qty: $quantity',
                  style: TextStyle(
                    fontSize: compact ? 12 : 14,
                    color: const Color(0xFF58636B),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _addressCard(Map<String, dynamic> address, {bool current = false}) {
    final id = int.tryParse(address['id']?.toString() ?? '');
    final selected = id != null && selectedAddressId.value == id;
    final compact = (Get.context == null ? 400.0 : _screenWidth(Get.context!)) < 380;

    return GestureDetector(
      onTap: id == null ? null : () => selectedAddressId.value = id,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        margin: const EdgeInsets.only(top: 10),
        padding: EdgeInsets.fromLTRB(compact ? 11 : 14, compact ? 12 : 14, 8, compact ? 12 : 14),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFFEAF9ED) : Colors.white,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: selected ? primaryGreen : const Color(0xFFE6ECE8),
            width: selected ? 1.8 : 1,
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              selected ? Icons.radio_button_checked : Icons.radio_button_off,
              color: selected ? primaryGreen : Colors.grey,
              size: compact ? 22 : 25,
            ),
            SizedBox(width: compact ? 8 : 11),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 8,
                    runSpacing: 6,
                    children: [
                      Text(
                        (address['full_name'] ??
                            address['name'] ??
                            'Delivery Address')
                            .toString(),
                        style: TextStyle(
                          fontSize: compact ? 14 : 16,
                          fontWeight: FontWeight.w800,
                          color: const Color(0xFF1C3038),
                        ),
                      ),
                      if (current || addressController.isDefault(address))
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: primaryGreen,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            'CURRENT ADDRESS',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: compact ? 8 : 9,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      const Icon(Icons.phone, size: 19, color: Color(0xFF1C3038)),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          (address['phone'] ??
                              address['mobile'] ??
                              '')
                              .toString(),
                          style: TextStyle(
                            fontSize: compact ? 13 : 14,
                            color: const Color(0xFF26363D),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 9),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.home, size: 20, color: primaryGreen),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          _addressText(address),
                          style: TextStyle(
                            fontSize: compact ? 13 : 14,
                            height: 1.4,
                            color: const Color(0xFF26363D),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            IconButton(
              onPressed: () => _openAddAddress(address: address),
              icon: const Icon(
                Icons.edit,
                color: primaryGreen,
                size: 23,
              ),
              style: IconButton.styleFrom(
                backgroundColor: Colors.white,
                shape: const CircleBorder(),
                elevation: 1,
              ),
            ),
          ],
        ),
      ),
    );
  }


  Widget _paymentOption({
    required String value,
    required String title,
    required String subtitle,
    required IconData icon,
    Widget? trailing,
  }) {
    final selected = paymentMethod == value;

    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: _isSubmitting
          ? null
          : () => setState(() => paymentMethod = value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        margin: const EdgeInsets.only(top: 8),
        padding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 9,
        ),
        decoration: BoxDecoration(
          color: selected
              ? const Color(0xFFEAF9ED)
              : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: selected
                ? const Color(0xFFD6F0D9)
                : Colors.transparent,
          ),
        ),
        child: Row(
          children: [
            Icon(
              selected
                  ? Icons.radio_button_checked
                  : Icons.radio_button_off,
              color: selected ? primaryGreen : Colors.grey,
              size: 22,
            ),
            const SizedBox(width: 10),

            Icon(
              icon,
              color: selected
                  ? primaryGreen
                  : const Color(0xFF20343A),
              size: 25,
            ),
            const SizedBox(width: 12),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF172B32),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFF58636B),
                    ),
                  ),
                ],
              ),
            ),

            if (trailing != null) trailing,
          ],
        ),
      ),
    );
  }

  Widget _priceDetails(double subtotal, double delivery, double total) {
    return Container(
      margin: const EdgeInsets.only(top: 18),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: const Color(0xFFEAF0EC)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Price Details',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 16),
          _priceRow('Subtotal', '₹${subtotal.toStringAsFixed(2)}'),
          const SizedBox(height: 10),
          _priceRow(
            'Delivery Charge',
            delivery == 0 ? 'FREE' : '₹${delivery.toStringAsFixed(2)}',
            valueColor: delivery == 0 ? primaryGreen : null,
          ),
          const Divider(height: 25),
          _priceRow(
            'Order Total',
            '₹${total.toStringAsFixed(2)}',
            bold: true,
          ),
        ],
      ),
    );
  }

  Widget _priceRow(
      String label,
      String value, {
        bool bold = false,
        Color? valueColor,
      }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 15,
            fontWeight: bold ? FontWeight.w800 : FontWeight.normal,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: bold ? 18 : 15,
            fontWeight: bold ? FontWeight.w900 : FontWeight.w600,
            color: valueColor,
          ),
        ),
      ],
    );
  }

  Widget _verificationOverlay() {
    return Obx(() {
      if (!orderController.isVerifyingPayment.value) {
        return const SizedBox.shrink();
      }
      return Positioned.fill(
        child: AbsorbPointer(
          child: Container(
            color: Colors.black45,
            alignment: Alignment.center,
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 35),
              padding: const EdgeInsets.all(25),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(22),
              ),
              child: const Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    height: 42,
                    width: 42,
                    child: CircularProgressIndicator(
                      color: primaryGreen,
                      strokeWidth: 3,
                    ),
                  ),
                  SizedBox(height: 17),
                  Text(
                    'Verifying Payment...',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  SizedBox(height: 7),
                  Text(
                    'Please wait. Do not close the app.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.black54),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final products = _products;
      final addresses = addressController.addresses.toList();
      final subtotal = _subtotal;
      final delivery = _deliveryCharge(subtotal);
      final total = subtotal + delivery;
      final isLoading = addressController.isLoading.value ||
          (checkoutType == 'cart' && cartController.isLoading.value);

      if (isLoading) {
        return const Scaffold(
          backgroundColor: pageBackground,
          body: Center(
            child: CircularProgressIndicator(color: primaryGreen),
          ),
        );
      }

      final selectedAddress = addresses.firstWhereOrNull(
            (address) =>
        address['id']?.toString() == selectedAddressId.value?.toString(),
      );

      final visibleAddresses = _showAllAddresses || selectedAddress == null
          ? addresses
          : [selectedAddress];

      return Stack(
        children: [
          Scaffold(
            backgroundColor: pageBackground,
            appBar: AppBar(
              centerTitle: true,
              elevation: 0,
              backgroundColor: Colors.white,
              foregroundColor: primaryGreen,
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
                          color: Colors.black,
                          size: 18,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              title: const Text(
                'Checkout',
                style: TextStyle(
                  color: primaryGreen,
                  fontSize: 23,
                  fontWeight: FontWeight.w900,
                ),
              ),
              actions: [
                Padding(
                  padding: const EdgeInsets.only(right: 18),
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      const Icon(
                        Icons.shopping_bag_outlined,
                        color: primaryGreen,
                        size: 34,
                      ),
                      if (cartController.cartItems.isNotEmpty)
                        Positioned(
                          right: -8,
                          top: -7,
                          child: Container(
                            padding: const EdgeInsets.all(5),
                            decoration: const BoxDecoration(
                              color: primaryGreen,
                              shape: BoxShape.circle,
                            ),
                            child: Text(
                              '${cartController.cartItems.length}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),


            bottomNavigationBar: SafeArea(
              child: Container(
                padding: EdgeInsets.fromLTRB(
                  _isCompact(context) ? 10 : 16,
                  9,
                  _isCompact(context) ? 10 : 16,
                  9,
                ),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  boxShadow: [
                    BoxShadow(
                      color: Color(0x12000000),
                      blurRadius: 12,
                      offset: Offset(0, -4),
                    ),
                  ],
                ),
                child: Obx(
                      () {
                    final isLoading = _isSubmitting ||
                        orderController.isVerifyingPayment.value;

                    final isDisabled =
                        isLoading || selectedAddressId.value == null;

                    return SizedBox(
                      width: double.infinity,
                      height: _isCompact(context) ? 50 : 54,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(14),
                          gradient: isDisabled
                              ? null
                              : const LinearGradient(
                            colors: [
                              Color(0xFF21B53A),
                              Color(0xFF0B7824),
                            ],
                            begin: Alignment.centerLeft,
                            end: Alignment.centerRight,
                          ),
                          color: isDisabled
                              ? Colors.grey.shade400
                              : null,
                          boxShadow: isDisabled
                              ? []
                              : [
                            BoxShadow(
                              color: primaryGreen.withValues(alpha: 0.28),
                              blurRadius: 16,
                              offset: const Offset(0, 6),
                            ),
                          ],
                        ),
                        child: ElevatedButton(
                          onPressed: isDisabled ? null : _placeOrder,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.transparent,
                            disabledBackgroundColor: Colors.transparent,
                            shadowColor: Colors.transparent,
                            foregroundColor: Colors.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          child: isLoading
                              ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2.5,
                            ),
                          )
                              : Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.shopping_bag_outlined,
                                size: _isCompact(context) ? 20 : 23,
                                color: Colors.white,
                              ),
                              SizedBox(
                                width: _isCompact(context) ? 7 : 10,
                              ),
                              Flexible(
                                child: Text(
                                  '${paymentMethod == 'cod' ? 'Place Order' : 'Pay Now'}  •  ₹${total.toStringAsFixed(2)}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize:
                                    _isCompact(context) ? 14 : 16,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: 0.2,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              const Icon(
                                Icons.arrow_forward_rounded,
                                color: Colors.white,
                                size: 19,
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
            body: checkoutType == 'cart' && products.isEmpty
                ? const Center(child: Text('Your cart is empty'))
                : SafeArea(
              top: false,
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final compact = constraints.maxWidth < 380;
                  final tablet = constraints.maxWidth >= 600;
                  final pagePadding = compact ? 10.0 : tablet ? 28.0 : 16.0;
                  final sectionPadding = compact ? 12.0 : tablet ? 22.0 : 18.0;

                  return Center(
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        maxWidth: tablet ? 760 : double.infinity,
                      ),
                      child: ListView(
                        padding: EdgeInsets.fromLTRB(pagePadding, 14, pagePadding, 28),
                        children: [
                          Container(
                            padding: EdgeInsets.all(sectionPadding),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(25),
                              border: Border.all(color: const Color(0xFFEAF0EC)),
                              boxShadow: const [
                                BoxShadow(
                                  color: Color(0x0D183B2A),
                                  blurRadius: 14,
                                  offset: Offset(0, 5),
                                ),
                              ],
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _sectionTitle(Icons.shopping_cart, 'Order Summary'),
                                const Divider(height: 25),
                                ...products.map(_productCard),
                              ],
                            ),
                          ),
                          const SizedBox(height: 15),
                          Container(
                            padding: EdgeInsets.all(sectionPadding),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(25),
                              border: Border.all(color: const Color(0xFFEAF0EC)),
                              boxShadow: const [
                                BoxShadow(
                                  color: Color(0x0D183B2A),
                                  blurRadius: 14,
                                  offset: Offset(0, 5),
                                ),
                              ],
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _sectionTitle(
                                  Icons.location_on,
                                  'Delivery Address',
                                  trailing: OutlinedButton.icon(
                                    onPressed: () => _openAddAddress(),
                                    icon: const Icon(Icons.add, size: 20),
                                    label: const Text('Add Address'),
                                    style: OutlinedButton.styleFrom(
                                      foregroundColor: primaryGreen,
                                      side: const BorderSide(color: primaryGreen),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(14),
                                      ),
                                    ),
                                  ),
                                ),
                                if (addresses.isEmpty)
                                  const Padding(
                                    padding: EdgeInsets.only(top: 18),
                                    child: Text('Please add a delivery address.'),
                                  )
                                else ...[
                                  ...visibleAddresses.map(
                                        (address) => _addressCard(
                                      address,
                                      current: address['id']?.toString() ==
                                          selectedAddressId.value?.toString(),
                                    ),
                                  ),
                                  if (addresses.length > 1)
                                    Padding(
                                      padding: const EdgeInsets.only(top: 16),
                                      child: InkWell(
                                        borderRadius: BorderRadius.circular(18),
                                        onTap: () => setState(
                                              () => _showAllAddresses = !_showAllAddresses,
                                        ),
                                        child: Container(
                                          width: double.infinity,
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 16,
                                            vertical: 17,
                                          ),
                                          decoration: BoxDecoration(
                                            color: const Color(0xFFF0FAF1),
                                            borderRadius: BorderRadius.circular(18),
                                            border: Border.all(
                                              color: const Color(0xFFDDF2E0),
                                            ),
                                          ),
                                          child: Row(
                                            mainAxisAlignment: MainAxisAlignment.center,
                                            children: [
                                              const Icon(
                                                Icons.format_list_bulleted,
                                                color: primaryGreen,
                                              ),
                                              const SizedBox(width: 10),
                                              Text(
                                                _showAllAddresses
                                                    ? 'Show Selected Address'
                                                    : 'View All Addresses (${addresses.length})',
                                                style: const TextStyle(
                                                  color: primaryGreen,
                                                  fontSize: 16,
                                                  fontWeight: FontWeight.w800,
                                                ),
                                              ),
                                              const Spacer(),
                                              Icon(
                                                _showAllAddresses
                                                    ? Icons.keyboard_arrow_up
                                                    : Icons.keyboard_arrow_down,
                                                color: primaryGreen,
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                ],
                              ],
                            ),
                          ),
                          const SizedBox(height: 15),
                          Container(
                            padding: EdgeInsets.all(sectionPadding),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(25),
                              border: Border.all(color: const Color(0xFFEAF0EC)),
                              boxShadow: const [
                                BoxShadow(
                                  color: Color(0x0D183B2A),
                                  blurRadius: 14,
                                  offset: Offset(0, 5),
                                ),
                              ],
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _sectionTitle(Icons.credit_card, 'Payment Method'),
                                const SizedBox(height: 5),
                                _paymentOption(
                                  value: 'cod',
                                  title: 'Cash on Delivery',
                                  subtitle: 'Pay when your order arrives',
                                  icon: Icons.inventory_2_outlined,
                                ),
                                _paymentOption(
                                  value: 'razorpay',
                                  title: 'Pay Online',
                                  subtitle: 'UPI, Cards, Net Banking and more',
                                  icon: Icons.credit_card,
                                  trailing: const Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        'G Pay',
                                        style: TextStyle(
                                          fontSize: 10,
                                          fontWeight: FontWeight.w900,
                                          color: Color(0xFF4285F4),
                                        ),
                                      ),
                                      SizedBox(width: 7),
                                      Text(
                                        'PhonePe',
                                        style: TextStyle(
                                          fontSize: 10,
                                          fontWeight: FontWeight.w900,
                                          color: Color(0xFF673AB7),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          _priceDetails(subtotal, delivery, total),
                          const SizedBox(height: 20),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
          _verificationOverlay(),
        ],
      );
    });
  }
}
