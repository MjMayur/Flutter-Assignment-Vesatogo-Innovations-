import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vesatogo_pos/core/utils.dart';
import 'package:vesatogo_pos/data/models/order.dart';
import 'package:vesatogo_pos/features/orders/PaymentModal.dart';
import 'package:vesatogo_pos/features/orders/order_detail_sheet.dart';
import 'package:vesatogo_pos/features/orders/providers.dart';
import 'package:vesatogo_pos/widgets/search_filter_bar.dart';

class OrderListScreen extends ConsumerStatefulWidget {
  const OrderListScreen({super.key});

  @override
  ConsumerState<OrderListScreen> createState() => _OrderListScreenState();
}

class _OrderListScreenState extends ConsumerState<OrderListScreen> {
  final _sc = ScrollController();
  final Map<String, int> _selectedItems = {};

  @override
  void initState() {
    super.initState();
    _sc.addListener(_scrollListener);
  }

  void _scrollListener() {
    final more = ref.read(ordersPagerProvider).valueOrNull?.$2 ?? false;
    if (_sc.position.pixels > _sc.position.maxScrollExtent - 200 && more) {
      ref.read(ordersPagerProvider.notifier).loadMore();
    }
  }

  @override
  void dispose() {
    _sc.removeListener(_scrollListener);
    _sc.dispose();
    super.dispose();
  }

  void _addToOrder(String productName, double price) {
    setState(() {
      _selectedItems[productName] = (_selectedItems[productName] ?? 0) + 1;
    });
  }

  void _removeFromOrder(String productName) {
    setState(() {
      if (_selectedItems.containsKey(productName)) {
        if (_selectedItems[productName]! > 1) {
          _selectedItems[productName] = _selectedItems[productName]! - 1;
        } else {
          _selectedItems.remove(productName);
        }
      }
    });
  }

  double _calculateTotal() {
    return _selectedItems.entries.fold(0.0, (sum, entry) {
      return sum + (70.0 * entry.value);
    });
  }

  void _openDetails(OrderModel o) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (_) => OrderDetailSheet(order: o),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final state = ref.watch(ordersPagerProvider);

    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Card(
              elevation: 2,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Padding(
                padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: SearchFilterBar(),
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    flex: 3,
                    child: state.when(
                      data: (tuple) {
                        final items = tuple.$1;
                        final hasMore = tuple.$2;

                        if (items.isEmpty) {
                          return Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.receipt_long,
                                    size: 48, color: theme.colorScheme.outline),
                                const SizedBox(height: 16),
                                Text('No orders found',
                                    style: theme.textTheme.titleMedium),
                              ],
                            ),
                          );
                        }

                        return GridView.builder(
                          controller: _sc,
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 4,
                            childAspectRatio: 0.85,
                            crossAxisSpacing: 12.0,
                            mainAxisSpacing: 12.0,
                          ),
                          itemCount: items.length + (hasMore ? 1 : 0),
                          itemBuilder: (context, index) {
                            if (index >= items.length) {
                              return const Center(
                                  child: CircularProgressIndicator());
                            }
                            final o = items[index];
                            return _OrderTile(
                              order: o,
                              onTap: () => _openDetails(o),
                              onAddToOrder: _addToOrder,
                              onStatusChanged: (newStatus) {
                                ref
                                    .read(ordersPagerProvider.notifier)
                                    .updateOrderStatus(o.id, newStatus);
                              },
                            );
                          },
                        );
                      },
                      loading: () =>
                          const Center(child: CircularProgressIndicator()),
                      error: (e, _) => _ErrorCard(
                        onRetry: () =>
                            ref.read(ordersPagerProvider.notifier).refresh(),
                        error: e,
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Padding(
                    padding: const EdgeInsets.only(
                        bottom: 62.0), // Increased bottom margin to 32.0
                    child: SizedBox(
                      width: 320,
                      child: _OrderSummaryPanel(
                        selectedItems: _selectedItems,
                        onRemove: _removeFromOrder,
                        total: _calculateTotal(),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OrderTile extends StatelessWidget {
  final OrderModel order;
  final VoidCallback onTap;
  final Function(String, double) onAddToOrder;
  final Function(OrderStatus) onStatusChanged;

  const _OrderTile({
    required this.order,
    required this.onTap,
    required this.onAddToOrder,
    required this.onStatusChanged,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final productName = order.id;

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.network(
                  'https://i.pinimg.com/736x/17/86/a0/1786a0785ac94618bb0dbf4e741774ef.jpg',
                  height: 100,
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                productName,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 4),
              Text(
                '\$${formatPrice(70.0)}',
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: theme.colorScheme.primary,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: _getStatusColor(theme, order.status),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Text(
                      _getStatusText(order.status),
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  Row(
                    children: [
                      PopupMenuButton<OrderStatus>(
                        icon: Icon(Icons.more_vert,
                            size: 20,
                            color:
                                theme.colorScheme.onSurface.withOpacity(0.6)),
                        itemBuilder: (_) => [
                          PopupMenuItem(
                            value: OrderStatus.pending,
                            child: Text('Mark Pending'),
                          ),
                          PopupMenuItem(
                            value: OrderStatus.preparing,
                            child: Text('Mark Preparing'),
                          ),
                          PopupMenuItem(
                            value: OrderStatus.completed,
                            child: Text('Mark Completed'),
                          ),
                        ],
                        onSelected: (newStatus) {
                          if (order.status != newStatus) {
                            onStatusChanged(newStatus);
                          }
                        },
                      ),
                      const SizedBox(width: 4),
                      IconButton.filled(
                        icon: const Icon(Icons.add, size: 18),
                        onPressed: () => onAddToOrder(productName, 70.0),
                        style: IconButton.styleFrom(
                          padding: const EdgeInsets.all(8),
                          backgroundColor: theme.colorScheme.primary,
                          foregroundColor: theme.colorScheme.onPrimary,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Color _getStatusColor(ThemeData theme, OrderStatus status) {
    switch (status) {
      case OrderStatus.pending:
        return theme.colorScheme.errorContainer;
      case OrderStatus.preparing:
        return theme.colorScheme.tertiaryContainer;
      case OrderStatus.completed:
        return theme.colorScheme.secondaryContainer;
    }
  }

  String _getStatusText(OrderStatus status) {
    switch (status) {
      case OrderStatus.pending:
        return 'Pending';
      case OrderStatus.preparing:
        return 'Preparing';
      case OrderStatus.completed:
        return 'Completed';
    }
  }
}

class _OrderSummaryPanel extends StatelessWidget {
  final Map<String, int> selectedItems;
  final Function(String) onRemove;
  final double total;

  const _OrderSummaryPanel({
    required this.selectedItems,
    required this.onRemove,
    required this.total,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Order Summary',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const Divider(height: 24),
            if (selectedItems.isEmpty)
              Expanded(
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.shopping_cart_outlined,
                          size: 48, color: theme.colorScheme.outline),
                      const SizedBox(height: 16),
                      Text('No items selected',
                          style: theme.textTheme.bodyLarge),
                    ],
                  ),
                ),
              )
            else
              Expanded(
                child: ListView.separated(
                  itemCount: selectedItems.length,
                  separatorBuilder: (_, __) => const Divider(height: 16),
                  itemBuilder: (context, index) {
                    final entry = selectedItems.entries.elementAt(index);
                    final productName = entry.key;
                    final quantity = entry.value;
                    final itemTotal = 70.0 * quantity;

                    return Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                productName,
                                style: theme.textTheme.bodyLarge?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '\$${formatPrice(70.0)} each',
                                style: theme.textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                        Container(
                          decoration: BoxDecoration(
                            border: Border.all(
                                color: theme.colorScheme.outlineVariant),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            children: [
                              IconButton(
                                icon: const Icon(Icons.remove, size: 18),
                                onPressed: () => onRemove(productName),
                                style: IconButton.styleFrom(
                                  padding: const EdgeInsets.all(4),
                                ),
                              ),
                              SizedBox(
                                width: 24,
                                child: Center(
                                  child: Text('$quantity'),
                                ),
                              ),
                              IconButton(
                                icon: const Icon(Icons.add, size: 18),
                                onPressed: () {},
                                style: IconButton.styleFrom(
                                  padding: const EdgeInsets.all(4),
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(
                          width: 80,
                          child: Text(
                            '\$${formatPrice(itemTotal)}',
                            textAlign: TextAlign.end,
                            style: theme.textTheme.bodyLarge?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            if (selectedItems.isNotEmpty) ...[
              const Divider(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Total:', style: theme.textTheme.titleMedium),
                  Text(
                    '\$${formatPrice(total)}',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: theme.colorScheme.primary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: () {
                  showDialog(
                    context: context,
                    builder: (context) => PaymentModal(
                      totalAmount: total,
                      onPay: (paymentData) {
                        // Handle payment data (e.g., save to order or show confirmation)
                        print('Payment Data: $paymentData');
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Payment processed!')),
                        );
                      },
                    ),
                  );
                },
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: const Text('Checkout'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _ErrorCard extends StatelessWidget {
  final VoidCallback onRetry;
  final Object error;

  const _ErrorCard({
    required this.onRetry,
    required this.error,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Center(
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.error_outline,
                  size: 48, color: theme.colorScheme.error),
              const SizedBox(height: 16),
              Text('Something went wrong', style: theme.textTheme.titleMedium),
              const SizedBox(height: 8),
              Text(
                '$error',
                style: theme.textTheme.bodySmall,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh),
                label: const Text('Try Again'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
