import 'package:image_picker/image_picker.dart';
import 'package:get/get.dart';

import '../../core/utils/ui_utils.dart';
import '../../data/models/food_model.dart';
import '../../data/services/food_service.dart';

class FoodController extends GetxController {
  FoodController(this._service);

  final FoodService _service;
  final foods = <FoodModel>[].obs;
  final loading = false.obs;
  final error = ''.obs;
  final cat = 'Semua'.obs;
  String q = '';
  int _request = 0;

  void reset() {
    _request++;
    q = '';
    cat.value = 'Semua';
    foods.clear();
    loading.value = false;
    error.value = '';
  }

  Future<void> fetch() async {
    final request = ++_request;
    loading.value = true;
    error.value = '';
    try {
      final result = await _service.getFoods(q: q, cat: cat.value);
      if (request == _request) foods.assignAll(result);
    } catch (e) {
      if (request == _request) error.value = errorMessage(e);
    } finally {
      if (request == _request) loading.value = false;
    }
  }

  void search(String v) {
    q = v;
    fetch();
  }

  void setCat(String c) {
    cat.value = c;
    fetch();
  }

  Future<bool> save(FoodModel f, {XFile? image, int? previousStock}) async {
    try {
      f.id == 0
          ? await _service.createFood(f, image: image)
          : await _service.updateFood(
              f,
              image: image,
              previousStock: previousStock,
            );
      await fetch();
      toast('Produk disimpan');
      return true;
    } catch (e) {
      toast(errorMessage(e), err: true);
      return false;
    }
  }

  Future<void> remove(int id) async {
    try {
      await _service.deleteFood(id);
      await fetch();
      toast('Produk dihapus');
    } catch (e) {
      toast(errorMessage(e), err: true);
    }
  }
}
