import 'dart:async';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:pure_cart/views/search_screen.dart';
import 'package:shimmer/shimmer.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';

import '../controllers/home_controller.dart';
import '../routes/app_routes.dart';
import '../utils/app_constants.dart';

import '../widgets/product_cart.dart';
import 'category_products_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  static const green = Color(0xFF2E7D32);
  static const lightGreen = Color(0xFFE8F5E9);
  static const orange = Color(0xFFFF8A00);
  static const background = Color(0xFFF7F8F5);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>{
  // Banner ki height badhani ho to ratio chhota karo (3/2 -> 4/3)
  static const double _bannerAspectRatio = 8 / 4;

  // Home par "Top Picks for You" grid me kitne products dikhane hain
  static const int _topPicksLimit = 6;

  final PageController _bannerController = PageController();
  Timer? _bannerTimer;
  int _currentBanner = 0;

  @override
  void initState() {
    super.initState();
    _startBannerTimer();
  }

  void _startBannerTimer() {
    _bannerTimer?.cancel();
    _bannerTimer = Timer.periodic(const Duration(seconds: 3), (_) {
      if (!_bannerController.hasClients) return;

      final controller = Get.isRegistered<HomeController>()
          ? Get.find<HomeController>()
          : null;
      final count = controller?.banners.length ?? 0;
      if (count < 2) return;

      final next = (_currentBanner + 1) % count;

      _bannerController.animateToPage(
        next,
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeInOut,
      );
    });
  }

  @override
  void dispose() {
    _bannerTimer?.cancel();
    _bannerController.dispose();
    super.dispose();
  }

  double _bannerHeight(BuildContext context) {
    return (MediaQuery.sizeOf(context).width * 0.46).clamp(145.0, 185.0);
  }

  static const double _bannerRadius = 20;
  static const double _bannerHPadding = 4;

  Widget _bannerFrame(BuildContext context, Widget child) {
    return SizedBox(
      height: _bannerHeight(context),
      width: double.infinity,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: _bannerHPadding),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(_bannerRadius),
          child: child,
        ),
      ),
    );
  }
  @override
  Widget build(BuildContext context) {
    final controller = Get.isRegistered<HomeController>()
        ? Get.find<HomeController>()
        : Get.put(HomeController());

    return Scaffold(
      backgroundColor: HomeScreen.background,
      body: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.dark,
        child: Column(
          children: [
            // Fixed header (scroll nahi hoga)
            _buildHeader(controller),

            Expanded(
              child: Obx(() {
                final hasData = controller.categories.isNotEmpty ||
                    controller.products.isNotEmpty ||
                    controller.banners.isNotEmpty;

                // Top Picks (highest discount wale in-stock products)
                final topPicks = _topPicks(controller);

                return RefreshIndicator(
                  onRefresh: controller.loadHomeData,
                  color: HomeScreen.green,
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(8, 20, 8, 24),
                    children: [
                      if (controller.banners.isEmpty &&
                          (controller.isBannersLoading.value || controller.isLoading.value))
                        _bannerFrame(
                          context,
                          const ImageShimmer(
                            width: double.infinity,
                            height: double.infinity,
                            borderRadius: 0,
                          ),
                        )
                      else if (controller.banners.isNotEmpty)
                        SizedBox(
                          height: _bannerHeight(context),
                          width: double.infinity,
                          child: PageView.builder(
                            // itemCount: controller.banners.length,
                            controller: _bannerController,
                            itemCount: controller.banners.length,
                            onPageChanged: (index) {
                              _currentBanner = index;
                            },
                            itemBuilder: (context, index) {
                              final banner = controller.banners[index];
                              final imageUrl =
                              AppConstants.getImageUrl(banner['image']?.toString());

                              // Banner par kahin bhi tap karo -> All Products
                              return GestureDetector(
                                behavior: HitTestBehavior.opaque,
                                onTap: _openAllProducts,
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: _bannerHPadding),
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(_bannerRadius),
                                    child: imageUrl.isEmpty
                                        ? Container(
                                      color: HomeScreen.lightGreen,
                                      child: const Center(
                                        child: Icon(Icons.image_not_supported_outlined,
                                            size: 40, color: Colors.grey),
                                      ),
                                    )
                                        : CachedNetworkImage(
                                      imageUrl: imageUrl,
                                      width: double.infinity,
                                      height: double.infinity,
                                      fit: BoxFit.cover,
                                      memCacheWidth: 900,
                                      fadeInDuration: const Duration(milliseconds: 150),
                                      placeholder: (_, __) => const ImageShimmer(
                                        width: double.infinity,
                                        height: double.infinity,
                                        borderRadius: 0,
                                      ),
                                      errorWidget: (_, url, error) {
                                        debugPrint('BANNER ERROR: $url | $error');
                                        return Container(
                                          color: HomeScreen.lightGreen,
                                          child: const Center(
                                            child: Icon(Icons.image_not_supported_outlined,
                                                size: 40, color: Colors.grey),
                                          ),
                                        );
                                      },
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                        )
                      else
                        const SizedBox(
                          height: 150,
                          child: Center(
                            child: Text(
                              'Banners are currently unavailable.',
                              style: TextStyle(color: Colors.grey),
                            ),
                          ),
                        ),

                      if (controller.banners.length > 1) ...[
                        const SizedBox(height: 8),
                        Center(
                          child: SmoothPageIndicator(
                            controller: _bannerController,
                            count: controller.banners.length,
                            effect: const ExpandingDotsEffect(
                              dotHeight: 6,
                              dotWidth: 6,
                              activeDotColor: HomeScreen.green,
                              dotColor: Color(0xFFC8E6C9),
                            ),
                          ),
                        ),
                      ],
                     // const SizedBox(height: 5),

                      // Categories heading
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Categories',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          TextButton(
                            onPressed: () {
                              Get.toNamed(AppRoutes.categories);
                            },
                            child: const Text(
                              'See all',
                              style: TextStyle(color: HomeScreen.green),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 2),

                      if (controller.isCategoriesLoading.value &&
                          controller.categories.isEmpty)
                        const CategoryListShimmer()
                      else if (controller.categories.isEmpty)
                        const SizedBox(
                          height: 85,
                          child: Center(
                            child: Text(
                              'Categories are currently unavailable.',
                              style: TextStyle(color: Colors.grey),
                            ),
                          ),
                        )
                      else
                        SizedBox(
                          height: 110,
                          child: ListView.builder(
                            scrollDirection: Axis.horizontal,
                            itemCount: controller.categories.length,
                            itemBuilder: (context, index) {
                              final category = controller.categories[index];

                              final name = category['name']?.toString() ??
                                  category['category_name']?.toString() ??
                                  'Category';

                              final imageUrl = AppConstants.getImageUrl(
                                category['image']?.toString(),
                              );

                              return SizedBox(
                                width: 82,
                                child: Padding(
                                  padding: const EdgeInsets.only(right: 13),
                                  child: InkWell(
                                    borderRadius: BorderRadius.circular(12),
                                    onTap: () {
                                      final rawId = category['id'] ??
                                          category['category_id'];
                                      final categoryId =
                                      int.tryParse(rawId.toString());

                                      if (categoryId == null ||
                                          categoryId <= 0) {
                                        if (Get.isSnackbarOpen) {
                                          Get.closeCurrentSnackbar();
                                        }
                                        Get.snackbar(
                                          'Category',
                                          'Invalid category ID',
                                          snackPosition: SnackPosition.BOTTOM,
                                        );
                                        return;
                                      }

                                      Get.to(
                                            () => CategoryProductsScreen(
                                          categoryId: categoryId,
                                          categoryName: name,
                                        ),
                                      );
                                    },
                                    child: Column(
                                      children: [
                                        Container(
                                          width: 66,
                                          height: 66,
                                          decoration: const BoxDecoration(
                                            color: HomeScreen.lightGreen,
                                            shape: BoxShape.circle,
                                          ),
                                          clipBehavior: Clip.antiAlias,
                                          child: imageUrl.isEmpty
                                              ? const Icon(
                                            Icons.eco_outlined,
                                            size: 32,
                                            color: HomeScreen.green,
                                          )
                                              : CachedNetworkImage(
                                            imageUrl: imageUrl,
                                            width: 66,
                                            height: 66,
                                            fit: BoxFit.cover,
                                            placeholder: (context, url) =>
                                            const ImageShimmer(
                                              width: 66,
                                              height: 66,
                                              borderRadius: 50,
                                            ),
                                            errorWidget:
                                                (context, url, error) =>
                                            const Icon(
                                              Icons.eco_outlined,
                                              size: 32,
                                              color: HomeScreen.green,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(height: 8),
                                        Text(
                                          name,
                                          maxLines: 2,
                                          textAlign: TextAlign.center,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(fontSize: 12),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                        ),

                      // const SizedBox(height: 5),

                      // Recently Viewed - sirf tab dikhega jab user ne product dekha ho
                      _buildRecentlyViewedSection(controller),

                      // Top Picks for You (GridView)
                      if (controller.isProductsLoading.value &&
                          controller.allProducts.isEmpty) ...[
                       // const SizedBox(height: 16),
                        const ProductGridShimmer(),
                      ] else if (topPicks.isNotEmpty) ...[
                        const SizedBox(height: 5),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Top Picks for You',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            TextButton(
                              onPressed: _openAllProducts,
                              child: const Text(
                                'See all',
                                style: TextStyle(color: HomeScreen.green),
                              ),
                            ),
                          ],
                        ),
                       // const SizedBox(height: 8),
                        _buildTopPicksGrid(topPicks),
                      ],

                      if (controller.errorMessage.value.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 16, bottom: 12),
                          child: Column(
                            children: [
                              Text(
                                controller.errorMessage.value,
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  color: Colors.red,
                                  fontSize: 12,
                                ),
                              ),
                              TextButton.icon(
                                onPressed: controller.isLoading.value
                                    ? null
                                    : controller.loadHomeData,
                                icon: const Icon(Icons.refresh),
                                label: const Text('Try Again'),
                                style: TextButton.styleFrom(
                                  foregroundColor: HomeScreen.green,
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                );
              }),
            ),
          ],
        ),
      ),
    );
  }

  // ---------------- HEADER ----------------
  Widget _buildHeader(HomeController controller) {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [Colors.white, Color(0xFFE8F5E9), Color(0xFFA5D6A7)],
        ),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(28),
          bottomRight: Radius.circular(28),
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 6, 16, 10),
          child: Column(
            children: [
              Row(
                children: [
                  const Icon(
                    Icons.location_on,
                    color: HomeScreen.green,
                    size: 26,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Obx(() {
                      final address = controller.selectedAddress;

                      final city = address['city']?.toString() ?? '';
                      final pincode = address['pincode']?.toString() ?? '';

                      return GestureDetector(
                        onTap: () async {
                          await Get.toNamed(AppRoutes.addresses);

                          // Address screen se wapas aane par latest address fetch
                          controller.loadDefaultAddress();
                        },
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Deliver to',
                              style: TextStyle(
                                color: Colors.grey,
                                fontSize: 13,
                              ),
                            ),
                            //  const SizedBox(height: 2),
                            Row(
                              children: [
                                Flexible(
                                  child: Text(
                                    city.isNotEmpty
                                        ? '$city, $pincode'
                                        : 'Select Address',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.bold,
                                      //color: Colors.black87,
                                      color: HomeScreen.green,
                                    ),
                                  ),
                                ),
                                const Icon(
                                  Icons.keyboard_arrow_down,
                                  color: HomeScreen.green,
                                ),
                              ],
                            ),
                          ],
                        ),
                      );
                    }),
                  ),
                  // Notification with red dot
                  GestureDetector(
                    onTap: () {},
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(9),
                          decoration: const BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.notifications_none_rounded,
                            color: Colors.black87,
                            size: 24,
                          ),
                        ),
                        Positioned(
                          right: 2,
                          top: 2,
                          child: Container(
                            width: 10,
                            height: 10,
                            decoration: BoxDecoration(
                              color: Colors.red,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: Colors.white,
                                width: 1.5,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),


              Row(
                children: [
                  // Search Box
                  Expanded(
                    child: GestureDetector(
                      onTap: () {
                        Get.to(() => const SearchScreen());
                      },
                      child: Container(
                        height: 44,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(30),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.06),
                              blurRadius: 20,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: const Row(
                          children: [
                            SizedBox(width: 14),
                            Icon(
                              Icons.search,
                              color: HomeScreen.green,
                              size: 20,
                            ),
                            SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                'Search fruits, vegetables...',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(width: 8),

                  // // Separate Filter Button
                  // Material(
                  //   color: Colors.white,
                  //   borderRadius: BorderRadius.circular(30),
                  //   child: IconButton(
                  //     onPressed: () {
                  //       _showProductFilters(controller);
                  //     },
                  //     icon: const Icon(
                  //       Icons.tune,
                  //       color: HomeScreen.green,
                  //       size: 22,
                  //     ),
                  //     tooltip: 'Filter & Sort',
                  //   ),
                  // ),

                  Material(
                    color: Colors.white,
                    shape: const CircleBorder(),
                    child: SizedBox(
                      width: 39,
                      height: 39,
                      child: IconButton(
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                        onPressed: () {
                          Get.toNamed(
                            AppRoutes.products,
                            arguments: {'openFilter': true},
                          );
                        },
                        icon: const Icon(
                          Icons.tune,
                          color: HomeScreen.green,
                          size: 18,
                        ),
                        tooltip: 'Filter & Sort',
                      ),
                    ),
                  ),
                ],
              )
            ],
          ),
        ),
      ),
    );
  }

  // ---------------- ALL PRODUCTS ----------------

  void _openAllProducts() {
    Get.toNamed(AppRoutes.products);
  }

  // ---------------- TOP PICKS (GRID) ----------------

  // In-stock products me se sabse zyada discount wale
  List<dynamic> _topPicks(HomeController controller) {
    double discountOf(dynamic item) =>
        double.tryParse(item['discount']?.toString() ?? '') ?? 0;

    final list = controller.allProducts.where((item) {
      final stock = int.tryParse(item['stock']?.toString() ?? '') ?? 0;
      return stock > 0;
    }).toList();

    list.sort((a, b) => discountOf(b).compareTo(discountOf(a)));

    return list.take(_topPicksLimit).toList();
  }

  Widget _buildTopPicksGrid(List<dynamic> picks) {
    return LayoutBuilder(
      builder: (context, constraints) {
        const spacing = 12.0;
        final width = constraints.maxWidth;
        final cols = width >= 900 ? 4 : (width >= 600 ? 3 : 2);
        final itemWidth = (width - spacing * (cols - 1)) / cols;

        final infoHeight = ProductCard.infoHeightFor(context);
        final imageHeight = itemWidth * 0.85;

        return GridView.builder(
          shrinkWrap: true,
          padding: EdgeInsets.zero,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: picks.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: cols,
            crossAxisSpacing: spacing,
            mainAxisSpacing: 16,
            mainAxisExtent: imageHeight + infoHeight,
          ),
          itemBuilder: (context, index) {
            final product = Map<String, dynamic>.from(picks[index] as Map);

            return ProductCard(
              key: ValueKey('top_${product['id']}'),
              product: product,
              infoHeight: infoHeight,
            );
          },
        );
      },
    );
  }

  // ---------------- RECENTLY VIEWED SECTION ----------------

  Widget _buildRecentlyViewedSection(HomeController controller) {
    // Koi product nahi dekha (ya Clear all kar diya) -> section poora hide
    if (controller.recentlyViewed.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Heading + Clear all
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Recently Viewed',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            TextButton(
              onPressed: controller.clearRecentlyViewed,
              child: const Text(
                'Clear all',
                style: TextStyle(color: HomeScreen.green),
              ),
            ),
          ],
        ),
        const SizedBox(height: 1),
        _buildRecentlyViewedList(controller),
      ],
    );
  }

  // ---------------- RECENTLY VIEWED ----------------

  Widget _buildRecentlyViewedList(HomeController controller) {
    const cardWidth = 160.0;
    final infoHeight = ProductCard.infoHeightFor(context);
    final imageHeight = cardWidth * 0.85;

    return SizedBox(
      height: imageHeight + infoHeight,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: controller.recentlyViewed.length,
        separatorBuilder: (_, __) => const SizedBox(width: 12),
        itemBuilder: (context, index) {
          final product =
          Map<String, dynamic>.from(controller.recentlyViewed[index]);

          return SizedBox(
            width: cardWidth,
            child: ProductCard(
              key: ValueKey(product['id']),
              product: product,
              infoHeight: infoHeight,
            ),
          );
        },
      ),
    );
  }
}

// ---------------- SHIMMERS ----------------
class ImageShimmer extends StatelessWidget {
  final double width;
  final double height;
  final double borderRadius;

  const ImageShimmer({
    super.key,
    required this.width,
    required this.height,
    this.borderRadius = 8,
  });

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: const Color(0xFFE8E8E8),
      highlightColor: Colors.white,
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(borderRadius),
        ),
      ),
    );
  }
}


class CategoryListShimmer extends StatelessWidget {
  const CategoryListShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 110,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: 5,
        separatorBuilder: (_, __) => const SizedBox(width: 13),
        itemBuilder: (context, index) {
          return const SizedBox(
            width: 69,
            child: Column(
              children: [
                ImageShimmer(width: 66, height: 66, borderRadius: 50),
                SizedBox(height: 8),
                ImageShimmer(width: 55, height: 10),
              ],
            ),
          );
        },
      ),
    );
  }
}

class HomeLoadingView extends StatelessWidget {
  const HomeLoadingView({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(16),
      children: const [
        ImageShimmer(width: double.infinity, height: 165, borderRadius: 20),
        SizedBox(height: 24),
        ImageShimmer(width: 140, height: 22),
        SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: ImageShimmer(
                width: double.infinity,
                height: 66,
                borderRadius: 50,
              ),
            ),
            SizedBox(width: 16),
            Expanded(
              child: ImageShimmer(
                width: double.infinity,
                height: 66,
                borderRadius: 50,
              ),
            ),
            SizedBox(width: 16),
            Expanded(
              child: ImageShimmer(
                width: double.infinity,
                height: 66,
                borderRadius: 50,
              ),
            ),
          ],
        ),
        SizedBox(height: 28),
        ImageShimmer(width: 170, height: 22),
        SizedBox(height: 16),
        ProductGridShimmer(),
      ],
    );
  }
}

class ProductGridShimmer extends StatelessWidget {
  const ProductGridShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      shrinkWrap: true,
      padding: EdgeInsets.zero,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: 4,
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 230,
        crossAxisSpacing: 12,
        mainAxisSpacing: 16,
        mainAxisExtent: 250,
      ),
      itemBuilder: (context, index) {
        return Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
          ),
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: ImageShimmer(
                  width: double.infinity,
                  height: double.infinity,
                  borderRadius: 12,
                ),
              ),
              SizedBox(height: 10),
              ImageShimmer(width: 110, height: 12),
              SizedBox(height: 12),
              ImageShimmer(width: 65, height: 14),
            ],
          ),
        );
      },
    );
  }
}