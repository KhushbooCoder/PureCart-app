import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/order_controller.dart';
import '../utils/app_constants.dart';

class OrderTrackingScreen extends StatefulWidget {
  final int orderId;

  const OrderTrackingScreen({
    super.key,
    required this.orderId,
  });

  @override
  State<OrderTrackingScreen> createState() =>
      _OrderTrackingScreenState();
}

class _OrderTrackingScreenState extends State<OrderTrackingScreen> {
  late final OrderController controller;
  Timer? _refreshTimer;

  static const Color primaryColor = Color(0xFF2E7D32);
  static const Color textColor = Color(0xFF202B3D);
  static const Color backgroundColor = Color(0xFFF7F8F5);

  static const List<Map<String, dynamic>> deliveryStages = [
    {
      'status': 'packed',
      'title': 'Packed',
      'subtitle': 'Your order has been packed',
      'icon': Icons.inventory_2_outlined,
    },
    {
      'status': 'shipped',
      'title': 'Shipped',
      'subtitle': 'Your order is on its way',
      'icon': Icons.local_shipping_outlined,
    },
    {
      'status': 'out_for_delivery',
      'title': 'Out for Delivery',
      'subtitle': 'Your order is out for delivery',
      'icon': Icons.delivery_dining,
    },
    {
      'status': 'delivered',
      'title': 'Delivered',
      'subtitle': 'Your order has been delivered',
      'icon': Icons.check_circle_outline,
    },
  ];

  @override
  void initState() {
    super.initState();

    controller = Get.isRegistered<OrderController>()
        ? Get.find<OrderController>()
        : Get.put(OrderController());

    controller.getOrderTracking(widget.orderId);

    _refreshTimer = Timer.periodic(
      const Duration(seconds: 20),
          (_) {
        if (mounted) {
          controller.getOrderTracking(
            widget.orderId,
            showLoader: false,
          );
        }
      },
    );
  }

  @override
  void dispose() {
    _refreshTimer?.cancel();
    super.dispose();
  }

  String normalizeStatus(dynamic status) {
    return (status ?? '')
        .toString()
        .trim()
        .toLowerCase()
        .replaceAll(' ', '_');
  }

  String formatStatus(String status) {
    switch (normalizeStatus(status)) {
      case 'out_for_delivery':
        return 'Out for Delivery';
      case 'pending':
        return 'Order Placed';
      case 'confirmed':
        return 'Order Confirmed';
      case 'packed':
        return 'Packed';
      case 'shipped':
        return 'Shipped';
      case 'delivered':
        return 'Delivered';
      case 'cancelled':
        return 'Cancelled';
      case 'refunded':
        return 'Refunded';
      default:
        return status.replaceAll('_', ' ');
    }
  }

  String formatDate(dynamic value) {
    final date = DateTime.tryParse(
      value?.toString() ?? '',
    )?.toLocal();

    if (date == null) return '';

    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];

    final day = date.day.toString().padLeft(2, '0');
    final month = months[date.month - 1];
    final year = date.year;

    final hour = date.hour % 12 == 0 ? 12 : date.hour % 12;
    final minute = date.minute.toString().padLeft(2, '0');
    final period = date.hour >= 12 ? 'PM' : 'AM';

    return '$day $month $year • $hour:$minute $period';
  }

  List<Map<String, dynamic>> getValidHistory(dynamic rawHistory) {
    if (rawHistory is! List) return [];

    return rawHistory
        .where((item) => item is Map)
        .map((item) => Map<String, dynamic>.from(item))
        .where((item) {
      return normalizeStatus(item['status']).isNotEmpty;
    })
        .toList();
  }

  int getCurrentStageIndex(String status) {
    switch (normalizeStatus(status)) {
      case 'packed':
        return 0;
      case 'shipped':
        return 1;
      case 'out_for_delivery':
        return 2;
      case 'delivered':
        return 3;
      default:
        return -1;
    }
  }

  Map<String, dynamic>? getStageHistory(
      List<Map<String, dynamic>> history,
      String stageStatus,
      ) {
    for (final item in history.reversed) {
      if (normalizeStatus(item['status']) == stageStatus) {
        return item;
      }
    }

    return null;
  }

  Color getStatusColor(String status) {
    switch (normalizeStatus(status)) {
      case 'delivered':
        return Colors.green;
      case 'cancelled':
      case 'refunded':
        return Colors.red;
      case 'shipped':
      case 'out_for_delivery':
        return Colors.orange;
      case 'packed':
        return primaryColor;
      default:
        return Colors.blueGrey;
    }
  }

  Widget buildImagePlaceholder() {
    return Container(
      width: 90,
      height: 90,
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(12),
      ),
      child: const Icon(
        Icons.shopping_bag_outlined,
        color: Colors.grey,
        size: 35,
      ),
    );
  }

  Widget buildProductImage(String imagePath) {
    if (imagePath.trim().isEmpty) {
      return buildImagePlaceholder();
    }

    final imageUrl = AppConstants.getImageUrl(imagePath);

    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: Container(
        width: 90,
        height: 90,
        color: Colors.grey.shade100,
        child: Image.network(
          imageUrl,
          width: 90,
          height: 90,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) {
            return buildImagePlaceholder();
          },
        ),
      ),
    );
  }

  Widget buildProductCard(
      String imagePath,
      String status,
      ) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          buildProductImage(imagePath),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Order #${widget.orderId}',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: textColor,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  formatStatus(status),
                  style: TextStyle(
                    color: getStatusColor(status),
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  'Track your product delivery',
                  style: TextStyle(
                    color: Colors.grey.shade500,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }


  Widget buildDeliveryTimeline(
      String currentStatus,
      List<Map<String, dynamic>> history,
      ) {
    final currentIndex = getCurrentStageIndex(currentStatus);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        children: List.generate(deliveryStages.length, (index) {
          final stage = deliveryStages[index];
          final stageStatus = stage['status'] as String;
          final isCompleted = currentIndex >= index;
          final isCurrent = currentIndex == index;
          final isLast = index == deliveryStages.length - 1;

          final stageHistory = getStageHistory(
            history,
            stageStatus,
          );

          final stageDate = stageHistory?['created_at'];
          final stageNote = stageHistory?['note']?.toString();

          final stageColor = isCompleted
              ? primaryColor
              : Colors.grey.shade300;

          return IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: 34,
                  child: Column(
                    children: [
                      Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          color: isCompleted
                              ? primaryColor
                              : Colors.grey.shade100,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: stageColor,
                            width: 1.5,
                          ),
                        ),
                        child: Icon(
                          isCompleted
                              ? Icons.check
                              : stage['icon'] as IconData,
                          size: 17,
                          color: isCompleted
                              ? Colors.white
                              : Colors.grey,
                        ),
                      ),
                      if (!isLast)
                        Expanded(
                          child: Container(
                            width: 2,
                            margin: const EdgeInsets.symmetric(
                              vertical: 5,
                            ),
                            color: isCompleted && currentIndex > index
                                ? primaryColor
                                : Colors.grey.shade300,
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(
                      bottom: isLast ? 0 : 28,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                stage['title'] as String,
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: isCompleted
                                      ? FontWeight.bold
                                      : FontWeight.w500,
                                  color: isCompleted
                                      ? textColor
                                      : Colors.grey,
                                ),
                              ),
                            ),
                            if (isCurrent)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 9,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: primaryColor.withOpacity(0.10),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: const Text(
                                  'CURRENT',
                                  style: TextStyle(
                                    color: primaryColor,
                                    fontSize: 9,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 5),
                        Text(
                          stage['subtitle'] as String,
                          style: TextStyle(
                            fontSize: 12,
                            color: isCompleted
                                ? Colors.grey.shade600
                                : Colors.grey.shade400,
                          ),
                        ),
                        if (stageDate != null) ...[
                          const SizedBox(height: 6),
                          Text(
                            formatDate(stageDate),
                            style: const TextStyle(
                              fontSize: 12,
                              color: primaryColor,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                        if (stageNote != null &&
                            stageNote.trim().isNotEmpty) ...[
                          const SizedBox(height: 5),
                          Text(
                            stageNote,
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey.shade600,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        }),
      ),
    );
  }

  Widget buildOrderHistory(
      List<Map<String, dynamic>> history,
      ) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        children: history.reversed.map((item) {
          final status = normalizeStatus(item['status']);
          final note = item['note']?.toString() ?? '';
          final date = formatDate(item['created_at']);

          return Padding(
            padding: const EdgeInsets.only(bottom: 18),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.check_circle,
                  color: getStatusColor(status),
                  size: 21,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        formatStatus(status),
                        style: const TextStyle(
                          color: textColor,
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                      if (note.trim().isNotEmpty) ...[
                        const SizedBox(height: 5),
                        Text(
                          note,
                          style: TextStyle(
                            color: Colors.grey.shade600,
                            fontSize: 12,
                          ),
                        ),
                      ],
                      if (date.isNotEmpty) ...[
                        const SizedBox(height: 5),
                        Text(
                          date,
                          style: const TextStyle(
                            color: Colors.grey,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          );
        }).toList(),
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
          'Track Order',
          style: TextStyle(
            color: textColor,
            fontSize: 23,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: Obx(() {
        if (controller.isTrackingLoading.value &&
            controller.orderTracking.value == null) {
          return const Center(
            child: CircularProgressIndicator(
              color: primaryColor,
            ),
          );
        }

        final tracking = controller.orderTracking.value;

        if (tracking == null) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.location_searching,
                  size: 48,
                  color: Colors.grey,
                ),
                const SizedBox(height: 12),
                const Text(
                  'Tracking information not available',
                  style: TextStyle(color: Colors.grey),
                ),
                const SizedBox(height: 14),
                ElevatedButton(
                  onPressed: () {
                    controller.getOrderTracking(widget.orderId);
                  },
                  child: const Text('Try Again'),
                ),
              ],
            ),
          );
        }

        final currentStatus = normalizeStatus(
          tracking['current_status'] ?? 'pending',
        );

        final productImage =
            tracking['product_image']?.toString() ?? '';

        final history = getValidHistory(tracking['history']);

        final isCancelled = currentStatus == 'cancelled' ||
            currentStatus == 'refunded';

        return RefreshIndicator(
          color: primaryColor,
          onRefresh: () => controller.getOrderTracking(
            widget.orderId,
            showLoader: false,
          ),
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(18),
            children: [
              buildProductCard(
                productImage,
                currentStatus,
              ),

              const SizedBox(height: 10),

              //  buildCurrentStatusCard(currentStatus),

              //const SizedBox(height: 10),

              const Text(
                'Delivery Progress',
                style: TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.bold,
                  color: textColor,
                ),
              ),

              const SizedBox(height: 14),

              if (isCancelled)
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: Colors.red.withOpacity(0.06),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(
                    currentStatus == 'cancelled'
                        ? 'This order has been cancelled.'
                        : 'This order has been refunded.',
                    style: const TextStyle(
                      color: Colors.red,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                )
              else
                buildDeliveryTimeline(
                  currentStatus,
                  history,
                ),

              const SizedBox(height: 26),

              const Text(
                'Tracking History',
                style: TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.bold,
                  color: textColor,
                ),
              ),

              const SizedBox(height: 14),

              if (history.isEmpty)
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Text(
                    'No tracking history available yet.',
                    style: TextStyle(color: Colors.grey),
                  ),
                )
              else
                buildOrderHistory(history),

              const SizedBox(height: 20),

              Center(
                child: Text(
                  'Pull down to refresh tracking',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey.shade500,
                  ),
                ),
              ),
            ],
          ),
        );
      }),
    );
  }
}

