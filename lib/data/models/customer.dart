import 'package:hive/hive.dart';

// part 'customer.g.dart';

@HiveType(typeId: 1)
class Customer extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String name;

  @HiveField(2)
  final String phone;

  @HiveField(3)
  final String email;

  Customer({
    required this.id,
    required this.name,
    required this.phone,
    required this.email,
  });
}
