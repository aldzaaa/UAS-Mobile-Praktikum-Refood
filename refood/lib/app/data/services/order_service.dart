import 'package:dio/dio.dart';

import '../../core/network/api_exception.dart';
import '../models/food_model.dart';
import '../models/order_model.dart';

class OrderService {
  OrderService(this._dio);

  final Dio _dio;

  Future<List<OrderModel>> getOrders() => guard(() async {
    final response = await _dio.get('/orders');
    final orders = response.data['data'] as List;
    return orders
        .map((order) => OrderModel.fromJson(order as Map<String, dynamic>))
        .toList();
  });

  Future<void> createOrder(FoodModel food, int quantity) => guard(() async {
    await _dio.post(
      '/orders',
      data: {
        'food_id': food.id,
        'quantity': quantity,
        'unit_price': food.discountPrice,
      },
    );
  });

  Future<void> updateStatus(int id, String status) => guard(() async {
    await _dio.patch('/orders/$id/status', data: {'status': status});
  });
}
