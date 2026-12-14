import 'package:get/get.dart';

import '../../data/models/category_model.dart';
import '../../data/services/category_service.dart';

class CategoryController extends GetxController {
  /// Dipakai bila API belum bisa dijangkau, supaya filter di Home tetap tampil.
  static const defaults = ['Roti', 'Makanan Berat', 'Minuman', 'Camilan'];

  final categories = <CategoryModel>[].obs;

  List<String> get names => categories.isEmpty ? defaults : categories.map((c) => c.name).toList();

  Future<void> fetch() async {
    try {
      categories.assignAll(await Get.find<CategoryService>().getCategories());
    } catch (_) {
      // Abaikan: pakai [defaults].
    }
  }
}
