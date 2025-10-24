import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../providers/cart_provider.dart';
import '../providers/orders_provider.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();
    final currency = NumberFormat.simpleCurrency();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Carrito'),
        actions: [
          IconButton(
            tooltip: 'Historial de compras',
            onPressed: () => Navigator.pushNamed(context, '/orders'),
            icon: const Icon(Icons.receipt_long),
          )
        ],
      ),
      body: cart.isEmpty
          ? const Center(child: Text('Tu carrito está vacío'))
          : ListView(
              children: [
                const SizedBox(height: 8),
                ...cart.items.values.map((item) => ListTile(
                      leading: Hero(
                        tag: 'pimg_${item.product.id}',
                        child: CircleAvatar(backgroundImage: NetworkImage(item.product.imageUrl)),
                      ),
                      title: Text(item.product.title, maxLines: 1, overflow: TextOverflow.ellipsis),
                      subtitle: Text('${currency.format(item.product.price)} x ${item.quantity} = ${currency.format(item.subtotal)}'),
                      trailing: SizedBox(
                        width: 124,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            IconButton(icon: const Icon(Icons.remove_circle_outline), onPressed: () => cart.removeOne(item.product)),
                            Text(item.quantity.toString()),
                            IconButton(icon: const Icon(Icons.add_circle_outline), onPressed: () => cart.add(item.product)),
                            IconButton(icon: const Icon(Icons.delete_outline), onPressed: () => cart.remove(item.product)),
                          ],
                        ),
                      ),
                    )),
                const Divider(),
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Total', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                      Text(currency.format(cart.totalPrice), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                  child: FilledButton.icon(
                    onPressed: () async {
                      final orders = context.read<OrdersProvider>();
                      final itemsCount = cart.items.values.fold<int>(0, (a, e) => a + e.quantity);
                      final order = await orders.createOrder(cart.totalPrice, itemsCount);
                      cart.clear();
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('¡Compra realizada! Pedido #${order.id.substring(0, 6)}')),
                        );
                        Navigator.pushNamed(context, '/orders');
                      }
                    },
                    icon: const Icon(Icons.lock_outline),
                    label: const Text('Proceder al pago (simulado)'),
                  ),
                )
              ],
            ),
    );
  }
}