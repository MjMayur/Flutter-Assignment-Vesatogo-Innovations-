import 'package:flutter/foundation.dart';
import 'package:hive/hive.dart';
import 'package:vesatogo_pos/data/datasources/local_db.dart';
import 'package:vesatogo_pos/data/models/order.dart';

class OrderQuery {
  final String search;
  final OrderStatus? status;
  final DateTime? from;
  final DateTime? to;
  const OrderQuery({this.search = '', this.status, this.from, this.to});

  OrderQuery copyWith({String? search, OrderStatus? status, DateTime? from, DateTime? to}) {
    return OrderQuery(
      search: search ?? this.search,
      status: status,
      from: from,
      to: to,
    );
  }
}

class PagedOrders {
  final List<OrderModel> data;
  final bool hasMore;
  const PagedOrders(this.data, this.hasMore);
}

class OrderRepository {
  final Box<OrderModel> _box = LocalDb.orders;

  Future<PagedOrders> listOrders({
    required int page,
    required int limit,
    required OrderQuery query,
  }) async {
    try {
      final all = _box.values.toList()
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
      final filtered = all.where((o) {
        final q = query.search.toLowerCase();
        final matchesText = q.isEmpty ||
            o.customerName.toLowerCase().contains(q) ||
            o.id.toLowerCase().contains(q);
        final matchesStatus = query.status == null || o.status == query.status;
        final matchesFrom = query.from == null || o.createdAt.isAfter(query.from!);
        final matchesTo = query.to == null || o.createdAt.isBefore(query.to!);
        return matchesText && matchesStatus && matchesFrom && matchesTo;
      }).toList();
      final start = page * limit;
      final end = (start + limit).clamp(0, filtered.length);
      final slice = start >= filtered.length ? <OrderModel>[] : filtered.sublist(start, end);
      final hasMore = end < filtered.length;
      return PagedOrders(slice, hasMore);
    } catch (e, st) {
      debugPrint('OrderRepository.listOrders error: $e\n$st');
      rethrow;
    }
  }

  Future<void> updateStatus(String id, OrderStatus status) async {
    final key = _box.keys.firstWhere((k) => _box.get(k)!.id == id);
    final current = _box.get(key)!;
    await _box.put(key, current.copyWith(status: status));
  }

  Future<void> addOrder(OrderModel order) async {
    await _box.add(order);
  }

  Future<void> clearAll() async {
    await _box.clear();
  }
}
