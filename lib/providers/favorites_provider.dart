import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FavoritesProvider extends ChangeNotifier {
  static const _key = 'favorites_v1';
  final Set<int> _ids = {};
  bool _loaded = false;

  Set<int> get ids => _ids;

  Future<void> init() async {
    if (_loaded) return;
    _loaded = true;
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw != null) {
      final list = (jsonDecode(raw) as List).cast<int>();
      _ids.addAll(list);
    }
    notifyListeners();
  }

  Future<void> _persist() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, jsonEncode(_ids.toList()));
  }

  bool isFav(int id) => _ids.contains(id);
  void toggle(int id) { if (_ids.remove(id) == false) _ids.add(id); _persist(); notifyListeners(); }
}