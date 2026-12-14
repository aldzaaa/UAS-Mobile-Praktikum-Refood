import '../../core/constants/api_constants.dart';
import '../../core/utils/json_utils.dart';

class FoodModel {
  final int id, sellerId, normalPrice, discountPrice, stock;
  final String sellerName,
      name,
      description,
      category,
      location,
      pickupStart,
      pickupEnd,
      allergen,
      emoji;
  final String? image;
  final String? _apiBaseUrl;
  FoodModel({
    this.id = 0,
    required this.sellerId,
    required this.sellerName,
    required this.name,
    this.description = '',
    required this.category,
    required this.normalPrice,
    required this.discountPrice,
    required this.stock,
    required this.location,
    required this.pickupStart,
    required this.pickupEnd,
    this.allergen = '',
    this.emoji = '🍽️',
    this.image,
    String? apiBaseUrl,
  }) : _apiBaseUrl = apiBaseUrl;
  int get discountPercent =>
      normalPrice == 0 ? 0 : (100 - discountPrice * 100 / normalPrice).round();
  String? get imageUrl {
    final path = image?.trim();
    if (path == null || path.isEmpty) return null;
    final uri = Uri.tryParse(path);
    if (uri?.hasScheme == true) return path;
    final storagePath = path.startsWith('/storage/')
        ? path
        : '/storage/${path.startsWith('/') ? path.substring(1) : path}';
    return Uri.parse(
      _apiBaseUrl ?? ApiConstants.baseUrl,
    ).resolve(storagePath).toString();
  }

  factory FoodModel.fromJson(Map<String, dynamic> j, {String? apiBaseUrl}) =>
      FoodModel(
        id: toInt(j['id']),
        sellerId: toInt(j['seller_id']),
        sellerName: j['seller_name'],
        name: j['name'],
        description: j['description'] ?? '',
        category: j['category'],
        normalPrice: toInt(j['normal_price']),
        discountPrice: toInt(j['discount_price']),
        stock: toInt(j['stock']),
        location: j['location'],
        pickupStart: j['pickup_start'],
        pickupEnd: j['pickup_end'],
        allergen: j['allergen'] ?? '',
        emoji: j['emoji'] ?? '🍽️',
        image: j['image'] as String?,
        apiBaseUrl: apiBaseUrl,
      );
  Map<String, dynamic> toJson() => {
    'id': id,
    'seller_id': sellerId,
    'seller_name': sellerName,
    'name': name,
    'description': description,
    'category': category,
    'normal_price': normalPrice,
    'discount_price': discountPrice,
    'stock': stock,
    'location': location,
    'pickup_start': pickupStart,
    'pickup_end': pickupEnd,
    'allergen': allergen,
    'emoji': emoji,
    'image': image,
  };
}
