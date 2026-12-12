import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/order_controller.dart';
import '../utils/app_constants.dart';
import 'order_details_screen.dart';

class OrderHistoryScreen extends StatefulWidget {
  const OrderHistoryScreen({super.key});

  @override
  State<OrderHistoryScreen> createState() => _OrderHistoryScreenState();
}

class _OrderHistoryScreenState extends State<OrderHistoryScreen> {
  late final OrderController controller;
  String selectedFilter = 'All';

  static const Color primaryColor = Color(0xFF2E7D32);
  static const Color lightGreen = Color(0xFFE8F5E9);
  static const Color backgroundColor = Color(0xFFF7F8F5);
  static const Color textColor = Color(0xFF1F2937);

  @override
  void initState() {
    super.initState();

    controller = Get.isRegistered<OrderController>()
        ? Get.find<OrderController>()
        : Get.put(OrderController());

    controller.getMyOrders();
  }

  String formatDate(dynamic value) {
    if (value == null) return '';

    final date = DateTime.tryParse(value.toString())?.toLocal();
    if (date == null) return '';

    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];

    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }

  List<Map<String, dynamic>> get filteredOrders {
    final allOrders = controller.orders.toList();

    if (selectedFilter == 'Delivered') {
      return allOrders
          .where((order) =>
      (order['status'] ?? '').toString().toLowerCase() == 'delivered')
          .toList();
    }

    if (selectedFilter == 'Cancelled') {
      return allOrders
          .where((order) =>
      (order['status'] ?? '').toString().toLowerCase() == 'cancelled')
          .toList();
    }

    if (selectedFilter == 'Active') {
      return allOrders.where((order) {
        final status = (order['status'] ?? '').toString().toLowerCase();
        return status != 'delivered' && status != 'cancelled';
      }).toList();
    }

    return allOrders;
  }

  Widget filterButton(String title) {
    final isSelected = selectedFilter == title;

    return GestureDetector(
      onTap: () => setState(() => selectedFilter = title),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 11),
        decoration: BoxDecoration(
          color: isSelected ? primaryColor : Colors.white,
          borderRadius: BorderRadius.circular(30),
          border: Border.all(
            color: isSelected ? primaryColor : const Color(0xFFE5E7EB),
          ),
        ),
        child: Text(
          title,
          style: TextStyle(
            color: isSelected ? Colors.white : const Color(0xFF64748B),
            fontSize: 14,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
          ),
        ),
      ),
    );
  }

  Color statusColor(String status) {
    switch (status.toLowerCase()) {
      case 'delivered':
        return const Color(0xFF27B58A);
      case 'cancelled':
        return Colors.red;
      case 'shipped':
      case 'packed':
        return const Color(0xFF3886C8);
      case 'out_for_delivery':
        return const Color(0xFF2E7D32);
      default:
        return const Color(0xFFE9A323);
    }
  }

  Color statusBackground(String status) {
    switch (status.toLowerCase()) {
      case 'delivered':
        return const Color(0xFFE3F7F0);
      case 'cancelled':
        return const Color(0xFFFFE9E9);
      case 'shipped':
      case 'packed':
        return const Color(0xFFE8F0FF);
      case 'out_for_delivery':
        return const Color(0xFFE8F5E9);
      default:
        return const Color(0xFFFFF3DF);
    }
  }

  Widget _thumbPlaceholder({bool loading = false}) {
    return Container(
      width: 96,
      height: 96,
      decoration: BoxDecoration(
        color: lightGreen,
        borderRadius: BorderRadius.circular(17),
      ),
      alignment: Alignment.center,
      child: loading
          ? const SizedBox(
        width: 23,
        height: 23,
        child: CircularProgressIndicator(
          strokeWidth: 2,
          color: primaryColor,
        ),
      )
          : const Icon(
        Icons.shopping_bag_outlined,
        color: primaryColor,
        size: 36,
      ),
    );
  }

  Widget _thumbImage(String? url) {
    if (url == null || url.isEmpty) return _thumbPlaceholder();

    return ClipRRect(
      borderRadius: BorderRadius.circular(17),
      child: Image.network(
        url,
        width: 96,
        height: 96,
        fit: BoxFit.cover,
        // Chhoti size me decode hogi -> fast aur kam memory
        cacheWidth: 250,
        // Rebuild pe image blink / gayab nahi hogi
        gaplessPlayback: true,
        loadingBuilder: (context, child, progress) {
          if (progress == null) return child;
          return _thumbPlaceholder(loading: true);
        },
        errorBuilder: (_, __, ___) => _thumbPlaceholder(),
      ),
    );
  }

  Widget productThumbnail(int orderId, Map<String, dynamic> order) {
    // 1) API ke top-level `product_image` ko sabse pehle use karo (no extra request)
    String? inlineImage = order['product_image']?.toString();

    // 2) Na ho to items list me dekho
    if (inlineImage == null || inlineImage.trim().isEmpty) {
      final rawItems =
          order['items'] ?? order['order_items'] ?? order['products'];

      if (rawItems is List && rawItems.isNotEmpty && rawItems.first is Map) {
        final first = Map<String, dynamic>.from(rawItems.first);
        inlineImage = (first['product_image'] ??
            first['image'] ??
            first['image_url'] ??
            first['thumbnail'])
            ?.toString();
      }
    }

    if (inlineImage != null && inlineImage.trim().isNotEmpty) {
      final normalizedUrl = AppConstants.getImageUrl(inlineImage.trim());
      return _thumbImage(normalizedUrl);
    }

    // 3) Last fallback: kahin bhi image nahi mili tabhi alag API call
    if (orderId <= 0) return _thumbPlaceholder();

    return FutureBuilder<String?>(
      future: controller.getOrderFirstProductImage(orderId),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return _thumbPlaceholder(loading: true);
        }
        return _thumbImage(snapshot.data);
      },
    );
  }

  Widget orderCard(Map<String, dynamic> order) {
    final status = (order['status'] ?? 'pending').toString();
    final orderId = int.tryParse(order['id']?.toString() ?? '') ?? 0;
    final amount = order['final_amount']?.toString() ?? '0.00';
    final payment = (order['payment_method'] ?? '-').toString().toUpperCase();

    return InkWell(
      borderRadius: BorderRadius.circular(22),
      onTap: () {
        if (orderId > 0) {
          Get.to(() => OrderDetailsScreen(orderId: orderId));
        }
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(22),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Order #${order['id'] ?? '-'}',
                  style: const TextStyle(
                    color: textColor,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 13,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: statusBackground(status),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    status.replaceAll('_', ' ').capitalizeFirst ?? status,
                    style: TextStyle(
                      color: statusColor(status),
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                productThumbnail(orderId, order),
                const SizedBox(width: 15),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Your Order',
                        style: TextStyle(
                          color: textColor,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 5),
                      const Text(
                        'Order details and items',
                        style: TextStyle(
                          color: Color(0xFF718096),
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        '₹$amount',
                        style: const TextStyle(
                          color: primaryColor,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 17),
            const Divider(color: Color(0xFFF0F0F0)),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  formatDate(order['created_at']),
                  style: const TextStyle(
                    color: Color(0xFF718096),
                    fontSize: 13,
                  ),
                ),
                Flexible(
                  child: Text(
                    payment,
                    textAlign: TextAlign.end,
                    style: const TextStyle(
                      color: Color(0xFF718096),
                      fontSize: 13,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 0,
        automaticallyImplyLeading: false,
        leadingWidth: 60,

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
                    color: textColor,
                    size: 18,
                  ),
                ),
              ),
            ),
          ),
        ),
        title: const Text(
          'My Orders',
          style: TextStyle(
            color: textColor,
            fontSize: 23,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: Obx(() {
        if (controller.isOrdersLoading.value && controller.orders.isEmpty) {
          return const Center(
            child: CircularProgressIndicator(color: primaryColor),
          );
        }

        final orders = filteredOrders;

        return Column(
          children: [
            Container(
              width: double.infinity,
              color: backgroundColor,
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    filterButton('All'),
                    const SizedBox(width: 8),
                    filterButton('Active'),
                    const SizedBox(width: 8),
                    filterButton('Delivered'),
                    const SizedBox(width: 8),
                    filterButton('Cancelled'),
                  ],
                ),
              ),
            ),
            Expanded(
              child: orders.isEmpty
                  ? RefreshIndicator(
                color: primaryColor,
                onRefresh: controller.getMyOrders,
                child: ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  children: const [
                    SizedBox(height: 150),
                    Icon(
                      Icons.shopping_bag_outlined,
                      size: 65,
                      color: Color(0xFFB0B5C3),
                    ),
                    SizedBox(height: 12),
                    Center(
                      child: Text(
                        'No orders found',
                        style: TextStyle(
                          color: textColor,
                          fontSize: 17,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    SizedBox(height: 6),
                    Center(
                      child: Text(
                        'Your orders will appear here.',
                        style: TextStyle(color: Colors.grey),
                      ),
                    ),
                  ],
                ),
              )
                  : RefreshIndicator(
                color: primaryColor,
                onRefresh: controller.getMyOrders,
                child: ListView.builder(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 25),
                  itemCount: orders.length,
                  itemBuilder: (context, index) => orderCard(orders[index]),
                ),
              ),
            ),
          ],
        );
      }),
    );
  }
}
