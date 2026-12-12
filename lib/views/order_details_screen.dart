import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/order_controller.dart';
import '../utils/app_constants.dart';
import 'order_tracking_screen.dart';

class OrderDetailsScreen extends StatefulWidget {
  final int orderId;

  const OrderDetailsScreen({
    super.key,
    required this.orderId,
  });

  @override
  State<OrderDetailsScreen> createState() =>
      _OrderDetailsScreenState();
}

class _OrderDetailsScreenState extends State<OrderDetailsScreen> {
  late final OrderController controller;

  static const Color primaryColor = Color(0xFF13834D);
  static const Color darkGreen = Color(0xFF086B3A);
  static const Color lightGreen = Color(0xFFE8F6ED);
  static const Color textColor = Color(0xFF172033);
  static const Color secondaryText = Color(0xFF647084);
  static const Color backgroundColor = Color(0xFFF7F9FC);

  @override
  void initState() {
    super.initState();

    controller = Get.isRegistered<OrderController>()
        ? Get.find<OrderController>()
        : Get.put(OrderController());

    controller.getOrderDetails(widget.orderId);
  }

  String formatDate(dynamic value) {
    final date = DateTime.tryParse(
      value?.toString() ?? '',
    )?.toLocal();

    if (date == null) return '-';

    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');

    return '$day/$month/${date.year}';
  }

  String formatAmount(dynamic value) {
    final amount = double.tryParse(value?.toString() ?? '') ?? 0;
    return amount.toStringAsFixed(2);
  }

  String formatStatus(String status) {
    switch (status.toLowerCase().trim()) {
      case 'pending':
        return 'PENDING';
      case 'confirmed':
        return 'CONFIRMED';
      case 'packed':
        return 'PACKED';
      case 'shipped':
        return 'SHIPPED';
      case 'out_for_delivery':
        return 'OUT FOR DELIVERY';
      case 'delivered':
        return 'DELIVERED';
      case 'cancelled':
        return 'CANCELLED';
      case 'refunded':
        return 'REFUNDED';
      default:
        return status.replaceAll('_', ' ').toUpperCase();
    }
  }

  Color getStatusColor(String status) {
    switch (status.toLowerCase().trim()) {
      case 'delivered':
        return primaryColor;
      case 'cancelled':
      case 'refunded':
        return Colors.red;
      case 'pending':
        return Colors.orange;
      default:
        return darkGreen;
    }
  }

  IconData getStatusIcon(String status) {
    switch (status.toLowerCase().trim()) {
      case 'cancelled':
        return Icons.cancel_outlined;
      case 'refunded':
        return Icons.currency_rupee;
      case 'pending':
        return Icons.schedule;
      default:
        return Icons.check;
    }
  }

  Widget sectionCard({
    required Widget child,
    EdgeInsets padding = const EdgeInsets.all(19),
  }) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 16),
      padding: padding,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(25),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF1A2B45).withOpacity(0.045),
            blurRadius: 18,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: child,
    );
  }

  Widget sectionHeading({
    required IconData icon,
    required String title,
    Widget? trailing,
  }) {
    return Row(
      children: [
        Icon(
          icon,
          color: primaryColor,
          size: 27,
        ),
        const SizedBox(width: 13),
        Expanded(
          child: Text(
            title,
            style: const TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.bold,
              color: textColor,
            ),
          ),
        ),
        if (trailing != null) trailing,
      ],
    );
  }

  Widget detailRow(
      String title,
      String value, {
        bool bold = false,
        Color? valueColor,
        double fontSize = 15,
      }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Text(
              title,
              style: TextStyle(
                color: bold ? textColor : secondaryText,
                fontSize: fontSize,
                fontWeight: bold ? FontWeight.bold : FontWeight.w400,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: TextStyle(
                color: valueColor ?? textColor,
                fontSize: fontSize,
                fontWeight: bold ? FontWeight.bold : FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget statusBadge(String status) {
    final color = getStatusColor(status);

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 15,
        vertical: 9,
      ),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(30),
      ),
      child: Text(
        formatStatus(status),
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget orderInformationCard(
      Map<String, dynamic> order,
      String status,
      ) {
    final statusColor = getStatusColor(status);
    final isCancelled =
        status.toLowerCase() == 'cancelled' ||
            status.toLowerCase() == 'refunded';

    return sectionCard(
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  color: isCancelled
                      ? Colors.red.withOpacity(0.10)
                      : const Color(0xFFDDF4E5),
                  shape: BoxShape.circle,
                ),
                padding: const EdgeInsets.all(10),
                child: Container(
                  decoration: BoxDecoration(
                    color: statusColor,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    getStatusIcon(status),
                    color: Colors.white,
                    size: 20,
                  ),
                ),
              ),
              const SizedBox(width: 15),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isCancelled
                          ? formatStatus(status)
                          : status.toLowerCase() == 'pending'
                          ? 'Order Pending'
                          : status.toLowerCase() == 'confirmed'
                          ? 'Order Confirmed'
                          : 'Order ${formatStatus(status).toLowerCase().split(' ').map((e) => e.isEmpty ? e : e[0].toUpperCase() + e.substring(1)).join(' ')}',
                      style: const TextStyle(
                        color: textColor,
                        fontSize: 19,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 7),
                    Text(
                      isCancelled
                          ? 'Your order is no longer active'
                          : status.toLowerCase() == 'delivered'
                          ? 'Your order has been delivered'
                          : status.toLowerCase() == 'confirmed'
                          ? 'Your order has been confirmed'
                          : 'Your order is being processed',
                      style: const TextStyle(
                        color: secondaryText,
                        fontSize: 13,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 5),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: lightGreen,
                  borderRadius: BorderRadius.circular(30),
                ),
                child: Column(
                  children: [
                    const Icon(
                      Icons.calendar_month,
                      color: darkGreen,
                      size: 21,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      formatDate(order['created_at']),
                      style: const TextStyle(
                        color: darkGreen,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 15),
            child: Divider(height: 1, color: Color(0xFFE9EDF2)),
          ),
          detailRow(
            'Order ID',
            '#${order['id'] ?? widget.orderId}',
            bold: true,
            fontSize: 16,
          ),
          detailRow(
            'Order Status',
            formatStatus(status),
            valueColor: statusColor,
            bold: true,
            fontSize: 15,
          ),
        ],
      ),
    );
  }

  Widget productCard(Map<String, dynamic> item, {bool isLast = false}) {
    final imagePath = item['product_image']?.toString() ?? '';
    final imageUrl = AppConstants.getImageUrl(imagePath);

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 2),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(13),
                child: Container(
                  width: 78,
                  height: 78,
                  color: const Color(0xFFF4F6F8),
                  child: imageUrl.isEmpty
                      ? const Icon(
                    Icons.shopping_bag_outlined,
                    color: primaryColor,
                    size: 30,
                  )
                      : CachedNetworkImage(
                    imageUrl: imageUrl,
                    fit: BoxFit.cover,
                    placeholder: (context, url) => const Center(
                      child: SizedBox(
                        width: 10,
                        height: 10,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: primaryColor,
                        ),
                      ),
                    ),
                    errorWidget: (context, url, error) =>
                    const Icon(
                      Icons.shopping_bag_outlined,
                      color: primaryColor,
                      size: 30,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item['product_name']?.toString() ?? 'Product',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: textColor,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 7),
                    Text(
                      'Qty: ${item['quantity'] ?? 1}',
                      style: const TextStyle(
                        color: secondaryText,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Text(
                '₹${formatAmount(item['total_price'] ?? item['price'])}',
                style: const TextStyle(
                  color: darkGreen,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
        if (!isLast)
          const Divider(
            height: 1,
            color: Color(0xFFE9EDF2),
          ),
      ],
    );
  }

  Widget addressInfo({
    required IconData icon,
    required String value,
  }) {
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            icon,
            color: textColor,
            size: 21,
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                color: textColor,
                fontSize: 15,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget deliveryAddressCard(Map<String, dynamic> order) {
    final address = [
      order['shipping_address'],
      order['shipping_city'],
      order['shipping_state'],
    ]
        .where((value) =>
    value != null && value.toString().trim().isNotEmpty)
        .join(', ');

    final pincode = order['shipping_pincode']?.toString() ?? '';

    final fullAddress = [
      address,
      pincode.isNotEmpty ? '- $pincode' : '',
    ].where((value) => value.isNotEmpty).join(' ');

    return sectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          sectionHeading(
            icon: Icons.location_on,
            title: 'Delivery Address',
          ),
          const SizedBox(height: 10),
          addressInfo(
            icon: Icons.person_outline,
            value: order['shipping_name']?.toString() ?? '-',
          ),
          addressInfo(
            icon: Icons.call_outlined,
            value: order['shipping_phone']?.toString() ?? '-',
          ),
          addressInfo(
            icon: Icons.home_outlined,
            value: fullAddress.isEmpty ? '-' : fullAddress,
          ),
        ],
      ),
    );
  }

  Widget orderSummaryCard(Map<String, dynamic> order) {
    return sectionCard(
      padding: const EdgeInsets.all(19),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          sectionHeading(
            icon: Icons.receipt_long,
            title: 'Order Summary',
          ),
          const SizedBox(height: 14),
          detailRow(
            'Subtotal',
            '₹${formatAmount(order['subtotal'])}',
          ),
          detailRow(
            'Discount',
            '-₹${formatAmount(order['discount_amount'])}',
          ),
          detailRow(
            'Delivery Charge',
            '₹${formatAmount(order['delivery_charge'])}',
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 15,
              vertical: 13,
            ),
            decoration: BoxDecoration(
              color: lightGreen,
              borderRadius: BorderRadius.circular(15),
            ),
            child: detailRow(
              'Total Amount',
              '₹${formatAmount(order['final_amount'])}',
              bold: true,
              valueColor: darkGreen,
              fontSize: 19,
            ),
          ),
        ],
      ),
    );
  }

  Widget paymentDetailsCard(Map<String, dynamic> order) {
    final paymentStatus =
    (order['payment_status'] ?? '-').toString();

    final isPaid = paymentStatus.toLowerCase() == 'paid' ||
        paymentStatus.toLowerCase() == 'completed' ||
        paymentStatus.toLowerCase() == 'success';

    return sectionCard(
      child: Column(
        children: [
          sectionHeading(
            icon: Icons.payment,
            title: 'Payment Details',
          ),
          const SizedBox(height: 13),
          detailRow(
            'Payment Method',
            (order['payment_method'] ?? '-')
                .toString()
                .toUpperCase(),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 5),
            child: Row(
              children: [
                const Expanded(
                  child: Text(
                    'Payment Status',
                    style: TextStyle(
                      color: secondaryText,
                      fontSize: 15,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 17,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: isPaid
                        ? lightGreen
                        : Colors.orange.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(25),
                  ),
                  child: Text(
                    paymentStatus.toUpperCase(),
                    style: TextStyle(
                      color: isPaid ? darkGreen : Colors.orange.shade800,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void showCancelOrderDialog() {
    String selectedReason = 'Order taking too long';

    final reasons = [
      'Order taking too long',
      'Ordered by mistake',
      'Found a better price',
      'Want to change address',
      'Other',
    ];

    Get.dialog(
      StatefulBuilder(
        builder: (context, setDialogState) {
          return AlertDialog(
            backgroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            title: const Text(
              'Cancel Order',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: textColor,
              ),
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Please select a cancellation reason.',
                ),
                const SizedBox(height: 12),
                ...reasons.map((reason) {
                  return RadioListTile<String>(
                    contentPadding: EdgeInsets.zero,
                    activeColor: primaryColor,
                    title: Text(
                      reason,
                      style: const TextStyle(fontSize: 14),
                    ),
                    value: reason,
                    groupValue: selectedReason,
                    onChanged: (value) {
                      setDialogState(() {
                        selectedReason = value!;
                      });
                    },
                  );
                }),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Get.back(),
                child: const Text('Go Back'),
              ),
              ElevatedButton(
                onPressed: () {
                  controller.cancelOrder(
                    orderId: widget.orderId,
                    reason: selectedReason,
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  foregroundColor: Colors.white,
                ),
                child: const Text('Confirm Cancel'),
              ),
            ],
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      // appBar: AppBar(
      //   backgroundColor: backgroundColor,
      //   elevation: 0,
      //   centerTitle: true,
      //   leading: Padding(
      //     padding: const EdgeInsets.all(7),
      //     child: Material(
      //       color: lightGreen,
      //       shape: const CircleBorder(),
      //       child: IconButton(
      //         onPressed: () => Get.back(),
      //         icon: const Icon(
      //           Icons.arrow_back,
      //           color: darkGreen,
      //         ),
      //       ),
      //     ),
      //   ),
      //   title: const Text(
      //     'Order Details',
      //     style: TextStyle(
      //       color: textColor,
      //       fontSize: 23,
      //       fontWeight: FontWeight.bold,
      //     ),
      //   ),
      //   actions: [
      //     Padding(
      //       padding: const EdgeInsets.only(right: 17),
      //       child: Icon(
      //         Icons.shopping_bag_outlined,
      //         color: primaryColor,
      //         size: 30,
      //       ),
      //     ),
      //   ],
      // ),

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
          'Order Details',
          style: TextStyle(
            color: textColor,
            fontSize: 23,
            fontWeight: FontWeight.bold,
          ),
        ),
          actions: [
            Padding(
              padding: const EdgeInsets.only(right: 17),
              child: Icon(
                Icons.shopping_bag_outlined,
                color: primaryColor,
                size: 30,
              ),
            ),
          ],
      ),
      body: Obx(() {
        if (controller.isDetailsLoading.value) {
          return const Center(
            child: CircularProgressIndicator(
              color: primaryColor,
            ),
          );
        }

        final data = controller.selectedOrder.value;

        if (data == null || data['order'] == null) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.receipt_long_outlined,
                  size: 55,
                  color: Colors.grey,
                ),
                const SizedBox(height: 12),
                const Text(
                  'Order details not available',
                  style: TextStyle(color: secondaryText),
                ),
                const SizedBox(height: 14),
                ElevatedButton(
                  onPressed: () {
                    controller.getOrderDetails(widget.orderId);
                  },
                  child: const Text('Try Again'),
                ),
              ],
            ),
          );
        }

        final order = Map<String, dynamic>.from(data['order']);

        final items = (data['items'] as List? ?? [])
            .where((item) => item is Map)
            .map((item) => Map<String, dynamic>.from(item))
            .toList();

        final status = (order['status'] ?? 'pending').toString();
        final normalizedStatus = status.toLowerCase().trim();

        final canCancel = normalizedStatus == 'pending';

        return Column(
          children: [
            Expanded(
              child: RefreshIndicator(
                color: primaryColor,
                onRefresh: () async {
                  await controller.getOrderDetails(widget.orderId);
                },
                child: ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(18, 10, 18, 20),
                  children: [
                    orderInformationCard(order, status),

                    sectionCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          sectionHeading(
                            icon: Icons.shopping_bag,
                            title: 'Products (${items.length})',
                          ),
                          const SizedBox(height: 10),
                          if (items.isEmpty)
                            const Text(
                              'No products found.',
                              style: TextStyle(color: secondaryText),
                            )
                          else
                            ...items.asMap().entries.map((entry) {
                              return productCard(
                                entry.value,
                                isLast: entry.key == items.length - 1,
                              );
                            }),
                        ],
                      ),
                    ),

                    deliveryAddressCard(order),

                    orderSummaryCard(order),

                    paymentDetailsCard(order),

                    if (order['cancellation_reason'] != null &&
                        order['cancellation_reason']
                            .toString()
                            .trim()
                            .isNotEmpty)
                      sectionCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            sectionHeading(
                              icon: Icons.info_outline,
                              title: 'Cancellation Reason',
                            ),
                            const SizedBox(height: 12),
                            Text(
                              order['cancellation_reason'].toString(),
                              style: const TextStyle(
                                color: Colors.red,
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                      ),

                    if (canCancel)
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          onPressed: showCancelOrderDialog,
                          icon: const Icon(Icons.cancel_outlined),
                          label: const Text('Cancel Order'),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.red,
                            side: const BorderSide(color: Colors.red),
                            padding: const EdgeInsets.symmetric(
                              vertical: 15,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(15),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),

            SafeArea(
              top: false,
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(18, 12, 18, 14),
                color: backgroundColor,
                // child: SizedBox(
                //   height: 55,
                //   child: ElevatedButton.icon(
                //     onPressed: normalizedStatus == 'cancelled' ||
                //         normalizedStatus == 'refunded'
                //         ? null
                //         : () {
                //       Get.to(
                //             () => OrderTrackingScreen(
                //           orderId: widget.orderId,
                //         ),
                //       );
                //     },
                //     icon: const Icon(
                //       Icons.local_shipping_outlined,
                //       size: 27,
                //     ),
                //     label: const Text(
                //       'Track Order',
                //       style: TextStyle(
                //         fontSize: 15,
                //         fontWeight: FontWeight.bold,
                //       ),
                //     ),
                //     style: ElevatedButton.styleFrom(
                //       backgroundColor: primaryColor,
                //       disabledBackgroundColor: Colors.grey.shade400,
                //       foregroundColor: Colors.white,
                //       elevation: 0,
                //       shape: RoundedRectangleBorder(
                //         borderRadius: BorderRadius.circular(40),
                //       ),
                //     ),
                //   ),
                // ),
                child: SizedBox(
                  height: 55,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(40),
                      gradient: normalizedStatus == 'cancelled' ||
                          normalizedStatus == 'refunded'
                          ? null
                          : const LinearGradient(
                        colors: [
                          Color(0xFF21B53A),
                          Color(0xFF0B7824),
                        ],
                        begin: Alignment.centerLeft,
                        end: Alignment.centerRight,
                      ),
                      color: normalizedStatus == 'cancelled' ||
                          normalizedStatus == 'refunded'
                          ? Colors.grey.shade400
                          : null,
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x302E7D32),
                          blurRadius: 16,
                          offset: Offset(0, 6),
                        ),
                      ],
                    ),
                    child: ElevatedButton.icon(
                      onPressed: normalizedStatus == 'cancelled' ||
                          normalizedStatus == 'refunded'
                          ? null
                          : () {
                        Get.to(
                              () => OrderTrackingScreen(
                            orderId: widget.orderId,
                          ),
                        );
                      },
                      icon: const Icon(
                        Icons.local_shipping_outlined,
                        size: 25,
                      ),
                      label: const Text(
                        'Track Order',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.transparent,
                        disabledBackgroundColor: Colors.transparent,
                        shadowColor: Colors.transparent,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(40),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      }),
    );
  }
}
