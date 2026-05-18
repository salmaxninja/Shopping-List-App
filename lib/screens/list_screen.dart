import 'package:flutter/material.dart';
import '../models/shopping_item.dart';
import '../services/local_storage_service.dart';
import '../widgets/item_tile.dart';
import 'suggestions_screen.dart';

class ListScreen extends StatefulWidget {
  final String userName;
  const ListScreen({super.key, required this.userName});

  @override
  State<ListScreen> createState() => _ListScreenState();
}

class _ListScreenState extends State<ListScreen> {
  final _storage = LocalStorageService();
  List<ShoppingItem> _items = [];
  bool _loading = true;

  final _nameCtrl = TextEditingController();
  final _qtyCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _load();
  }

  // ── CRUD ─────────────────────────────────────────────────

  Future<void> _load() async {
    final items = await _storage.getAll();
    setState(() {
      _items = items;
      _loading = false;
    });
  }

  Future<void> _add(String name, String qty) async {
    await _storage.insert(name, qty);
    await _load();
  }

  Future<void> _update(ShoppingItem item, String name, String qty) async {
    await _storage.update(item.copyWith(name: name, quantity: qty));
    await _load();
  }

  Future<void> _toggle(ShoppingItem item) async {
    await _storage.update(item.copyWith(isBought: !item.isBought));
    await _load();
  }

  Future<void> _delete(int id) async {
    await _storage.delete(id);
    await _load();
  }

  // ── Dialogs ──────────────────────────────────────────────

  void _showDialog({ShoppingItem? existing}) {
    final isEdit = existing != null;
    _nameCtrl.text = isEdit ? existing.name : '';
    _qtyCtrl.text = isEdit ? existing.quantity : '';

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(isEdit ? 'Edit item' : 'Add item'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _nameCtrl,
              autofocus: true,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Item name *',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _qtyCtrl,
              decoration: const InputDecoration(
                labelText: 'Quantity (optional)',
                hintText: 'e.g. 2 kg, 3 cans',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel')),
          FilledButton(
            onPressed: () {
              final name = _nameCtrl.text.trim();
              if (name.isEmpty) return;
              Navigator.pop(ctx);
              if (isEdit) {
                _update(existing, name, _qtyCtrl.text.trim());
              } else {
                _add(name, _qtyCtrl.text.trim());
              }
            },
            child: Text(isEdit ? 'Save' : 'Add'),
          ),
        ],
      ),
    );
  }

  void _confirmDelete(ShoppingItem item) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete item?'),
        content: Text('Remove "${item.name}" from your list?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel')),
          FilledButton(
            style: FilledButton.styleFrom(
                backgroundColor: Theme.of(context).colorScheme.error),
            onPressed: () {
              Navigator.pop(ctx);
              _delete(item.id);
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  // ── Helpers ───────────────────────────────────────────────

  int get _bought => _items.where((i) => i.isBought).length;

  // ── Build ─────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('My Shopping List',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
            Text('Hi, ${widget.userName}!',
                style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant)),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.lightbulb_outline),
            tooltip: 'Get suggestions from API',
            onPressed: () async {
              final picked = await Navigator.push<String>(
                context,
                MaterialPageRoute(
                    builder: (_) => const SuggestionsScreen()),
              );
              if (picked != null && mounted) {
                await _add(picked, '');
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('"$picked" added!')),
                );
              }
            },
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _items.isEmpty
              ? _emptyState()
              : Column(
                  children: [
                    _progressBar(cs),
                    Expanded(
                      child: ListView.builder(
                        padding: const EdgeInsets.only(top: 8, bottom: 90),
                        itemCount: _items.length,
                        itemBuilder: (_, i) {
                          final item = _items[i];
                          return ItemTile(
                            item: item,
                            onToggle: () => _toggle(item),
                            onDelete: () => _confirmDelete(item),
                            onEdit: () => _showDialog(existing: item),
                          );
                        },
                      ),
                    ),
                  ],
                ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showDialog(),
        icon: const Icon(Icons.add),
        label: const Text('Add item'),
      ),
    );
  }

  Widget _progressBar(ColorScheme cs) {
    final total = _items.length;
    final progress = total == 0 ? 0.0 : _bought / total;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('$_bought of $total bought',
                  style: Theme.of(context).textTheme.bodySmall),
              Text('${(progress * 100).round()}%',
                  style: Theme.of(context)
                      .textTheme
                      .bodySmall
                      ?.copyWith(fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 8,
              backgroundColor: cs.surfaceContainerHighest,
            ),
          ),
          const SizedBox(height: 4),
        ],
      ),
    );
  }

  Widget _emptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.shopping_basket_outlined,
              size: 88,
              color: Theme.of(context).colorScheme.outlineVariant),
          const SizedBox(height: 16),
          Text('Your list is empty',
              style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          Text('Tap + to add your first item',
              style: TextStyle(
                  color: Theme.of(context).colorScheme.onSurfaceVariant)),
          const SizedBox(height: 20),
          OutlinedButton.icon(
            icon: const Icon(Icons.lightbulb_outline),
            label: const Text('Get suggestions'),
            onPressed: () async {
              final picked = await Navigator.push<String>(
                context,
                MaterialPageRoute(
                    builder: (_) => const SuggestionsScreen()),
              );
              if (picked != null && mounted) {
                await _add(picked, '');
              }
            },
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _qtyCtrl.dispose();
    super.dispose();
  }
}
