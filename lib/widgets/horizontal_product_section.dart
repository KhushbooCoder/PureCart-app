// import 'package:cached_network_image/cached_network_image.dart';
// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
//
// import '../utils/app_constants.dart';
// import '../views/product_details_screen.dart';
//
// /// Home screen par horizontal product row
// /// (Recently Viewed / Top Picks dono me use hota hai).
// class HorizontalProductSection extends StatelessWidget {
//   static const _green = Color(0xFF2E7D32);
//   static const _lightGreen = Color(0xFFE8F5E9);
//
//   final String title;
//   final List<dynamic> products;
//   final String? actionLabel;
//   final VoidCallback? onAction;
//
//   const HorizontalProductSection({
//     super.key,
//     required this.title,
//     required this.products,
//     this.actionLabel,
//     this.onAction,
//   });
//
//   @override
//   Widget build(BuildContext context) {
//     if (products.isEmpty) return const SizedBox.shrink();
//
//     final textScale =
//     MediaQuery.textScalerOf(context).scale(1.0).clamp(1.0, 1.3);
//
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Row(
//           mainAxisAlignment: MainAxisAlignment.spaceBetween,
//           children: [
//             Text(
//               title,
//               style: const TextStyle(
//                 fontSize: 20,
//                 fontWeight: FontWeight.bold,
//               ),
//             ),
//             if (actionLabel != null)
//               TextButton(
//                 onPressed: onAction,
//                 child: Text(
//                   actionLabel!,
//                   style: const TextStyle(color: _green),
//                 ),
//               ),
//           ],
//         ),
//         const SizedBox(height: 6),
//         SizedBox(
//           height: 118 + 92 * textScale,
//           child: ListView.separated(
//             scrollDirection: Axis.horizontal,
//             padding: const EdgeInsets.symmetric(horizontal: 2),
//             itemCount: products.length,
//             separatorBuilder: (_, __) => const SizedBox(width: 12),
//             itemBuilder: (context, index) {
//               final product = Map<String, dynamic>.from(products[index] as Map);
//               return _card(product);
//             },
//           ),
//         ),
//       ],
//     );
//   }
//
//   Widget _card(Map<String, dynamic> product) {
//     final name =
//     (product['name'] ?? product['product_name'] ?? 'Product').toString();
//     final imageUrl = AppConstants.getImageUrl(product['image']?.toString());
//
//     final price = double.tryParse(product['price']?.toString() ?? '') ?? 0;
//     final discount =
//         double.tryParse(product['discount']?.toString() ?? '') ?? 0;
//     final discountPercent = discount.clamp(0.0, 100.0);
//     final hasDiscount = discountPercent > 0;
//     final finalPrice = price * (1 - discountPercent / 100);
//
//     return InkWell(
//       borderRadius: BorderRadius.circular(18),
//       onTap: () => Get.to(() => ProductDetailsScreen(product: product)),
//       child: Container(
//         width: 140,
//         decoration: BoxDecoration(
//           color: Colors.white,
//           borderRadius: BorderRadius.circular(18),
//         ),
//         clipBehavior: Clip.antiAlias,
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             SizedBox(
//               height: 118,
//               width: double.infinity,
//               child: Stack(
//                 fit: StackFit.expand,
//                 children: [
//                   Container(
//                     color: _lightGreen,
//                     child: imageUrl.isEmpty
//                         ? const Icon(Icons.shopping_basket_outlined,
//                         color: _green, size: 36)
//                         : CachedNetworkImage(
//                       imageUrl: imageUrl,
//                       fit: BoxFit.cover,
//                       memCacheWidth: 400,
//                       placeholder: (_, __) =>
//                           Container(color: _lightGreen),
//                       errorWidget: (_, __, ___) => const Icon(
//                         Icons.broken_image_outlined,
//                         color: _green,
//                         size: 32,
//                       ),
//                     ),
//                   ),
//                   if (hasDiscount)
//                     Positioned(
//                       top: 8,
//                       left: 8,
//                       child: Container(
//                         padding: const EdgeInsets.symmetric(
//                             horizontal: 7, vertical: 3),
//                         decoration: BoxDecoration(
//                           color: _green,
//                           borderRadius: BorderRadius.circular(8),
//                         ),
//                         child: Text(
//                           '${discountPercent.toStringAsFixed(0)}% OFF',
//                           style: const TextStyle(
//                             color: Colors.white,
//                             fontSize: 10,
//                             fontWeight: FontWeight.bold,
//                           ),
//                         ),
//                       ),
//                     ),
//                 ],
//               ),
//             ),
//             Expanded(
//               child: Padding(
//                 padding: const EdgeInsets.fromLTRB(10, 8, 10, 6),
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     Text(
//                       name,
//                       maxLines: 2,
//                       overflow: TextOverflow.ellipsis,
//                       style: const TextStyle(
//                         color: Color(0xFF1F2937),
//                         fontSize: 13,
//                         fontWeight: FontWeight.w700,
//                       ),
//                     ),
//                     const Spacer(),
//                     FittedBox(
//                       fit: BoxFit.scaleDown,
//                       alignment: Alignment.centerLeft,
//                       child: Row(
//                         crossAxisAlignment: CrossAxisAlignment.end,
//                         children: [
//                           Text(
//                             '₹${finalPrice.toStringAsFixed(0)}',
//                             style: const TextStyle(
//                               color: _green,
//                               fontSize: 16,
//                               fontWeight: FontWeight.bold,
//                             ),
//                           ),
//                           if (hasDiscount) ...[
//                             const SizedBox(width: 6),
//                             Text(
//                               '₹${price.toStringAsFixed(0)}',
//                               style: const TextStyle(
//                                 color: Colors.grey,
//                                 fontSize: 12,
//                                 decoration: TextDecoration.lineThrough,
//                               ),
//                             ),
//                           ],
//                         ],
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }


import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../utils/app_constants.dart';
import '../views/product_details_screen.dart';

/// Home screen par horizontal product row
/// (Recently Viewed / Top Picks dono me use hota hai).
class HorizontalProductSection extends StatelessWidget {
  static const _green = Color(0xFF2E7D32);
  static const _lightGreen = Color(0xFFE8F5E9);

  final String title;
  final List<dynamic> products;
  final String? actionLabel;
  final VoidCallback? onAction;

  const HorizontalProductSection({
    super.key,
    required this.title,
    required this.products,
    this.actionLabel,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    if (products.isEmpty) return const SizedBox.shrink();

    final textScale =
    MediaQuery.textScalerOf(context).scale(1.0).clamp(1.0, 1.3);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              title,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            if (actionLabel != null)
              TextButton(
                onPressed: onAction,
                child: Text(
                  actionLabel!,
                  style: const TextStyle(color: _green),
                ),
              ),
          ],
        ),
        const SizedBox(height: 6),
        SizedBox(
          height: 118 + 92 * textScale,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 2),
            itemCount: products.length,
            separatorBuilder: (_, __) => const SizedBox(width: 12),
            itemBuilder: (context, index) {
              final product = Map<String, dynamic>.from(products[index] as Map);
              return _card(product);
            },
          ),
        ),
      ],
    );
  }

  Widget _card(Map<String, dynamic> product) {
    final name =
    (product['name'] ?? product['product_name'] ?? 'Product').toString();
    final imageUrl = AppConstants.getImageUrl(product['image']?.toString());

    final price = double.tryParse(product['price']?.toString() ?? '') ?? 0;
    final discount =
        double.tryParse(product['discount']?.toString() ?? '') ?? 0;
    final discountPercent = discount.clamp(0.0, 100.0);
    final hasDiscount = discountPercent > 0;
    final finalPrice = price * (1 - discountPercent / 100);

    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: () => Get.to(() => ProductDetailsScreen(product: product)),
      child: Container(
        width: 140,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              height: 118,
              width: double.infinity,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Container(
                    color: _lightGreen,
                    child: imageUrl.isEmpty
                        ? const Icon(Icons.shopping_basket_outlined,
                        color: _green, size: 36)
                        : CachedNetworkImage(
                      imageUrl: imageUrl,
                      fit: BoxFit.cover,
                      memCacheWidth: 400,
                      placeholder: (_, __) =>
                          Container(color: _lightGreen),
                      errorWidget: (_, __, ___) => const Icon(
                        Icons.broken_image_outlined,
                        color: _green,
                        size: 32,
                      ),
                    ),
                  ),
                  if (hasDiscount)
                    Positioned(
                      top: 8,
                      left: 8,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 7, vertical: 3),
                        decoration: BoxDecoration(
                          color: _green,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          '${discountPercent.toStringAsFixed(0)}% OFF',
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
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(10, 8, 10, 6),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Color(0xFF1F2937),
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const Spacer(),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            '₹${finalPrice.toStringAsFixed(0)}',
                            style: const TextStyle(
                              color: _green,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          if (hasDiscount) ...[
                            const SizedBox(width: 6),
                            Text(
                              '₹${price.toStringAsFixed(0)}',
                              style: const TextStyle(
                                color: Colors.grey,
                                fontSize: 12,
                                decoration: TextDecoration.lineThrough,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
