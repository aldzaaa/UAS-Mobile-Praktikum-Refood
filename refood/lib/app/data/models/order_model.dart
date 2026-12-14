import '../../core/utils/json_utils.dart';

class OrderModel {
  final int id, customerId, sellerId, quantity, total;
  final int? foodId;
  final String foodName, customerName, code, status;
  OrderModel({
    required this.id,
    required this.foodId,
    required this.customerId,
    required this.sellerId,
    required this.quantity,
    required this.total,
    required this.foodName,
    required this.customerName,
    required this.code,
    required this.status,
  });
  factory OrderModel.fromJson(Map<String, dynamic> j) => OrderModel(
    id: toInt(j['id']),
    foodId: j['food_id'] == null ? null : toInt(j['food_id']),
    customerId: toInt(j['customer_id']),
    sellerId: toInt(j['seller_id']),
    quantity: toInt(j['quantity']),
    total: toInt(j['total']),
    foodName: j['food_name'],
    customerName: j['customer_name'],
    code: j['code'],
    status: j['status'],
  );
  Map<String, dynamic> toJson() => {
    'id': id,
    'food_id': foodId,
    'customer_id': customerId,
    'seller_id': sellerId,
    'quantity': quantity,
    'total': total,
    'food_name': foodName,
    'customer_name': customerName,
    'code': code,
    'status': status,
  };
}
