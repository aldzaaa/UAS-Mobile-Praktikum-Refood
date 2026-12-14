class CategoryModel {
  final int id;
  final String name;

  CategoryModel({required this.id, required this.name});

  factory CategoryModel.fromJson(Map<String, dynamic> j) =>
      CategoryModel(id: (j['id'] as num).toInt(), name: j['name'] as String);

  Map<String, dynamic> toJson() => {'id': id, 'name': name};
}
