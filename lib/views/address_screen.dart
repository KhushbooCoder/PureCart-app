import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shimmer/shimmer.dart';

import '../controllers/address_controller.dart';
import '../routes/app_routes.dart';

class AddressScreen extends StatelessWidget {
  AddressScreen({super.key});

  final AddressController controller = Get.put(AddressController());

  static const Color primaryColor = Color(0xFF16A34A);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F8FA),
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
                    size: 18,
                  ),
                ),
              ),
            ),
          ),
        ),
        title: const Text(
          'My Addresses',
          style: TextStyle(
            fontSize: 23,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),

      body: Obx(() {
        if (controller.isLoading.value && controller.addresses.isEmpty) {
          return const _AddressLoadingShimmer();
        }

        if (controller.addresses.isEmpty) {
          return LayoutBuilder(
            builder: (context, constraints) {
              return Center(
                child: SingleChildScrollView(
                  padding: EdgeInsets.symmetric(
                    horizontal: constraints.maxWidth < 360 ? 20 : 28,
                    vertical: 24,
                  ),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 460),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.location_off_outlined,
                          size: 65,
                          color: Colors.grey.shade400,
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          'No Addresses Found',
                          style: TextStyle(
                            fontSize: 19,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Add your delivery address to continue shopping.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.grey.shade600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          );
        }

        return RefreshIndicator(
          color: primaryColor,
          onRefresh: controller.fetchAddresses,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final contentWidth = constraints.maxWidth > 720
                  ? 680.0
                  : constraints.maxWidth;
              return Center(
                child: SizedBox(
                  width: contentWidth,
                  child: ListView(
                    padding: EdgeInsets.symmetric(
                      horizontal: constraints.maxWidth > 720 ? 24 : 16,
                      vertical: 16,
                    ),
                    children: [
                      const Text(
                        'Saved Addresses',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 14),

                      ...controller.addresses.map((address) {
                        final bool isDefault =
                        controller.isDefault(address);

                        final String addressType =
                        (address['address_type'] ?? 'home').toString();

                        final IconData addressIcon =
                        addressType == 'work'
                            ? Icons.work_outline
                            : addressType == 'other'
                            ? Icons.location_on_outlined
                            : Icons.home_outlined;

                        final int? addressId = int.tryParse(
                          address['id'].toString(),
                        );

                        return Container(
                          margin: const EdgeInsets.only(bottom: 14),
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: isDefault
                                  ? primaryColor
                                  : Colors.grey.shade200,
                              width: isDefault ? 1.5 : 1,
                            ),
                          ),

                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Icon(
                                    addressIcon,
                                    color: primaryColor,
                                    size: 23,
                                  ),

                                  const SizedBox(width: 8),

                                  Expanded(
                                    child: Text(
                                      addressType.toUpperCase(),
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 14,
                                      ),
                                    ),
                                  ),

                                  if (isDefault)
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 5,
                                      ),
                                      decoration: BoxDecoration(
                                        color: primaryColor.withValues(
                                          alpha: 0.10,
                                        ),
                                        borderRadius:
                                        BorderRadius.circular(20),
                                      ),
                                      child: const Text(
                                        'DEFAULT',
                                        style: TextStyle(
                                          color: primaryColor,
                                          fontSize: 10,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                ],
                              ),

                              const SizedBox(height: 14),

                              Text(
                                (address['full_name'] ?? '').toString(),
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),

                              const SizedBox(height: 5),

                              Text(
                                (address['phone'] ?? '').toString(),
                                style: TextStyle(
                                  color: Colors.grey.shade700,
                                  fontSize: 13,
                                ),
                              ),

                              const SizedBox(height: 9),

                              Text(
                                [
                                  address['address_line1'],
                                  address['address_line2'],
                                  address['city'],
                                  address['state'],
                                  address['pincode'],
                                  address['country'],
                                ]
                                    .where((value) =>
                                value != null &&
                                    value.toString().trim().isNotEmpty)
                                    .join(', '),
                                style: TextStyle(
                                  color: Colors.grey.shade700,
                                  height: 1.5,
                                  fontSize: 13,
                                ),
                              ),

                              const SizedBox(height: 14),

                              Divider(color: Colors.grey.shade200),

                              Wrap(
                                spacing: 12,
                                runSpacing: 8,
                                children: [
                                  if (!isDefault)
                                    TextButton.icon(
                                      onPressed: addressId == null
                                          ? null
                                          : () => controller.setDefaultAddress(
                                        addressId,
                                      ),
                                      icon: const Icon(
                                        Icons.check_circle_outline,
                                        size: 17,
                                      ),
                                      label: const Text('Set Default'),
                                      style: TextButton.styleFrom(
                                        foregroundColor: primaryColor,
                                      ),
                                    ),

                                  TextButton.icon(
                                    onPressed: () {
                                      Get.toNamed(
                                        AppRoutes.addEditAddress,
                                        arguments: address,
                                      );
                                    },
                                    icon: const Icon(
                                      Icons.edit_outlined,
                                      size: 17,
                                    ),
                                    label: const Text('Edit'),
                                    style: TextButton.styleFrom(
                                      foregroundColor: Colors.blue,
                                    ),
                                  ),

                                  TextButton.icon(
                                    onPressed: addressId == null
                                        ? null
                                        : () {
                                      Get.dialog(
                                        AlertDialog(
                                          title: const Text(
                                            'Delete Address?',
                                          ),
                                          content: const Text(
                                            'Are you sure you want to delete this address?',
                                          ),
                                          actions: [
                                            TextButton(
                                              onPressed: Get.back,
                                              child: const Text('Cancel'),
                                            ),
                                            TextButton(
                                              onPressed: () async {
                                                Get.back();
                                                await controller
                                                    .deleteAddress(
                                                  addressId,
                                                );
                                              },
                                              child: const Text(
                                                'Delete',
                                                style: TextStyle(
                                                  color: Colors.red,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      );
                                    },
                                    icon: const Icon(
                                      Icons.delete_outline,
                                      size: 17,
                                    ),
                                    label: const Text('Delete'),
                                    style: TextButton.styleFrom(
                                      foregroundColor: Colors.red,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        );
                      }),

                      const SizedBox(height: 80),
                    ],
                  ),
                ),
              );
            },
          ),
        );
      }),

      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Get.toNamed(AppRoutes.addEditAddress);
        },
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Add Address'),
      ),
    );
  }
}


class _AddressLoadingShimmer extends StatelessWidget {
  const _AddressLoadingShimmer();

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: const Color(0xFFE8E8E8),
      highlightColor: Colors.white,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const SizedBox(height: 8),
          Container(
            height: 22,
            width: 150,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(6),
            ),
          ),
          const SizedBox(height: 18),
          ...List.generate(
            2,
                (index) => Container(
              height: 170,
              margin: const EdgeInsets.only(bottom: 14),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(height: 14, width: 90, color: const Color(0xFFE9ECEF)),
                  const SizedBox(height: 18),
                  Container(height: 15, width: 160, color: const Color(0xFFE9ECEF)),
                  const SizedBox(height: 12),
                  Container(height: 12, width: double.infinity, color: const Color(0xFFE9ECEF)),
                  const SizedBox(height: 8),
                  Container(height: 12, width: 210, color: const Color(0xFFE9ECEF)),
                  const Spacer(),
                  Container(height: 1, width: double.infinity, color: const Color(0xFFF0F0F0)),
                  const SizedBox(height: 12),
                  Container(height: 14, width: 180, color: const Color(0xFFE9ECEF)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

