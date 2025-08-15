import 'package:hive_flutter/hive_flutter.dart';
import 'package:vesatogo_pos/data/models/customer.dart';
import 'package:vesatogo_pos/data/models/order.dart';
import 'package:vesatogo_pos/data/models/product.dart';

class LocalDb {
  static late Box<Product> products;
  static late Box<Customer> customers;
  static late Box<OrderModel> orders;

  static Future<void> init() async {
    products = await Hive.openBox<Product>('products');
    customers = await Hive.openBox<Customer>('customers');
    orders = await Hive.openBox<OrderModel>('orders');
  }
}
