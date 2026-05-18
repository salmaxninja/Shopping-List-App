import 'package:flutter/material.dart';
import '../models/shopping_item.dart';

class ItemTile extends StatelessWidget {
  final ShoppingItem item;
  final VoidCallback onToggle;
  final VoidCallback onDelete;
  final VoidCallback onEdit;

  const ItemTile({
    super.key,
    required this.item,
    required this.onToggle,
    required this.onDelete,
    required this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(
          color: item.isBought
              ? cs.outlineVariant.withOpacity(0.35)
              : cs.outlineVariant,
        ),
      ),
      child: ListTile(
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        leading: GestureDetector(
          onTap: onToggle,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: item.isBought ? cs.primary : Colors.transparent,
              border: Border.all(
                color: item.isBought ? cs.primary : cs.outline,
                width: 2,
              ),
            ),
            child: item.isBought
                ? const Icon(Icons.check, size: 16, color: Colors.white)
                : null,
          ),
        ),
        title: Text(
          item.name,
          style: TextStyle(
            fontWeight: FontWeight.w500,
            fontSize: 15,
            decoration: item.isBought ? TextDecoration.lineThrough : null,
            color: item.isBought
                ? cs.onSurface.withOpacity(0.4)
                : cs.onSurface,
          ),
        ),
        subtitle: item.quantity.isNotEmpty
            ? Text(
                'Qty: ${item.quantity}',
                style: TextStyle(
                  fontSize: 12,
                  color: item.isBought
                      ? cs.onSurface.withOpacity(0.3)
                      : cs.onSurfaceVariant,
                ),
              )
            : null,
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: Icon(Icons.edit_outlined, size: 20, color: cs.primary),
              tooltip: 'Edit',
              onPressed: onEdit,
            ),
            IconButton(
              icon: Icon(Icons.delete_outline, size: 20, color: cs.error),
              tooltip: 'Delete',
              onPressed: onDelete,
            ),
          ],
        ),
      ),
    );
  }
}
