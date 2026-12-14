import 'package:dio/dio.dart';

import '../../core/network/api_exception.dart';
import '../models/category_model.dart';

class CategoryService {
  CategoryService(this._dio);
  final Dio _dio;

  Future<List<CategoryModel>> getCategories() => guard(() async {
        final res = await _dio.get('/categories');
        final list = res.data['data'] as List;
        return list.map((e) => CategoryModel.fromJson(e as Map<String, dynamic>)).toList();
      });
}
