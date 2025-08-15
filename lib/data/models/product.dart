import 'package:hive/hive.dart';

// part 'product.g.dart';

@HiveType(typeId: 1)
enum ProductCategory {
  @HiveField(0)
  beverage,
  @HiveField(1)
  snack,
}

@HiveType(typeId: 2)
class Product {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String name;

  @HiveField(2)
  final double price;

  @HiveField(3)
  final ProductCategory category;

  @HiveField(4)
  final int stock;

  Product({
    required this.id,
    required this.name,
    required this.price,
    required this.category,
    required this.stock,
  });
}
