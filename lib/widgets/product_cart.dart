
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/cart_controller.dart';
import '../utils/app_constants.dart';
import '../views/home_screen.dart';
import '../views/product_details_screen.dart';

/// Screen ki width ke hisaab se grid ka size (columns, spacing, card height).
/// Small phone (2 cols) -> big phone (2 cols) -> tablet (3-6 cols).
class ProductGridMetrics {
  final int columns;
  final double spacing;
  final double itemWidth;
  final double imageHeight;
  final double infoHeight;

  const ProductGridMetrics._({
    required this.columns,
    required this.spacing,
    required this.itemWidth,
    required this.imageHeight,
    required this.infoHeight,
  });

  double get itemHeight => imageHeight + infoHeight;

  /// Screen ke left/right ka padding (phone chhota -> kam, tablet -> zyada)
  static double sidePadding(double screenWidth) {
    if (screenWidth < 360) return 8;
    if (screenWidth < 600) return 12;
    if (screenWidth < 900) return 16;
    return 24;
  }

  /// [availableWidth] = grid ko milne wali width (side padding hatane ke baad)
  static ProductGridMetrics forWidth(
      BuildContext context,
      double availableWidth,
      ) {
    final spacing =
    availableWidth < 340 ? 8.0 : (availableWidth < 580 ? 12.0 : 16.0);

    // Card kam se kam itna chaudha rahe, uske hisaab se columns nikalo
    final minCardWidth = availableWidth < 580 ? 160.0 : 175.0;

    final columns = ((availableWidth + spacing) / (minCardWidth + spacing))
        .floor()
        .clamp(2, 6)
        .toInt();

    final itemWidth = (availableWidth - spacing * (columns - 1)) / columns;

    return ProductGridMetrics._(
      columns: columns,
      spacing: spacing,
      itemWidth: itemWidth,
      imageHeight: imageHeightFor(itemWidth),
      infoHeight: ProductCard.infoHeightFor(context),
    );
  }

  static double imageHeightFor(double cardWidth) =>
      (cardWidth * 0.85).clamp(110.0, 260.0).toDouble();
}

/// Home (recently viewed / popular) aur Products screen dono me use hone wala card.
/// Card ki size parent decide karta hai (grid ya SizedBox).
class ProductCard extends StatelessWidget {
  final Map<String, dynamic> product;
  final double infoHeight;

  const ProductCard({
    super.key,
    required this.product,
    required this.infoHeight,
  });

  // ---- Niche wale text hisse ki fixed line heights ----
  // Font kaisa bhi ho (Roboto, Samsung, Motorola...), line height yahi rahegi,
  // isliye overflow nahi aata.
  static const double _namePt = 15, _nameLine = 1.25; // 2 lines
  static const double _pricePt = 18, _priceLine = 1.1;
  static const double _stockPt = 13, _stockLine = 1.2;
  static const double _gap = 7; // name aur price ke beech
  static const double _verticalPadding = 8 + 6; // top + bottom

  // Phone ki font size setting itni hi tak card me chalegi
  static const double _minTextScale = 0.85;
  static const double _maxTextScale = 1.3;

  /// Niche wale text hisse ki height (text scale ke hisaab se)
  static double infoHeightFor(BuildContext context) {
    final scaler = MediaQuery.textScalerOf(context).clamp(
      minScaleFactor: _minTextScale,
      maxScaleFactor: _maxTextScale,
    );

    return scaler.scale(_namePt) * _nameLine * 2 +
        _gap +
        scaler.scale(_pricePt) * _priceLine +
        scaler.scale(_stockPt) * _stockLine +
        _verticalPadding +
        2; // chhota safety buffer
  }

  @override
  Widget build(BuildContext context) {
    final name =
    (product['name'] ?? product['product_name'] ?? 'Product').toString();

    final imageUrl = AppConstants.getImageUrl(product['image']?.toString());

    final price = double.tryParse(product['price']?.toString() ?? '') ?? 0;
    final discount =
        double.tryParse(product['discount']?.toString() ?? '') ?? 0;
    final stock = int.tryParse(product['stock']?.toString() ?? '') ?? 0;

    // API discount ko percentage maana gaya hai.
    final discountPercent = discount.clamp(0.0, 100.0);
    final finalPrice = price * (1 - discountPercent / 100);
    final hasDiscount = discountPercent > 0;

    return InkWell(
      borderRadius: BorderRadius.circular(22),
      onTap: () {
        Get.to(() => ProductDetailsScreen(product: product));
      },
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(22),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Container(
                    color: HomeScreen.lightGreen,
                    child: imageUrl.isEmpty
                        ? const Icon(
                      Icons.shopping_basket_outlined,
                      color: HomeScreen.green,
                      size: 48,
                    )
                        : CachedNetworkImage(
                      imageUrl: imageUrl,
                      fit: BoxFit.cover,
                      placeholder: (context, url) => const ImageShimmer(
                        width: double.infinity,
                        height: double.infinity,
                        borderRadius: 0,
                      ),
                      errorWidget: (context, url, error) => const Icon(
                        Icons.broken_image_outlined,
                        color: HomeScreen.green,
                        size: 40,
                      ),
                    ),
                  ),
                  if (hasDiscount)
                    Positioned(
                      top: 10,
                      left: 10,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: HomeScreen.green,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          '${discountPercent.toStringAsFixed(0)}% OFF',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                            height: 1.2,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  Positioned(
                    top: 10,
                    right: 10,
                    child: Obx(() {
                      final cartController = Get.isRegistered<CartController>()
                          ? Get.find<CartController>()
                          : Get.put(CartController());

                      final isFavorite =
                      cartController.isWishlisted(product['id']);

                      return GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () => cartController.toggleWishlist(product),
                        child: Container(
                          width: 34,
                          height: 34,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: Colors.black.withOpacity(0.30),
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.12),
                                blurRadius: 4,
                              ),
                            ],
                          ),
                          child: Icon(
                            isFavorite
                                ? Icons.favorite
                                : Icons.favorite_border,
                            color: isFavorite ? Colors.red : Colors.white,
                            size: 19,
                          ),
                        ),
                      );
                    }),
                  ),
                ],
              ),
            ),

            // Text hissa: text scale limit ke saath, taaki height se bahar na jaye
            MediaQuery.withClampedTextScaling(
              minScaleFactor: _minTextScale,
              maxScaleFactor: _maxTextScale,
              child: SizedBox(
                height: infoHeight,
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
                          fontSize: _namePt,
                          height: _nameLine,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: _gap),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              '₹${finalPrice.toStringAsFixed(0)}',
                              style: const TextStyle(
                                color: HomeScreen.green,
                                fontSize: _pricePt,
                                height: _priceLine,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            if (hasDiscount) ...[
                              const SizedBox(width: 7),
                              Text(
                                '₹${price.toStringAsFixed(0)}',
                                style: const TextStyle(
                                  color: Colors.grey,
                                  fontSize: 13,
                                  height: 1.1,
                                  decoration: TextDecoration.lineThrough,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      Text(
                        stock > 0 ? 'In stock: $stock' : 'Out of stock',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: _stockPt,
                          height: _stockLine,
                          color: stock > 0 ? HomeScreen.green : Colors.red,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
