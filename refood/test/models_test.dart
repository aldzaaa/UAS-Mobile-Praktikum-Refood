import 'package:flutter_test/flutter_test.dart';
import 'package:refood/app/core/constants/api_constants.dart';
import 'package:refood/app/data/models/category_model.dart';
import 'package:refood/app/data/models/food_model.dart';
import 'package:refood/app/data/models/user_model.dart';

void main() {
  test('UserModel fromJson/toJson + role', () {
    final json = {
      'id': 1,
      'name': 'Toko Roti Sinar',
      'email': 'seller@refood.com',
      'phone': '0812',
      'role': 'seller',
    };
    final u = UserModel.fromJson(json);
    expect(u.isSeller, isTrue);
    expect(u.toJson(), json);
  });

  test('CategoryModel fromJson/toJson', () {
    final json = {'id': 2, 'name': 'Makanan Berat'};
    expect(CategoryModel.fromJson(json).toJson(), json);
  });

  test('FoodModel resolves public storage paths against the API host', () {
    final food = FoodModel(
      sellerId: 1,
      sellerName: 'Toko Uji',
      name: 'Roti',
      category: 'Roti',
      normalPrice: 10000,
      discountPrice: 7000,
      stock: 2,
      location: 'Jl. Uji',
      pickupStart: '16.00',
      pickupEnd: '20.00',
      image: '/storage/foods/roti.jpg',
    );

    final uri = Uri.parse(food.imageUrl!);
    expect(uri.path, '/storage/foods/roti.jpg');
    expect(uri.host, Uri.parse(ApiConstants.baseUrl).host);

    final onLan = FoodModel.fromJson(
      food.toJson(),
      apiBaseUrl: 'http://192.168.1.10:8000/api',
    );
    expect(onLan.imageUrl, 'http://192.168.1.10:8000/storage/foods/roti.jpg');
  });
}
