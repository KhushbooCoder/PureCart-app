

import 'api_service.dart';

class OrderService {
  final ApiService _apiService = ApiService();

  // BUY NOW - COD
  Future<Map<String, dynamic>> placeBuyNowCod({
    required int addressId,
    required int productId,
    required int quantity,
  }) {
    return _apiService.post(
      '/api/order/place-cod',
      body: {
        'address_id': addressId,
        'product_id': productId,
        'quantity': quantity,
      },
    );
  }



  Future<Map<String, dynamic>> placeCartCod({
    required int addressId,
  }) async {
    return await _apiService.post(
      '/api/order/place-cod',
      body: {
        'address_id': addressId,
      },
    );
  }


  // CREATE RAZORPAY PAYMENT
  Future<Map<String, dynamic>> createPayment({
    required int addressId,
    int? productId,
    int? quantity,
  }) {
    return _apiService.post(
      '/api/order/create-payment',
      body: {
        'address_id': addressId,
        if (productId != null) 'product_id': productId,
        if (quantity != null) 'quantity': quantity,
      },
    );
  }

// VERIFY RAZORPAY PAYMENT
  Future<Map<String, dynamic>> verifyPayment({
    required int addressId,
    required String razorpayOrderId,
    required String razorpayPaymentId,
    required String razorpaySignature,
    int? productId,
    int? quantity,
  }) {
    return _apiService.post(
      '/api/order/verify-payment',
      body: {
        'address_id': addressId,
        'razorpay_order_id': razorpayOrderId,
        'razorpay_payment_id': razorpayPaymentId,
        'razorpay_signature': razorpaySignature,
        if (productId != null) 'product_id': productId,
        if (quantity != null) 'quantity': quantity,
      },
    );
  }

  // GET MY ORDERS
  Future<Map<String, dynamic>> getMyOrders() {
    return _apiService.get('/api/order/my-orders');
  }

  // GET ORDER DETAILS
  Future<Map<String, dynamic>> getOrderDetails(int orderId) {
    return _apiService.get('/api/order/$orderId');
  }

  // GET ORDER TRACKING
  Future<Map<String, dynamic>> getOrderTracking(int orderId) {
    return _apiService.get('/api/order/track/$orderId');
  }

  // CANCEL ORDER
  Future<Map<String, dynamic>> cancelOrder({
    required int orderId,
    required String reason,
  }) {
    return _apiService.put(
      '/api/order/cancel/$orderId',
      body: {
        'cancellation_reason': reason,
      },
    );
  }
}