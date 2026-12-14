import 'package:get/get.dart';

import '../modules/auth/login_page.dart';
import '../modules/auth/register_page.dart';
import '../modules/auth/splash_page.dart';
import '../modules/customer/customer_pages.dart';
import '../modules/seller/seller_pages.dart';
import 'app_routes.dart';

abstract class AppPages {
  static final routes = <GetPage>[
    GetPage(name: AppRoutes.splash, page: () => const SplashPage()),
    GetPage(
      name: AppRoutes.login,
      page: () => const LoginPage(),
      binding: BindingsBuilder(() => Get.lazyPut(() => LoginController())),
    ),
    GetPage(
      name: AppRoutes.register,
      page: () => const RegisterPage(),
      binding: BindingsBuilder(() => Get.lazyPut(() => RegisterController())),
    ),
    GetPage(name: AppRoutes.customer, page: () => const CustomerShell()),
    GetPage(name: AppRoutes.seller, page: () => const SellerShell()),
  ];
}
