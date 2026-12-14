import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/services/auth_service.dart';
import '../data/services/category_service.dart';
import '../data/services/food_service.dart';
import '../data/services/order_service.dart';
import '../modules/auth/auth_controller.dart';
import '../modules/category/category_controller.dart';
import '../modules/food/food_controller.dart';
import '../modules/order/order_controller.dart';
import 'network/api_client.dart';
import 'storage/token_storage.dart';

/// Mendaftarkan semua dependency global sebelum runApp().
Future<void> initDependencies() async {
  final prefs = await SharedPreferences.getInstance();

  final tokens = Get.put(TokenStorage(prefs), permanent: true);
  final client = Get.put(
    ApiClient(
      tokens,
      prefs,
      onUnauthorized: () => Get.find<AuthController>().handleUnauthorized(),
    ),
    permanent: true,
  );

  Get.put(AuthService(client.dio), permanent: true);
  Get.put(CategoryService(client.dio), permanent: true);
  Get.put(FoodService(client.dio), permanent: true);
  Get.put(OrderService(client.dio), permanent: true);

  Get.put(AuthController(Get.find<AuthService>(), tokens), permanent: true);
  Get.put(CategoryController(), permanent: true);
  Get.put(FoodController(Get.find<FoodService>()), permanent: true);
  Get.put(OrderController(Get.find<OrderService>()), permanent: true);
}
