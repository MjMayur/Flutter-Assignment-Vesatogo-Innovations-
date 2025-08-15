import 'package:hive/hive.dart';
// Removed part 'order.g.dart'; because we are using manual adapters

@HiveType(typeId: 1)
enum OrderStatus {
  @HiveField(0)
  pending,
  @HiveField(1)
  preparing,
  @HiveField(2)
  completed,
}

@HiveType(typeId: 2)
class OrderItem {
  @HiveField(0)
  final String name;
  @HiveField(1)
  final int qty;
  @HiveField(2)
  final double price;

  const OrderItem(
      {required this.name,
      required this.qty,
      required this.price,
      required String productId});

  double get lineTotal => qty * price;
}

@HiveType(typeId: 3)
class OrderModel {
  @HiveField(0)
  final String id;
  @HiveField(1)
  final String customerName;
  @HiveField(2)
  final OrderStatus status;
  @HiveField(3)
  final double total;
  @HiveField(4)
  final DateTime createdAt;
  @HiveField(5)
  final List<OrderItem> items;

  const OrderModel({
    required this.id,
    required this.customerName,
    required this.status,
    required this.total,
    required this.createdAt,
    required this.items,
  });

  OrderModel copyWith({
    String? id,
    String? customerName,
    OrderStatus? status,
    double? total,
    DateTime? createdAt,
    List<OrderItem>? items,
  }) {
    return OrderModel(
      id: id ?? this.id,
      customerName: customerName ?? this.customerName,
      status: status ?? this.status,
      total: total ?? this.total,
      createdAt: createdAt ?? this.createdAt,
      items: items ?? this.items,
    );
  }
}

// ===== Manual Hive Adapters (no codegen) =====
class OrderStatusAdapter extends TypeAdapter<OrderStatus> {
  @override
  final int typeId = 1;
  @override
  OrderStatus read(BinaryReader reader) {
    final idx = reader.readByte();
    switch (idx) {
      case 0:
        return OrderStatus.pending;
      case 1:
        return OrderStatus.preparing;
      case 2:
        return OrderStatus.completed;
      default:
        return OrderStatus.pending;
    }
  }

  @override
  void write(BinaryWriter writer, OrderStatus obj) {
    switch (obj) {
      case OrderStatus.pending:
        writer.writeByte(0);
        break;
      case OrderStatus.preparing:
        writer.writeByte(1);
        break;
      case OrderStatus.completed:
        writer.writeByte(2);
        break;
    }
  }
}

class OrderItemAdapter extends TypeAdapter<OrderItem> {
  @override
  final int typeId = 2;
  @override
  OrderItem read(BinaryReader reader) {
    return OrderItem(
      name: reader.readString(),
      qty: reader.readInt(),
      price: reader.readDouble(),
      productId: '',
    );
  }

  @override
  void write(BinaryWriter writer, OrderItem obj) {
    writer.writeString(obj.name);
    writer.writeInt(obj.qty);
    writer.writeDouble(obj.price);
  }
}

class OrderModelAdapter extends TypeAdapter<OrderModel> {
  @override
  final int typeId = 3;
  @override
  OrderModel read(BinaryReader reader) {
    return OrderModel(
      id: reader.readString(),
      customerName: reader.readString(),
      status: reader.read() as OrderStatus,
      total: reader.readDouble(),
      createdAt: DateTime.fromMillisecondsSinceEpoch(reader.readInt()),
      items: (reader.readList() as List).cast<OrderItem>(),
    );
  }

  @override
  void write(BinaryWriter writer, OrderModel obj) {
    writer
      ..writeString(obj.id)
      ..writeString(obj.customerName)
      ..write(obj.status)
      ..writeDouble(obj.total)
      ..writeInt(obj.createdAt.millisecondsSinceEpoch)
      ..writeList(obj.items);
  }
}
