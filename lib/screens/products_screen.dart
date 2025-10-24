import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/product.dart';
import '../providers/cart_provider.dart';
import '../providers/favorites_provider.dart';
import '../providers/auth_provider.dart';
import '../services/catalog_api.dart';
import '../widgets/product_card.dart';

class ProductsScreen extends StatefulWidget {
  const ProductsScreen({super.key});

  @override
  State<ProductsScreen> createState() => _ProductsScreenState();
}

class _ProductsScreenState extends State<ProductsScreen> {
  late Future<List<Product>> _future;
  List<Product> _all = const [];
  String _q = '';
  String _category = 'Todas';
  double _minPrice = 0, _maxPrice = 9999;
  bool _sortAsc = true;

  @override
  void initState() {
    super.initState();
    context.read<CartProvider>().init();
    context.read<FavoritesProvider>().init();
    _future = _load();
  }

  Future<List<Product>> _load() async {
    final data = await CatalogApi.fetchProducts();
    if (data.isNotEmpty) {
      final prices = data.map((e) => e.price).toList()..sort();
      _minPrice = prices.first.floorToDouble();
      _maxPrice = prices.last.ceilToDouble();
    }
    setState(() => _all = data);
    return data;
  }

  List<Product> _applyFilters() {
    Iterable<Product> list = _all;
    if (_q.trim().isNotEmpty) {
      final lower = _q.toLowerCase();
      list = list.where((p) => p.title.toLowerCase().contains(lower) || p.category.toLowerCase().contains(lower));
    }
    if (_category != 'Todas') { list = list.where((p) => p.category == _category); }
    list = list.where((p) => p.price >= _minPrice && p.price <= _maxPrice);
    final res = list.toList()..sort((a,b)=> _sortAsc ? a.price.compareTo(b.price) : b.price.compareTo(a.price));
    return res;
  }

  void _openFilters() {
    final cats = ['Todas', ..._all.map((e)=>e.category).toSet().toList()..sort()];
    double tMin = _minPrice, tMax = _maxPrice;
    String tCat = _category;
    bool tAsc = _sortAsc;
    String tQuery = _q;
    showModalBottomSheet(
      context: context, showDragHandle: true, isScrollControlled: true,
      builder: (_) => StatefulBuilder(builder: (_, setS) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            const Text('Filtros', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            TextField(
              decoration: const InputDecoration(labelText: 'Buscar por nombre o categoría', prefixIcon: Icon(Icons.search)),
              onChanged: (v) => setS(()=> tQuery = v),
              controller: TextEditingController(text: tQuery),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              value: tCat, items: cats.map((c)=>DropdownMenuItem(value:c, child: Text(c))).toList(),
              onChanged: (v)=> setS(()=> tCat = v ?? 'Todas'),
              decoration: const InputDecoration(labelText: 'Categoría'),
            ),
            const SizedBox(height: 12),
            Row(children: [
              const Text('Orden por precio: '), const SizedBox(width: 8),
              SegmentedButton<bool>(
                segments: const [ButtonSegment(value: true, label: Text('Asc')), ButtonSegment(value: false, label: Text('Desc'))],
                selected: {tAsc}, onSelectionChanged: (s)=> setS(()=> tAsc = s.first),
              ),
            ]),
            const SizedBox(height: 12),
            Row(children: [Expanded(child: Text('Min: ${tMin.toStringAsFixed(0)}')), Expanded(child: Text('Max: ${tMax.toStringAsFixed(0)}'))]),
            RangeSlider(
              values: RangeValues(tMin, tMax),
              min: _all.isEmpty ? 0 : _all.map((e)=>e.price).reduce((a,b)=> a<b?a:b).floorToDouble(),
              max: _all.isEmpty ? 1000 : _all.map((e)=>e.price).reduce((a,b)=> a>b?a:b).ceilToDouble(),
              onChanged: (v)=> setS((){ tMin = v.start; tMax = v.end; }),
            ),
            const SizedBox(height: 8),
            FilledButton.icon(
              onPressed: (){ setState((){ _category=tCat; _sortAsc=tAsc; _minPrice=tMin; _maxPrice=tMax; _q=tQuery;}); Navigator.pop(context);},
              icon: const Icon(Icons.check), label: const Text('Aplicar'),
            )
          ]),
        );
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    final favs = context.watch<FavoritesProvider>().ids;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tienda Online'),
        actions: [
          Consumer<AuthProvider>(builder: (_,auth,__) => IconButton(
            tooltip: auth.state==AuthState.authenticated ? (auth.user?.email ?? 'Mi cuenta') : 'Iniciar sesión',
            onPressed: (){
              if (auth.state==AuthState.authenticated) {
                showModalBottomSheet(context: context, builder: (_) => Column(mainAxisSize: MainAxisSize.min, children: [
                  const SizedBox(height: 12),
                  ListTile(leading: const Icon(Icons.person), title: Text(auth.user?.email ?? ''), subtitle: const Text('Autenticado')),
                  ListTile(leading: const Icon(Icons.logout), title: const Text('Cerrar sesión'), onTap: (){ Navigator.pop(context); auth.signOut(); }),
                  const SizedBox(height: 12),
                ]));
              } else { Navigator.pushNamed(context, '/auth'); }
            },
            icon: Icon(auth.state==AuthState.authenticated ? Icons.person : Icons.login),
          )),
          IconButton(tooltip: 'Filtros y orden', onPressed: _all.isEmpty? null : _openFilters, icon: const Icon(Icons.filter_list)),
          IconButton(tooltip: 'Favoritos', onPressed: ()=> Navigator.pushNamed(context, '/favorites'), icon: const Icon(Icons.favorite_outline)),
          Consumer<CartProvider>(builder: (_, cart, __) => Stack(alignment: Alignment.center, children: [
            IconButton(icon: const Icon(Icons.shopping_cart_outlined), onPressed: ()=> Navigator.pushNamed(context, '/cart')),
            if (!cart.isEmpty) Positioned(right:8, top:8, child: CircleAvatar(radius:9, child: Text('${cart.totalItems}', style: const TextStyle(fontSize:11))))
          ])),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async { setState(()=> _future=_load()); await _future; },
        child: FutureBuilder<List<Product>>(
          future: _future,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) { return const Center(child: CircularProgressIndicator()); }
            if (snapshot.hasError) {
              return Center(child: Padding(padding: const EdgeInsets.all(24), child: Column(mainAxisSize: MainAxisSize.min, children: [
                const Icon(Icons.error_outline, size: 48),
                const SizedBox(height: 12),
                Text('Error al cargar productos:\n${snapshot.error}', textAlign: TextAlign.center),
                const SizedBox(height: 12),
                FilledButton(onPressed: ()=> setState(()=> _future=_load()), child: const Text('Reintentar')),
              ])));
            }
            final products = _applyFilters();
            if (products.isEmpty) return const Center(child: Text('Sin resultados'));
            return Scrollbar(
              thumbVisibility: true,
              child: ListView.builder(
                physics: const AlwaysScrollableScrollPhysics(),
                itemCount: products.length,
                itemBuilder: (_, i) => ProductCard(product: products[i], isFav: favs.contains(products[i].id)),
              ),
            );
          },
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: ()=> Navigator.pushNamed(context, '/cart'),
        icon: const Icon(Icons.shopping_bag_outlined), label: const Text('Ver carrito'),
      ),
    );
  }
}