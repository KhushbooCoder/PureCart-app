import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

import 'routes/app_pages.dart';
import 'routes/app_routes.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await GetStorage.init();
  runApp(const PureCartApp());
}

class PureCartApp extends StatelessWidget {
  const PureCartApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'PureCart',
      builder: (context, child) {
        return LayoutBuilder(
          builder: (context, constraints) {
            final screenWidth = constraints.maxWidth;
            final maxAppWidth = screenWidth >= 1200
                ? 1100.0
                : screenWidth >= 700
                ? 900.0
                : double.infinity;

            return ColoredBox(
              color: const Color(0xFFF7F8F5),
              child: Center(
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: maxAppWidth),
                  child: child ?? const SizedBox.shrink(),
                ),
              ),
            );
          },
        );
      },
      initialRoute: AppRoutes.splash,
      getPages: AppPages.pages,
    );
  }
}
