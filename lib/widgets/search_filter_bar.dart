import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vesatogo_pos/data/models/order.dart';
import 'package:vesatogo_pos/features/orders/providers.dart';

class SearchFilterBar extends ConsumerStatefulWidget {
  const SearchFilterBar({super.key});

  @override
  ConsumerState<SearchFilterBar> createState() => _SearchFilterBarState();
}

class _SearchFilterBarState extends ConsumerState<SearchFilterBar> {
  late final TextEditingController _c;
  OrderStatus? _status;

  @override
  void initState() {
    super.initState();
    _c = TextEditingController(text: ref.read(queryProvider).search);
    _status = ref.read(queryProvider).status;
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: TextField(
            controller: _c,
            decoration: const InputDecoration(
              hintText: 'Search by customer or ID',
              prefixIcon: Icon(Icons.search),
            ),
            onSubmitted: (_) => _apply(),
          ),
        ),
        const SizedBox(width: 8),
        DropdownButton<OrderStatus?>(
          value: _status,
          hint: const Text('Status'),
          onChanged: (v) {
            setState(() => _status = v);
            _apply();
          },
          items: [
            const DropdownMenuItem(value: null, child: Text('All')),
            ...OrderStatus.values.map((s) => DropdownMenuItem(value: s, child: Text(_label(s)))),
          ],
        ),
        const SizedBox(width: 8),
        FilledButton.icon(onPressed: _apply, icon: const Icon(Icons.tune), label: const Text('Apply')),
      ],
    );
  }

  String _label(OrderStatus s) => switch (s) {
        OrderStatus.pending => 'Pending',
        OrderStatus.preparing => 'Preparing',
        OrderStatus.completed => 'Completed',
      };

  void _apply() {
    ref.read(queryProvider.notifier).state = ref.read(queryProvider).copyWith(
          search: _c.text.trim(),
          status: _status,
        );
    ref.read(ordersPagerProvider.notifier).refresh();
  }
}
