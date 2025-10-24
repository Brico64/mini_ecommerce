import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/product.dart';
import '../providers/cart_provider.dart';
import '../providers/theme_provider.dart';

class ProductDetailScreen extends StatelessWidget {
  const ProductDetailScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final p = ModalRoute.of(context)!.settings.arguments as Product;
    final themeProv = context.watch<ThemeProvider>();

    return Scaffold(
      appBar: AppBar(
        title: Text(p.title, maxLines: 1, overflow: TextOverflow.ellipsis),
        actions: [
          PopupMenuButton<String>(
            onSelected: (v) {
              switch (v) {
                case 'light': themeProv.setMode(ThemeMode.light); break;
                case 'dark': themeProv.setMode(ThemeMode.dark); break;
                default: themeProv.setMode(ThemeMode.system);
              }
            },
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'system', child: Text('Tema del sistema')),
              PopupMenuItem(value: 'light', child: Text('Modo claro')),
              PopupMenuItem(value: 'dark', child: Text('Modo oscuro')),
            ],
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          context.read<CartProvider>().add(p);
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Añadido al carrito')));
        },
        icon: const Icon(Icons.add_shopping_cart),
        label: const Text('Añadir'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Hero(
            tag: 'pimg_${p.id}',
            child: AspectRatio(
              aspectRatio: 1,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Image.network(
                  p.imageUrl,
                  fit: BoxFit.contain,
                  errorBuilder: (_, __, ___) => const Center(child: Icon(Icons.image_not_supported_outlined, size: 48)),
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(p.title, style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 8),
          Text(p.category, style: Theme.of(context).textTheme.labelLarge),
          const SizedBox(height: 12),
          Text('\$${p.price.toStringAsFixed(2)}', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          Text(p.description),
          const SizedBox(height: 80),
        ],
      ),
    );
  }
}