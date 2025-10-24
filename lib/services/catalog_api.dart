import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/product.dart';

class CatalogApi {
  static const String table = 'products'; // <- si tu tabla es 'productos', cambia aquí

  static Future<List<Product>> fetchProducts() async {
    final supa = Supabase.instance.client;

    try {
      // consulta simple (sin genéricos)
      final List<dynamic> rows = await supa.from(table).select();

      // logs de depuración en consola
      // ignore: avoid_print
      print('[CatalogApi] rows recibidas: ${rows.length}');

      if (rows.isEmpty) {
        // ignore: avoid_print
        print('[CatalogApi] Tabla vacía en Supabase -> mostrando mock local');
        return _mock();
      }

      return rows
          .map((row) => Product.fromJson(row as Map<String, dynamic>))
          .toList();
    } catch (e) {
      // ignore: avoid_print
      print('[CatalogApi] Error: $e');
      // fallback para que la UI no quede vacía
      return _mock();
    }
  }

  static List<Product> _mock() => const [
        Product(
          id: 1,
          title: 'Demo Zapatillas',
          description: 'Mock local por fallo de red/permiso.',
          imageUrl: 'https://picsum.photos/seed/mock1/600/600',
          price: 49.9,
          category: 'demo',
        ),
        Product(
          id: 2,
          title: 'Demo Auriculares',
          description: 'Mock local por fallo de red/permiso.',
          imageUrl: 'https://picsum.photos/seed/mock2/600/600',
          price: 89.0,
          category: 'demo',
        ),
      ];
}
