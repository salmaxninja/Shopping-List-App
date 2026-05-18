// This replaces sqflite for web compatibility.
// All shopping items are stored as JSON strings in SharedPreferences.
// This demonstrates the same CRUD concepts as SQLite.

import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/shopping_item.dart';

class LocalStorageService {
  static const String _itemsKey = 'shopping_items';
  static const String _counterKey = 'item_id_counter';

  // ── READ all items ───────────────────────────────────────
  Future<List<ShoppingItem>> getAll() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getStringList(_itemsKey) ?? [];
    return raw
        .map((s) => ShoppingItem.fromMap(jsonDecode(s)))
        .toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt)); // newest first
  }

  // ── CREATE ───────────────────────────────────────────────
  Future<ShoppingItem> insert(String name, String quantity) async {
    final prefs = await SharedPreferences.getInstance();

    // Auto-increment ID
    final nextId = (prefs.getInt(_counterKey) ?? 0) + 1;
    await prefs.setInt(_counterKey, nextId);

    final item = ShoppingItem(id: nextId, name: name, quantity: quantity);

    final raw = prefs.getStringList(_itemsKey) ?? [];
    raw.add(jsonEncode(item.toMap()));
    await prefs.setStringList(_itemsKey, raw);

    return item;
  }

  // ── UPDATE ───────────────────────────────────────────────
  Future<void> update(ShoppingItem updated) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getStringList(_itemsKey) ?? [];

    final newRaw = raw.map((s) {
      final map = jsonDecode(s) as Map<String, dynamic>;
      if (map['id'] == updated.id) {
        return jsonEncode(updated.toMap());
      }
      return s;
    }).toList();

    await prefs.setStringList(_itemsKey, newRaw);
  }

  // ── DELETE ───────────────────────────────────────────────
  Future<void> delete(int id) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getStringList(_itemsKey) ?? [];

    final newRaw = raw.where((s) {
      final map = jsonDecode(s) as Map<String, dynamic>;
      return map['id'] != id;
    }).toList();

    await prefs.setStringList(_itemsKey, newRaw);
  }
}
