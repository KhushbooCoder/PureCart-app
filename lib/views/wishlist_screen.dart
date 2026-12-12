import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:pure_cart/views/product_details_screen.dart';

import '../controllers/cart_controller.dart';
import '../utils/app_constants.dart';

class WishlistScreen extends StatelessWidget {
  const WishlistScreen({super.key});

  static const Color green = Color(0xFF27833B);
  static const Color background = Color(0xFFF7F9F6);

  @override
  Widget build(BuildContext context) {
    final cartController = Get.isRegistered<CartController>()
        ? Get.find<CartController>()
        : Get.put(CartController());

    return Scaffold(
      backgroundColor: background,
      appBar: AppBar( centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: const Text(
          'My Wishlist',
          style: TextStyle(
            color: green,
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          Obx(
                () => Container(
              margin: const EdgeInsets.only(right: 16),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
              decoration: BoxDecoration(
                color: const Color(0xFFE8F5E9),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                children: [
                  const Icon(Icons.favorite, color: green, size: 17),
                  const SizedBox(width: 5),
                  Text(
                    '${cartController.wishlistItems.length}',
                    style: const TextStyle(
                      color: green,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      body: Obx(() {
        final wishlist = cartController.wishlistItems;

        if (wishlist.isEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(30),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    height: 125,
                    width: 125,
                    decoration: const BoxDecoration(
                      color: Color(0xFFE8F5E9),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.favorite_border_rounded,
                      color: green,
                      size: 65,
                    ),
                  ),
                  const SizedBox(height: 22),
                  const Text(
                    'Your wishlist is empty!',
                    style: TextStyle(
                      fontSize: 21,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF202820),
                    ),
                  ),
                  const SizedBox(height: 9),
                  const Text(
                    'Save your favourite products here\nand find them whenever you need.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.grey,
                      fontSize: 14,
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),
          );
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 18, 16, 12),
              child: Row(
                children: [
                  const Text(
                    'Your favourites',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF202820),
                    ),
                  ),
                  const Spacer(),
                  Text(
                    '${wishlist.length} items saved',
                    style: const TextStyle(color: Colors.grey, fontSize: 12),
                  ),
                ],
              ),
            ),
            Expanded(
              child: GridView.builder(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
                itemCount: wishlist.length,
                gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                  maxCrossAxisExtent: 230,
                  crossAxisSpacing: 14,
                  mainAxisSpacing: 14,
                  childAspectRatio: 0.69,
                ),
                itemBuilder: (context, index) {
                  final item = wishlist[index];

                  final name =
                  (item['name'] ?? item['product_name'] ?? 'Product')
                      .toString();

                  final price =
                      double.tryParse(item['price']?.toString() ?? '') ?? 0;

                  final discount =
                      double.tryParse(item['discount']?.toString() ?? '') ?? 0;

                  final imageUrl = AppConstants.getImageUrl(
                    item['image']?.toString(),
                  );

                  return Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: const Color(0xFFEDEFEA)),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.035),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(10),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            flex: 6,
                            child: Stack(
                              children: [
                                Positioned.fill(
                                  child: InkWell(
                                    onTap: () {
                                      final productId =
                                          item['product_id'] ?? item['productId'] ?? item['id'];

                                      Get.to(
                                            () => ProductDetailsScreen(
                                          product: {
                                            ...Map<String, dynamic>.from(item),
                                            'id': productId,
                                          },
                                        ),
                                      );
                                    },
                                    child: ClipRRect(
                                      borderRadius: BorderRadius.circular(13),
                                      child: Container(
                                        color: const Color(0xFFF5F7F2),
                                        child: imageUrl.isEmpty
                                            ? const Icon(
                                          Icons.shopping_basket_outlined,
                                          size: 50,
                                          color: green,
                                        )
                                            : CachedNetworkImage(
                                          imageUrl: imageUrl,
                                          // fit: BoxFit.contain,
                                          fit: BoxFit.cover,
                                          width: double.infinity,
                                          height: double.infinity,
                                          placeholder: (_, __) => const Center(
                                            child: CircularProgressIndicator(
                                              strokeWidth: 2,
                                              color: green,
                                            ),
                                          ),
                                          errorWidget: (_, __, ___) => const Icon(
                                            Icons.image_not_supported,
                                            color: Colors.grey,
                                            size: 40,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                                if (discount > 0)
                                  Positioned(
                                    top: 7,
                                    left: 7,
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 7,
                                        vertical: 4,
                                      ),
                                      decoration: BoxDecoration(
                                        color: green,
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                      child: Text(
                                        '${discount.toStringAsFixed(discount % 1 == 0 ? 0 : 1)}% OFF',
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 10,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                  ),
                                Positioned(
                                  top: 5,
                                  right: 5,
                                  child: Material(
                                    color: Colors.white,
                                    shape: const CircleBorder(),
                                    elevation: 1,
                                    child: IconButton(
                                      visualDensity: VisualDensity.compact,
                                      constraints: const BoxConstraints(
                                        minWidth: 34,
                                        minHeight: 34,
                                      ),
                                      padding: EdgeInsets.zero,
                                      onPressed: () async {
                                        await cartController.removeFromWishlist(
                                          item['id'],
                                        );
                                        if (Get.isSnackbarOpen) {
                                          Get.closeCurrentSnackbar();
                                        }
                                        Get.snackbar(
                                          'Wishlist',
                                          '$name removed from wishlist',
                                          snackPosition: SnackPosition.BOTTOM,
                                          margin: const EdgeInsets.all(12),
                                        );
                                      },
                                      icon: const Icon(
                                        Icons.favorite,
                                        color: Colors.red,
                                        size: 19,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 11),
                          Text(
                            name,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF252925),
                              height: 1.25,
                            ),
                          ),
                          const SizedBox(height: 7),
                          Row(
                            children: [
                              Flexible(
                                child: Text(
                                  '₹${price.toStringAsFixed(2)}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 17,
                                    color: green,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              if (discount > 0) ...[
                                const SizedBox(width: 5),
                                Flexible(
                                  child: Text(
                                    '₹${(price + discount).toStringAsFixed(2)}',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 11,
                                      color: Colors.grey,
                                      decoration: TextDecoration.lineThrough,
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                          // const Spacer(),
                          SizedBox(height: 10,),

                          SizedBox(
                            width: double.infinity,
                            height: 39,
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(
                                  colors: [
                                    Color(0xFF21B53A),
                                    Color(0xFF0B7824),
                                  ],
                                  begin: Alignment.centerLeft,
                                  end: Alignment.centerRight,
                                ),
                                borderRadius: BorderRadius.circular(10),
                                boxShadow: [
                                  BoxShadow(
                                    color: const Color(0xFF07852B).withValues(alpha: 0.20),
                                    blurRadius: 8,
                                    offset: const Offset(0, 3),
                                  ),
                                ],
                              ),
                              child: ElevatedButton(
                                onPressed: () {
                                  cartController.addToCart(item);
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.transparent,
                                  shadowColor: Colors.transparent,
                                  foregroundColor: Colors.white,
                                  elevation: 0,
                                  padding: const EdgeInsets.symmetric(horizontal: 5),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                ),
                                child: const Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      Icons.shopping_cart_outlined,
                                      size: 17,
                                    ),
                                    SizedBox(width: 6),
                                    Flexible(
                                      child: Text(
                                        'Add to Cart',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          )
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        );
      }),
    );
  }
}
