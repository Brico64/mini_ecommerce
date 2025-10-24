import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../providers/orders_provider.dart';

class OrdersScreen extends StatelessWidget {
  const OrdersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final orders = context.watch<OrdersProvider>().orders;
    final f = DateFormat('dd/MM/yyyy HH:mm');
    final money = NumberFormat.simpleCurrency();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Historial de compras'),
        actions: [
          if (orders.isNotEmpty)
            IconButton(
              onPressed: () => context.read<OrdersProvider>().clearAll(),
              icon: const Icon(Icons.delete_sweep),
              tooltip: 'Borrar historial',
            )
        ],
      ),
      body: orders.isEmpty
          ? const Center(child: Text('Aún no tienes compras'))
          : ListView.separated(
              itemCount: orders.length,
              separatorBuilder: (_, __) => const Divider(height: 0),
              itemBuilder: (_, i) {
                final o = orders[i];
                return ListTile(
                  leading: const Icon(Icons.receipt_long),
                  title: Text('Pedido #${o.id.substring(0, 8)}'),
                  subtitle: Text('${o.itemsCount} artículos • ${f.format(o.createdAt)}'),
                  trailing: Text(money.format(o.total)),
                );
              },
            ),
    );
  }
}