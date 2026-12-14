import 'package:dio/dio.dart';
import 'package:image_picker/image_picker.dart';

import '../../core/network/api_exception.dart';
import '../models/food_model.dart';

class FoodService {
  FoodService(this._dio);
  final Dio _dio;

  Future<List<FoodModel>> getFoods({String q = '', String cat = 'Semua'}) =>
      guard(() async {
        final response = await _dio.get(
          '/foods',
          queryParameters: {
            if (q.trim().isNotEmpty) 'q': q.trim(),
            if (cat != 'Semua') 'category': cat,
          },
        );
        final foods = response.data['data'] as List;
        return foods
            .map(
              (food) => FoodModel.fromJson(
                food as Map<String, dynamic>,
                apiBaseUrl: response.requestOptions.baseUrl,
              ),
            )
            .toList();
      });

  Future<void> createFood(FoodModel food, {XFile? image}) => guard(() async {
    await _dio.post(
      '/foods',
      data: image == null
          ? _payload(food)
          : await _multipartPayload(_payload(food), image),
    );
  });

  Future<void> updateFood(FoodModel food, {XFile? image, int? previousStock}) =>
      guard(() async {
        final payload = _payload(food);
        if (previousStock == food.stock) {
          payload.remove('stock');
        } else if (previousStock != null) {
          payload['expected_stock'] = previousStock;
        }
        if (image == null) {
          await _dio.put('/foods/${food.id}', data: payload);
          return;
        }

        final data = await _multipartPayload(payload, image);
        data.fields.add(const MapEntry('_method', 'PUT'));
        await _dio.post('/foods/${food.id}', data: data);
      });

  Future<void> deleteFood(int id) => guard(() async {
    await _dio.delete('/foods/$id');
  });

  Map<String, dynamic> _payload(FoodModel food) => {
    'name': food.name,
    'description': food.description,
    'category': food.category,
    'normal_price': food.normalPrice,
    'discount_price': food.discountPrice,
    'stock': food.stock,
    'location': food.location,
    'pickup_start': food.pickupStart,
    'pickup_end': food.pickupEnd,
    'allergen': food.allergen,
    'emoji': food.emoji,
  };

  Future<FormData> _multipartPayload(
    Map<String, dynamic> payload,
    XFile image,
  ) async => FormData.fromMap({
    ...payload,
    'image': MultipartFile.fromBytes(
      await image.readAsBytes(),
      filename: image.name,
    ),
  });
}
