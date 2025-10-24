import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/favorites_provider.dart';
import '../services/catalog_api.dart';
import '../widgets/product_card.dart';
import '../models/product.dart';

class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({super.key});

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  List<Product> _all = const [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final data = await CatalogApi.fetchProducts();
    if (!mounted) return;
    setState(() => _all = data);
  }

  @override
  Widget build(BuildContext context) {
    final favIds = context.watch<FavoritesProvider>().ids;
    final favs = _all.where((p) => favIds.contains(p.id)).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Favoritos')),
      body: favs.isEmpty
          ? const Center(child: Text('No tienes favoritos'))
          : ListView.builder(
              itemCount: favs.length,
              itemBuilder: (_, i) => ProductCard(product: favs[i], isFav: true),
            ),
    );
  }
}