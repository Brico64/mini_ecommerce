import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/product.dart';

class CartItem {
  final Product product;
  int quantity;
  CartItem({required this.product, this.quantity = 1});
  double get subtotal => product.price * quantity;

  Map<String, dynamic> toJson() => {
        'product': {
          'id': product.id,
          'title': product.title,
          'description': product.description,
          'image': product.imageUrl,
          'price': product.price,
          'category': product.category,
        },
        'quantity': quantity,
      };
}

class CartProvider extends ChangeNotifier {
  final Map<int, CartItem> _items = {};
  static const _storageKey = 'cart_v1';
  bool _loaded = false;

  Map<int, CartItem> get items => Map.unmodifiable(_items);
  int get totalItems => _items.values.fold(0, (a, b) => a + b.quantity);
  double get totalPrice => _items.values.fold(0.0, (a, b) => a + b.subtotal);
  bool get isEmpty => _items.isEmpty;

  Future<void> init() async {
    if (_loaded) return;
    _loaded = true;
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_storageKey);
    if (raw != null) {
      final decoded = (jsonDecode(raw) as Map<String, dynamic>);
      decoded.forEach((k, v) {
        final p = v['product'] as Map<String, dynamic>;
        _items[int.parse(k)] = CartItem(
          product: Product(
            id: (p['id'] as num).toInt(),
            title: p['title'] as String? ?? '',
            description: p['description'] as String? ?? '',
            imageUrl: p['image'] as String? ?? '',
            price: (p['price'] as num?)?.toDouble() ?? 0.0,
            category: p['category'] as String? ?? 'general',
          ),
          quantity: (v['quantity'] as num).toInt(),
        );
      });
      notifyListeners();
    }
  }

  Future<void> _persist() async {
    final prefs = await SharedPreferences.getInstance();
    final map = _items.map((k, v) => MapEntry('$k', v.toJson()));
    await prefs.setString(_storageKey, jsonEncode(map));
  }

  void add(Product p) {
    if (_items.containsKey(p.id)) {
      _items[p.id]!.quantity += 1;
    } else {
      _items[p.id] = CartItem(product: p, quantity: 1);
    }
    _persist(); notifyListeners();
  }
  void removeOne(Product p) {
    if (!_items.containsKey(p.id)) return;
    final item = _items[p.id]!;
    if (item.quantity > 1) { item.quantity -= 1; } else { _items.remove(p.id); }
    _persist(); notifyListeners();
  }
  void remove(Product p) { _items.remove(p.id); _persist(); notifyListeners(); }
  void clear() { _items.clear(); _persist(); notifyListeners(); }
}