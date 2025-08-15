import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:vesatogo_pos/core/utils.dart';
import 'package:vesatogo_pos/data/datasources/local_db.dart';
import 'package:vesatogo_pos/data/models/order.dart';
import 'package:vesatogo_pos/features/customers/add_customer_screen.dart';
import 'package:vesatogo_pos/features/orders/order_list_screen.dart';
import 'package:vesatogo_pos/features/orders/providers.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();
  Hive.registerAdapter(OrderStatusAdapter());
  Hive.registerAdapter(OrderItemAdapter());
  Hive.registerAdapter(OrderModelAdapter());
  await LocalDb.init();

  // Seed dummy orders once
  if (LocalDb.orders.isEmpty) {
    final now = DateTime.now();
    for (int i = 0; i < 18; i++) {
      final items = [
        OrderItem(
            name: 'Mango Juice', qty: 1 + (i % 3), price: 70, productId: ''),
        if (i % 2 == 0)
          const OrderItem(name: 'Chips', qty: 1, price: 50, productId: ''),
      ];
      final total = items.fold<double>(0, (p, e) => p + e.lineTotal);
      await LocalDb.orders.add(OrderModel(
        id: '#${10000 + i}',
        customerName: 'Customer ${i + 1}',
        status: OrderStatus.values[i % 3],
        total: total,
        createdAt: now.subtract(Duration(minutes: i * 7)),
        items: items,
      ));
    }
  }

  runApp(const ProviderScope(child: App()));
}

class App extends ConsumerWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Vesatogo POS',
      themeMode: themeMode,
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.orange,
        brightness: Brightness.light,
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.orange,
        brightness: Brightness.dark,
      ),
      home: const _Home(),
    );
  }
}

class _Home extends ConsumerWidget {
  const _Home({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Billing / New Order'),
        actions: [
          IconButton(
            onPressed: () => ref.read(ordersPagerProvider.notifier).refresh(),
            icon: const Icon(Icons.refresh),
          ),
          IconButton(
            onPressed: () {
              final mode = ref.read(themeModeProvider);
              ref.read(themeModeProvider.notifier).state =
                  mode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
            },
            icon: const Icon(Icons.dark_mode),
            tooltip: 'Toggle Theme',
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: const OrderListScreen(),
      // floatingActionButton: FloatingActionButton.extended(
      //   onPressed: () => Navigator.push(
      //     context,
      //     MaterialPageRoute(builder: (_) => const CreateOrderScreen()),
      //   ),
      //   icon: const Icon(Icons.add),
      //   label: const Text('New Order'),
      // ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          const SizedBox(width: 18);
          showDialog(
            context: context,
            builder: (context) => CheckoutModal(
              onSave: (customerData) {},
            ),
          );
        },
        icon: const Icon(Icons.add),
        label: const Text('Add Customer'),
      ),
    );
  }
}
