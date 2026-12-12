import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/cart_controller.dart';
import '../controllers/home_controller.dart';
import '../routes/app_routes.dart';
import '../utils/app_constants.dart';

class ProductDetailsScreen extends StatefulWidget {
  final Map<String, dynamic> product;

  const ProductDetailsScreen({super.key, required this.product});

  @override
  State<ProductDetailsScreen> createState() => _ProductDetailsScreenState();
}

class _ProductDetailsScreenState extends State<ProductDetailsScreen> {


  static const green = Color(0xFF2E7D32);
  static const lightGreen = Color(0xFFE8F5E9);
  static const background = Color(0xFFF7F8F5);
  static const textColor = Color(0xFF1F2937);
  static const greyColor = Color(0xFF687386);

  int quantity = 1;
  bool isWishlisted = false;

  @override
  void initState() {
    super.initState();

    // Product khulte hi Recently Viewed me save karo
    // (home, search, category, cart, wishlist - sab jagah se kaam karega)
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final homeController = Get.isRegistered<HomeController>()
          ? Get.find<HomeController>()
          : Get.put(HomeController());
      homeController.addRecentlyViewed(widget.product);
    });
  }

  @override
  Widget build(BuildContext context) {
    final product = widget.product;

    final name = (product['name'] ?? product['product_name'] ?? 'Product')
        .toString();

    final imageUrl = AppConstants.getImageUrl(product['image']?.toString());

    final price = double.tryParse(product['price']?.toString() ?? '') ?? 0;

    final discount =
        double.tryParse(product['discount']?.toString() ?? '') ?? 0;



    final discountAmount = discount.clamp(0.0, price);
    final finalPrice = price - discountAmount;

    final stock = int.tryParse(product['stock']?.toString() ?? '') ?? 0;

    final description = (product['description'] ?? 'No description available.')
        .toString();

    final cartController = Get.isRegistered<CartController>()
        ? Get.find<CartController>()
        : Get.put(CartController());

    return Scaffold(
      backgroundColor: background,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Product image and top actions
                    SizedBox(
                      height: MediaQuery.of(context).size.width * 0.95,
                      width: double.infinity,
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          Container(
                            color: Colors.white,
                            child: imageUrl.isEmpty
                                ? const Icon(
                              Icons.shopping_basket_outlined,
                              size: 85,
                              color: green,
                            )
                                : CachedNetworkImage(
                              imageUrl: imageUrl,
                              width: double.infinity,
                              height: double.infinity,
                              fit: BoxFit.contain,
                              placeholder: (context, url) => const Center(
                                child: CircularProgressIndicator(color: green),
                              ),
                              errorWidget: (context, url, error) => const Icon(
                                Icons.broken_image_outlined,
                                size: 65,
                                color: Colors.grey,
                              ),
                            ),
                          ),

                          Positioned(
                            top: 16,
                            left: 20,
                            child: InkWell(
                              onTap: () => Get.back(),
                              borderRadius: BorderRadius.circular(13),
                              child: Container(
                                height: 44,
                                width: 44,
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(13),
                                  border: Border.all(
                                    color: const Color(0xFFEAF0EB),
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withValues(alpha: 0.04),
                                      blurRadius: 12,
                                      offset: const Offset(0, 4),
                                    ),
                                  ],
                                ),
                                child: const Icon(
                                  Icons.arrow_back_rounded,
                                  color: textColor,
                                  size: 21,
                                ),
                              ),
                            ),
                          ),

                          Positioned(
                            top: 16,
                            right: 20,
                            child: Material(
                              color: Colors.white.withOpacity(0.92),
                              shape: const CircleBorder(),
                              child:
                              Obx(() {
                                final isFavorite = cartController.isWishlisted(
                                  product['id'],
                                );

                                return IconButton(
                                  onPressed: () {
                                    cartController.toggleWishlist(product);
                                  },
                                  icon: Icon(
                                    isFavorite
                                        ? Icons.favorite
                                        : Icons.favorite_border,
                                    color: isFavorite
                                        ? Colors.red
                                        : const Color(0xFF1F2937),
                                  ),
                                );
                              }),
                            ),
                          ),

                          if (discountAmount > 0)
                            Positioned(
                              left: 20,
                              bottom: 18,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 8,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFEF4444),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Text(
                                  '₹${discountAmount.toStringAsFixed(2)} OFF',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),

                    // Product information
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 24, 20, 30),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            name,
                            style: const TextStyle(
                              fontSize: 25,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF1F2937),
                            ),
                          ),

                          const SizedBox(height: 16),

                          Wrap(
                            spacing: 10,
                            runSpacing: 8,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              Text(
                                '₹${finalPrice.toStringAsFixed(2)}',
                                style: const TextStyle(
                                  color: green,
                                  fontSize: 27,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),

                              if (discountAmount > 0)
                                Text(
                                  '₹${price.toStringAsFixed(2)}',
                                  style: const TextStyle(
                                    color: Colors.blueGrey,
                                    fontSize: 17,
                                    decoration: TextDecoration.lineThrough,
                                  ),
                                ),
                              if (discountAmount > 0)
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 6,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFFCE7E9),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    '₹${discountAmount.toStringAsFixed(2)} OFF',
                                    style: const TextStyle(
                                      color: Color(0xFFDC3545),
                                      fontSize: 13,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                            ],
                          ),

                          const SizedBox(height: 20),

                          Row(
                            children: [
                              if (stock > 0) ...[
                                const Icon(
                                  Icons.check_circle,
                                  color: Color(0xFF10A878),
                                  size: 19,
                                ),
                                const SizedBox(width: 7),
                                const Text(
                                  'In Stock',
                                  style: TextStyle(
                                    color: Color(0xFF10A878),
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ] else
                                const Text(
                                  'Out of Stock',
                                  style: TextStyle(
                                    color: Colors.red,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                            ],
                          ),

                          const SizedBox(height: 36),

                          const Text(
                            'Description',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF1F2937),
                            ),
                          ),

                          const SizedBox(height: 14),

                          Text(
                            description,
                            style: const TextStyle(
                              fontSize: 16,
                              height: 1.7,
                              color: Color(0xFF687386),
                            ),
                          ),

                          const SizedBox(height: 38),

                          const Text(
                            'Quantity',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF1F2937),
                            ),
                          ),

                          const SizedBox(height: 16),

                          Row(
                            children: [
                              OutlinedButton(
                                onPressed: quantity > 1
                                    ? () {
                                  setState(() {
                                    quantity--;
                                  });
                                }
                                    : null,
                                style: OutlinedButton.styleFrom(
                                  minimumSize: const Size(52, 52),
                                  padding: EdgeInsets.zero,
                                  side: const BorderSide(
                                    color: Color(0xFFE0E4EC),
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                child: const Icon(
                                  Icons.remove,
                                  color: Color(0xFF687386),
                                ),
                              ),

                              SizedBox(
                                width: 74,
                                child: Center(
                                  child: Text(
                                    '$quantity',
                                    style: const TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ),

                              OutlinedButton(
                                onPressed: quantity < stock
                                    ? () {
                                  setState(() {
                                    quantity++;
                                  });
                                }
                                    : null,
                                style: OutlinedButton.styleFrom(
                                  minimumSize: const Size(52, 52),
                                  padding: EdgeInsets.zero,
                                  side: const BorderSide(
                                    color: Color(0xFFE0E4EC),
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                child: const Icon(
                                  Icons.add,
                                  color: Color(0xFF687386),
                                ),
                              ),

                              const Spacer(),

                              Flexible(
                                child:
                                Text(
                                  'Total: ₹${(finalPrice * quantity).toStringAsFixed(2)}',
                                  textAlign: TextAlign.end,
                                  style: const TextStyle(
                                    fontSize: 17,
                                    fontWeight: FontWeight.bold,
                                    color: green,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Container (
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 24),
              decoration: const BoxDecoration(
                color: Colors.white,
                border: Border(
                  top: BorderSide(color: Color(0xFFEDEFF3)),
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Obx(() {
                      final inCart = cartController.isInCart(product['id']);

                      return OutlinedButton.icon(
                        onPressed: stock <= 0
                            ? null
                            : () async {
                          if (inCart) {
                            await cartController.removeFromCartByProductId(
                              product['id'],
                            );
                          } else {
                            await cartController.addToCart({
                              ...product,
                              'price': finalPrice,
                              'quantity': quantity,
                            });
                          }
                        },
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size(0, 58),
                          foregroundColor: green,
                          side: const BorderSide(
                            color: Color(0xFF16A34A),
                            width: 1.5,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        icon: Icon(
                          inCart
                              ? Icons.remove_shopping_cart_outlined
                              : Icons.shopping_cart_outlined,
                        ),
                        label: FittedBox(
                          child: Text(
                            inCart ? 'Remove from Cart' : 'Add to Cart',
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      );
                    }),
                  ),

                  const SizedBox(width: 12),
                  Expanded(
                    child: SizedBox(
                      height: 58,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: stock <= 0
                              ? null
                              : const LinearGradient(
                            colors: [
                              Color(0xFF21B53A),
                              Color(0xFF0B7824),
                            ],
                            begin: Alignment.centerLeft,
                            end: Alignment.centerRight,
                          ),
                          color: stock <= 0 ? Colors.grey.shade400 : null,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: stock <= 0
                              ? []
                              : [
                            BoxShadow(
                              color: const Color(0xFF07852B).withValues(alpha: 0.25),
                              blurRadius: 14,
                              offset: const Offset(0, 5),
                            ),
                          ],
                        ),
                        child: ElevatedButton(
                          onPressed: stock <= 0
                              ? null
                              : () {
                            Get.toNamed(
                              AppRoutes.checkout,
                              arguments: {
                                'type': 'buyNow',
                                'product': {
                                  ...product,
                                  'price': finalPrice,
                                },
                                'quantity': quantity,
                              },
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.transparent,
                            disabledBackgroundColor: Colors.transparent,
                            shadowColor: Colors.transparent,
                            foregroundColor: Colors.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                          child: const Text(
                            'Buy Now',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            )
          ],
        ),
      ),
    );
  }
}
