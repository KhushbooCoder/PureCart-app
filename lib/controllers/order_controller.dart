

import 'package:get/get.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';
import '../services/order_service.dart';
import '../utils/app_constants.dart';

class OrderController extends GetxController {
  final isVerifyingPayment = false.obs;
  final OrderService _orderService = OrderService();
  late Razorpay _razorpay;
  int? _paymentAddressId;
  int? _paymentProductId;
  int? _paymentQuantity;

  @override
  void onInit() {
    super.onInit();

    _razorpay = Razorpay();

    _razorpay.on(
      Razorpay.EVENT_PAYMENT_SUCCESS,
      _handlePaymentSuccess,
    );

    _razorpay.on(
      Razorpay.EVENT_PAYMENT_ERROR,
      _handlePaymentError,
    );

    _razorpay.on(
      Razorpay.EVENT_EXTERNAL_WALLET,
      _handleExternalWallet,
    );
  }

  Future<void> startRazorpayPayment({
    required int addressId,
    int? productId,
    int? quantity,
  }) async {
    try {
      isLoading.value = true;

      _paymentAddressId = addressId;
      _paymentProductId = productId;
      _paymentQuantity = quantity;

      final response = await _orderService.createPayment(
        addressId: addressId,
        productId: productId,
        quantity: quantity,
      );


      if (response['success'] == true) {
        final data = response['data'];



        final keyId = data['keyId']?.toString();

        if (keyId == null || keyId.isEmpty) {
          Get.snackbar(
            'Payment Error',
            'Razorpay Key ID not received from server',
          );
          return;
        }

        final options = {
          'key': keyId,
          'amount': data['amount'],
          'currency': data['currency'],
          'order_id': data['razorpayOrderId'],
          'name': 'PureCart',
          'description': 'Order Payment',
        };

        //_razorpay.open(options);

        _razorpay.open(options);
      } else {
        Get.snackbar(
          'Error',
          response['message'] ?? 'Payment order creation failed',
        );
      }
    } catch (e) {
      Get.snackbar('Error', e.toString());
    } finally {
      isLoading.value = false;
    }
  }



  Future<void> _handlePaymentSuccess(
      PaymentSuccessResponse response,
      ) async {
    print('========== PAYMENT SUCCESS ==========');

    if (response.paymentId == null ||
        response.orderId == null ||
        response.signature == null ||
        _paymentAddressId == null) {
      Get.snackbar(
        'Payment Error',
        'Payment verification details are missing',
      );
      return;
    }

    isVerifyingPayment.value = true;

    try {
      final result = await _orderService.verifyPayment(
        addressId: _paymentAddressId!,
        razorpayOrderId: response.orderId!,
        razorpayPaymentId: response.paymentId!,
        razorpaySignature: response.signature!,
      );

      print('VERIFY PAYMENT RESPONSE: $result');

      if (result['success'] == true) {
        isVerifyingPayment.value = false;

        Get.offAllNamed(
          '/order-success',
          arguments: result,
        );
      } else {
        Get.snackbar(
          'Payment Verification Failed',
          result['message'] ?? 'Please contact support',
        );
      }
    } catch (e) {
      Get.snackbar(
        'Verification Error',
        e.toString(),
      );
    } finally {
      isVerifyingPayment.value = false;
    }
  }


  void _handlePaymentError(PaymentFailureResponse response) {
    print('========== RAZORPAY ERROR ==========');
    print('Error Code: ${response.code}');
    print('Error Message: ${response.message}');
    print('Error Details: ${response.error}');

    Get.snackbar(
      'Payment Failed',
      response.message ?? 'Payment failed',
    );
  }

  void _handleExternalWallet(ExternalWalletResponse response) {
    Get.snackbar(
      'External Wallet',
      response.walletName ?? 'Wallet selected',
    );
  }

  @override
  void onClose() {
    _razorpay.clear();
    super.onClose();
  }
  final isLoading = false.obs;
  final isOrdersLoading = false.obs;

  final orders = <Map<String, dynamic>>[].obs;

  // BUY NOW - COD
  Future<Map<String, dynamic>?> placeBuyNowCod({
    required int addressId,
    required int productId,
    required int quantity,
  }) async {
    try {
      isLoading.value = true;

      final response = await _orderService.placeBuyNowCod(
        addressId: addressId,
        productId: productId,
        quantity: quantity,
      );

      if (response['success'] == true) {
        return response;
      }

      Get.snackbar(
        'Error',
        response['message'] ?? 'Order failed',
      );
      return null;
    } catch (e) {
      Get.snackbar('Error', e.toString());
      return null;
    } finally {
      isLoading.value = false;
    }
  }


  Future<Map<String, dynamic>?> placeCartCod({
    required int addressId,
  }) async {
    try {
      isLoading.value = true;

      final response = await _orderService.placeCartCod(
        addressId: addressId,
      );

      return response;
    } catch (e) {
      Get.snackbar('Error', e.toString());
      return null;
    } finally {
      isLoading.value = false;
    }
  }



  final Map<int, Future<String?>> _orderImageRequests = {};

  Future<String?> getOrderFirstProductImage(int orderId) {
    return _orderImageRequests.putIfAbsent(orderId, () async {
      try {
        final response = await _orderService.getOrderDetails(orderId);

        if (response['success'] != true || response['data'] is! Map) {
          print('ORDER IMAGE: Invalid order details response for #$orderId');
          return null;
        }

        final data = Map<String, dynamic>.from(response['data']);
        final items = data['items'];

        if (items is! List || items.isEmpty || items.first is! Map) {
          print('ORDER IMAGE: No items found for order #$orderId');
          return null;
        }

        final firstItem = Map<String, dynamic>.from(items.first);
        final imagePath = firstItem['product_image'] ??
            firstItem['image'] ??
            firstItem['image_url'] ??
            firstItem['thumbnail'];

        final imageUrl = AppConstants.getImageUrl(imagePath?.toString());

        print('ORDER IMAGE URL (#$orderId): $imageUrl');

        return imageUrl.isEmpty ? null : imageUrl;
      } catch (e) {
        print('ORDER IMAGE ERROR (#$orderId): $e');
        return null;
      }
    });
  }

  // GET MY ORDERS
  Future<void> getMyOrders() async {
    try {
      isOrdersLoading.value = true;

      final response = await _orderService.getMyOrders();

      if (response['success'] == true) {
        orders.assignAll(
          List<Map<String, dynamic>>.from(response['data'] ?? []),
        );
      } else {
        Get.snackbar(
          'Error',
          response['message'] ?? 'Failed to fetch orders',
        );
      }
    } catch (e) {
      Get.snackbar('Error', e.toString());
    } finally {
      isOrdersLoading.value = false;
    }
  }

  final selectedOrder = Rxn<Map<String, dynamic>>();
  final isDetailsLoading = false.obs;

// GET ORDER DETAILS
  Future<void> getOrderDetails(int orderId) async {
    try {
      isDetailsLoading.value = true;
      selectedOrder.value = null;

      final response = await _orderService.getOrderDetails(orderId);

      if (response['success'] == true) {
        selectedOrder.value =
        Map<String, dynamic>.from(response['data']);
      } else {
        Get.snackbar(
          'Error',
          response['message'] ?? 'Failed to fetch order details',
        );
      }
    } catch (e) {
      Get.snackbar('Error', e.toString());
    } finally {
      isDetailsLoading.value = false;
    }
  }


  final orderTracking = Rxn<Map<String, dynamic>>();
  final isTrackingLoading = false.obs;

  Future<void> getOrderTracking(
      int orderId, {
        bool showLoader = true,
      }) async {
    try {
      if (showLoader) {
        isTrackingLoading.value = true;
      }

      final response = await _orderService.getOrderTracking(orderId);

      if (response['success'] == true && response['data'] is Map) {
        orderTracking.value = Map<String, dynamic>.from(
          response['data'],
        );
      } else {
        if (orderTracking.value == null) {
          Get.snackbar(
            'Error',
            response['message'] ?? 'Failed to fetch order tracking',
          );
        }
      }
    } catch (e) {
      if (orderTracking.value == null) {
        Get.snackbar('Error', e.toString());
      }
    } finally {
      if (showLoader) {
        isTrackingLoading.value = false;
      }
    }
  }

  Future<void> cancelOrder({
    required int orderId,
    required String reason,
  }) async {
    try {
      isLoading.value = true;

      final response = await _orderService.cancelOrder(
        orderId: orderId,
        reason: reason,
      );

      if (response['success'] == true) {
        Get.back();

        await getOrderDetails(orderId);
        await getMyOrders();

        Get.snackbar(
          'Success',
          response['message'] ?? 'Order cancelled successfully',
        );
      } else {
        Get.snackbar(
          'Error',
          response['message'] ?? 'Failed to cancel order',
        );
      }
    } catch (e) {
      Get.snackbar('Error', e.toString());
    } finally {
      isLoading.value = false;
    }
  }
}

