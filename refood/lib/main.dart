import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'app/core/di.dart';
import 'app/routes/app_pages.dart';
import 'app/routes/app_routes.dart';
import 'app/shared/widgets.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initDependencies();
  runApp(const ReFoodApp());
}

class ReFoodApp extends StatelessWidget {
  const ReFoodApp({super.key});

  @override
  Widget build(BuildContext context) => GetMaterialApp(
        title: 'ReFood',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorSchemeSeed: green,
          scaffoldBackgroundColor: const Color(0xFFF7F8F2),
          useMaterial3: true,
          inputDecorationTheme: InputDecorationTheme(
              filled: true, fillColor: Colors.white, border: OutlineInputBorder(borderRadius: BorderRadius.circular(12))),
          filledButtonTheme: FilledButtonThemeData(
              style: FilledButton.styleFrom(
                  backgroundColor: green,
                  minimumSize: const Size.fromHeight(50),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)))),
        ),
        initialRoute: AppRoutes.splash,
        getPages: AppPages.routes,
      );
}
