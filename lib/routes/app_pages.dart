//
//
//
//
// import 'package:get/get.dart';
//
// import '../controllers/address_controller.dart';
// import '../controllers/auth_controller.dart';
// import '../controllers/cart_controller.dart';
// import '../controllers/categories_controller.dart';
// import '../controllers/category_products_controller.dart';
// import '../controllers/profile_controller.dart';
//
// import '../views/MainNavigationScreen.dart';
// import '../views/add_edit_address_screen.dart';
// import '../views/address_screen.dart';
// import '../views/auth_screen/login_screen.dart';
// import '../views/auth_screen/register_screen.dart';
// import '../views/categories_screen.dart';
// import '../views/category_products_screen.dart';
// import '../views/checkout_screen.dart';
// import '../views/home_screen.dart';
// import '../views/order_success_screen.dart';
// import '../views/splash_screen.dart';
//
// import 'app_routes.dart';
//
// class AppPages {
//   AppPages._();
//
//   static final List<GetPage> pages = [
//     // Splash
//     GetPage(
//       name: AppRoutes.splash,
//       page: () => const SplashScreen(),
//     ),
//
//     // Login
//     GetPage(
//       name: AppRoutes.login,
//       page: () => const LoginScreen(),
//       binding: BindingsBuilder(() {
//         Get.lazyPut<AuthController>(() => AuthController());
//       }),
//     ),
//
//     // Register
//     GetPage(
//       name: AppRoutes.register,
//       page: () => const RegisterScreen(),
//       binding: BindingsBuilder(() {
//         Get.lazyPut<AuthController>(() => AuthController());
//       }),
//     ),
//
//     // Home
//     GetPage(
//       name: AppRoutes.home,
//       page: () => const MainNavigationScreen(),
//       binding: BindingsBuilder(() {
//         Get.lazyPut<ProfileController>(
//               () => ProfileController(),
//         );
//
//         Get.lazyPut<CartController>(
//               () => CartController(),
//         );
//
//         Get.lazyPut<AddressController>(
//               () => AddressController(),
//         );
//       }),
//     ),
//
//     // Categories
//     GetPage(
//       name: AppRoutes.categories,
//       page: () => CategoryScreen(),
//       binding: BindingsBuilder(() {
//         Get.lazyPut<CategoriesController>(
//               () => CategoriesController(),
//         );
//       }),
//     ),
//
//     // Category Products
//     GetPage(
//       name: AppRoutes.categoryProducts,
//       page: () {
//         final args = Get.arguments as Map<String, dynamic>;
//
//         return CategoryProductsScreen(
//           categoryId: args['categoryId'] as int,
//           categoryName: args['categoryName'].toString(),
//         );
//       },
//     ),
//
//     // Address List
//     GetPage(
//       name: AppRoutes.addresses,
//       page: () => AddressScreen(),
//       binding: BindingsBuilder(() {
//         Get.lazyPut<AddressController>(
//               () => AddressController(),
//         );
//       }),
//     ),
//
//     // Add / Edit Address
//     GetPage(
//       name: AppRoutes.addEditAddress,
//       page: () {
//         final args = Get.arguments;
//
//         return AddEditAddressScreen(
//           address: args is Map<String, dynamic> ? args : null,
//         );
//       },
//       binding: BindingsBuilder(() {
//         if (!Get.isRegistered<AddressController>()) {
//           Get.lazyPut<AddressController>(
//                 () => AddressController(),
//           );
//         }
//       }),
//     ),
//
//     // Existing Cart Checkout
//     GetPage(
//       name: AppRoutes.checkout,
//       page: () => CheckoutScreen(),
//     ),
//
//     // Order Success
//     GetPage(
//       name: AppRoutes.orderSuccess,
//       page: () => const OrderSuccessScreen(),
//     ),
//     GetPage(
//       name: AppRoutes.addEditAddress,
//       page: () {
//         final args = Get.arguments;
//
//         return AddEditAddressScreen(
//           address: args is Map<String, dynamic> ? args : null,
//         );
//       },
//     ),
//   ];
// }







import 'package:get/get.dart';

import '../controllers/address_controller.dart';
import '../controllers/auth_controller.dart';
import '../controllers/cart_controller.dart';
import '../controllers/categories_controller.dart';
import '../controllers/category_products_controller.dart';
import '../controllers/profile_controller.dart';

import '../views/MainNavigationScreen.dart';
import '../views/add_edit_address_screen.dart';
import '../views/address_screen.dart';
import '../views/auth_screen/login_screen.dart';
import '../views/auth_screen/register_screen.dart';
import '../views/categories_screen.dart';
import '../views/category_products_screen.dart';
import '../views/checkout_screen.dart';
import '../views/home_screen.dart';
import '../views/order_success_screen.dart';
import '../views/product_screen.dart';
//import '../views/products_screen.dart';
import '../views/splash_screen.dart';

import 'app_routes.dart';

class AppPages {
  AppPages._();

  static final List<GetPage> pages = [
    // Splash
    GetPage(
      name: AppRoutes.splash,
      page: () => const SplashScreen(),
    ),

    // Login
    GetPage(
      name: AppRoutes.login,
      page: () => const LoginScreen(),
      binding: BindingsBuilder(() {
        Get.lazyPut<AuthController>(() => AuthController());
      }),
    ),

    // Register
    GetPage(
      name: AppRoutes.register,
      page: () => const RegisterScreen(),
      binding: BindingsBuilder(() {
        Get.lazyPut<AuthController>(() => AuthController());
      }),
    ),

    // Home
    GetPage(
      name: AppRoutes.home,
      page: () => const MainNavigationScreen(),
      binding: BindingsBuilder(() {
        Get.lazyPut<ProfileController>(
              () => ProfileController(),
        );

        Get.lazyPut<CartController>(
              () => CartController(),
        );

        Get.lazyPut<AddressController>(
              () => AddressController(),
        );
      }),
    ),

    // Categories
    GetPage(
      name: AppRoutes.categories,
      page: () => CategoryScreen(),
      binding: BindingsBuilder(() {
        Get.lazyPut<CategoriesController>(
              () => CategoriesController(),
        );
      }),
    ),

    // Category Products
    GetPage(
      name: AppRoutes.categoryProducts,
      page: () {
        final args = Get.arguments as Map<String, dynamic>;

        return CategoryProductsScreen(
          categoryId: args['categoryId'] as int,
          categoryName: args['categoryName'].toString(),
        );
      },
    ),

    // All Products
    GetPage(
      name: AppRoutes.products,
      page: () {
        final args = Get.arguments;

        return ProductsScreen(
          openFilterOnStart: args is Map && args['openFilter'] == true,
        );
      },
    ),

    // Address List
    GetPage(
      name: AppRoutes.addresses,
      page: () => AddressScreen(),
      binding: BindingsBuilder(() {
        Get.lazyPut<AddressController>(
              () => AddressController(),
        );
      }),
    ),

    // Add / Edit Address
    GetPage(
      name: AppRoutes.addEditAddress,
      page: () {
        final args = Get.arguments;

        return AddEditAddressScreen(
          address: args is Map<String, dynamic> ? args : null,
        );
      },
      binding: BindingsBuilder(() {
        if (!Get.isRegistered<AddressController>()) {
          Get.lazyPut<AddressController>(
                () => AddressController(),
          );
        }
      }),
    ),

    // Existing Cart Checkout
    GetPage(
      name: AppRoutes.checkout,
      page: () => CheckoutScreen(),
    ),

    // Order Success
    GetPage(
      name: AppRoutes.orderSuccess,
      page: () => const OrderSuccessScreen(),
    ),
    GetPage(
      name: AppRoutes.addEditAddress,
      page: () {
        final args = Get.arguments;

        return AddEditAddressScreen(
          address: args is Map<String, dynamic> ? args : null,
        );
      },
    ),
  ];
}
