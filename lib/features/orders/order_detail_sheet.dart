import 'package:flutter/material.dart';
import 'package:vesatogo_pos/core/utils.dart';
import 'package:vesatogo_pos/data/models/order.dart';

class OrderDetailSheet extends StatelessWidget {
  final OrderModel order;
  const OrderDetailSheet({super.key, required this.order});

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.6,
      minChildSize: 0.4,
      maxChildSize: 0.9,
      builder: (context, scrollController) {
        return Padding(
          padding: const EdgeInsets.all(16.0),
          child: ListView(
            controller: scrollController,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(order.id, style: Theme.of(context).textTheme.titleLarge),
                  Chip(label: Text(_label(order.status))),
                ],
              ),
              const SizedBox(height: 8),
              Text('Customer: \${order.customerName}'),
              Text('Created: \${formatDate(order.createdAt)}'),
              const Divider(height: 24),
              Text('Items', style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 8),
              ...order.items.map((it) => ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(it.name),
                    subtitle: Text('Qty: \${it.qty} × \${formatPrice(it.price)}'),
                    trailing: Text(formatPrice(it.lineTotal)),
                  )),
              const Divider(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Total', style: Theme.of(context).textTheme.titleMedium),
                  Text(formatPrice(order.total), style: Theme.of(context).textTheme.titleMedium),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  String _label(OrderStatus s) => switch (s) {
        OrderStatus.pending => 'Pending',
        OrderStatus.preparing => 'Preparing',
        OrderStatus.completed => 'Completed',
      };
}
