import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';
import '../models/order.dart';

class OrdersProvider extends ChangeNotifier {
  static const _key = 'orders_v1';
  final List<OrderModel> _orders = [];
  bool _loaded = false;

  List<OrderModel> get orders => List.unmodifiable(_orders);

  Future<void> init() async {
    if (_loaded) return;
    _loaded = true;
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw != null) {
      final list = (jsonDecode(raw) as List).cast<Map<String, dynamic>>();
      _orders..clear()..addAll(list.map(OrderModel.fromJson));
    }
    notifyListeners();
  }

  Future<void> _persist() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, jsonEncode(_orders.map((e) => e.toJson()).toList()));
  }

  Future<OrderModel> createOrder(double total, int itemsCount) async {
    final order = OrderModel(
      id: const Uuid().v4(),
      total: total,
      itemsCount: itemsCount,
      createdAt: DateTime.now(),
    );
    _orders.insert(0, order);
    await _persist();
    notifyListeners();
    return order;
  }

  void clearAll() async { _orders.clear(); await _persist(); notifyListeners(); }
}