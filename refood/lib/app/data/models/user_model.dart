class UserModel {
  static const roleSeller = 'seller';
  static const roleCustomer = 'customer';

  final int id;
  final String name, email, phone, role;

  UserModel({required this.id, required this.name, required this.email, required this.phone, required this.role});

  bool get isSeller => role == roleSeller;

  factory UserModel.fromJson(Map<String, dynamic> j) => UserModel(
        id: (j['id'] as num).toInt(),
        name: j['name'] as String,
        email: j['email'] as String,
        phone: (j['phone'] ?? '').toString(),
        role: (j['role'] ?? roleCustomer).toString(),
      );

  Map<String, dynamic> toJson() => {'id': id, 'name': name, 'email': email, 'phone': phone, 'role': role};
}
