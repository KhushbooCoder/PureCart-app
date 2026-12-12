import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../routes/app_routes.dart';

class OrderSuccessScreen extends StatelessWidget {
  const OrderSuccessScreen({super.key});

  static const Color primaryColor = Color(0xFF16A34A);

  @override
  Widget build(BuildContext context) {
    final args = Get.arguments is Map
        ? Map<String, dynamic>.from(Get.arguments)
        : <String, dynamic>{};

    Map<String, dynamic> data = args;

    if (args['data'] is Map) {
      data = Map<String, dynamic>.from(args['data']);
    } else if (args['order'] is Map) {
      data = Map<String, dynamic>.from(args['order']);
    }

    final orderId = data['order_id'] ??
        data['id'] ??
        args['order_id'] ??
        args['id'] ??
        '';

    final amount = data['finalAmount'] ??
        data['final_amount'] ??
        data['total_amount'] ??
        data['amount'] ??
        args['finalAmount'] ??
        args['final_amount'] ??
        '';

    final paymentStatus = data['paymentStatus'] ??
        data['payment_status'] ??
        args['paymentStatus'] ??
        args['payment_status'] ??
        'Pending';

    return Scaffold(
      backgroundColor: const Color(0xFFF7F8FA),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.check_circle,
                color: primaryColor,
                size: 90,
              ),
              const SizedBox(height: 20),
              const Text(
                'Order Placed Successfully!',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 23,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                'Thank you for your order.',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),

              if (orderId.toString().isNotEmpty)
                Text('Order ID: $orderId'),

              if (amount.toString().isNotEmpty) ...[
                const SizedBox(height: 10),
                Text('Total Amount: ₹$amount'),
              ],

              const SizedBox(height: 10),
              Text('Payment Status: $paymentStatus'),

              const SizedBox(height: 30),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: () {
                    Get.offAllNamed(AppRoutes.home);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryColor,
                    foregroundColor: Colors.white,
                  ),
                  child: const Text('Continue Shopping'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
