import 'package:get/get.dart';

import '../../core/utils/ui_utils.dart';
import '../../data/models/food_model.dart';
import '../../data/models/order_model.dart';
import '../../data/services/order_service.dart';
import '../food/food_controller.dart';

class OrderController extends GetxController {
  OrderController(this._service);

  final OrderService _service;
  final orders = <OrderModel>[].obs;
  final loading = false.obs;
  final updating = <int>{}.obs;
  final error = ''.obs;
  int _request = 0;
  int _session = 0;

  void reset() {
    _request++;
    _session++;
    orders.clear();
    updating.clear();
    error.value = '';
    loading.value = false;
  }

  Future<void> fetch() async {
    final request = ++_request;
    loading.value = true;
    error.value = '';
    try {
      final result = await _service.getOrders();
      if (request == _request) orders.assignAll(result);
    } catch (e) {
      if (request == _request) error.value = errorMessage(e);
    } finally {
      if (request == _request) loading.value = false;
    }
  }

  Future<bool> create(FoodModel food, int quantity) async {
    final session = _session;
    try {
      await _service.createOrder(food, quantity);
    } catch (e) {
      if (session == _session) {
        await Get.find<FoodController>().fetch();
        if (session == _session) toast(errorMessage(e), err: true);
      }
      return false;
    }

    if (session != _session) return false;
    await _refresh();
    if (session != _session) return false;
    toast('Pesanan dibuat');
    return true;
  }

  Future<void> setStatus(OrderModel order, String status) async {
    if (!updating.add(order.id)) return;
    final session = _session;
    try {
      await _service.updateStatus(order.id, status);
      if (session == _session) await _refresh();
    } catch (e) {
      if (session == _session) toast(errorMessage(e), err: true);
    } finally {
      if (session == _session) updating.remove(order.id);
    }
  }

  Future<void> _refresh() async {
    await Future.wait([fetch(), Get.find<FoodController>().fetch()]);
  }
}
