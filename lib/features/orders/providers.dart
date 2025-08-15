import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';
import 'package:vesatogo_pos/data/datasources/local_db.dart';
import 'package:vesatogo_pos/data/models/order.dart';
import 'package:vesatogo_pos/data/repositories/order_repository.dart';

final themeModeProvider = StateProvider<ThemeMode>((_) => ThemeMode.light);

final repoProvider = Provider<OrderRepository>((ref) => OrderRepository());

final queryProvider = StateProvider<OrderQuery>((ref) => const OrderQuery());

class OrdersPager extends AsyncNotifier<(List<OrderModel>, bool)> {
  final Box<OrderModel> _box = LocalDb.orders;
  int _page = 0;
  static const _limit = 10;

  @override
  Future<(List<OrderModel>, bool)> build() async {
    _page = 0;
    return _fetch(reset: true);
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      _page = 0;
      return _fetch(reset: true);
    });
  }

  Future<void> loadMore() async {
    final current = state.valueOrNull?.$1 ?? const <OrderModel>[];
    final hasMore = state.valueOrNull?.$2 ?? false;
    if (!hasMore) return;
    final repo = ref.read(repoProvider);
    final q = ref.read(queryProvider);
    final result =
        await repo.listOrders(page: _page + 1, limit: _limit, query: q);
    _page += 1;
    state = AsyncData((
      [...current, ...result.data],
      result.hasMore,
    ));
  }

  Future<(List<OrderModel>, bool)> _fetch({required bool reset}) async {
    final repo = ref.read(repoProvider);
    final q = ref.read(queryProvider);
    final result = await repo.listOrders(page: 0, limit: _limit, query: q);
    _page = 0;
    return (result.data, result.hasMore);
  }

  Future<void> addOrder(OrderModel newOrder) async {}

  Future<void> updateOrderStatus(String id, OrderStatus newStatus) async {
    try {
      state = const AsyncLoading();
      final key = _box.keys.firstWhere(
        (k) => _box.get(k)?.id == id,
        orElse: () => throw Exception('Order not found'),
      );

      final current = _box.get(key);
      if (current == null) {
        throw Exception('Order not found in box');
      }

      await _box.put(key, current.copyWith(status: newStatus));

      await refresh();
    } catch (e) {
      state = AsyncError(e, StackTrace.current);
      rethrow;
    }
  }
}

final ordersPagerProvider =
    AsyncNotifierProvider<OrdersPager, (List<OrderModel>, bool)>(
        () => OrdersPager());
