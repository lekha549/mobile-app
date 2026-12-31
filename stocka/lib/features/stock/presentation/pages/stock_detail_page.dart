import 'package:flutter/material.dart';
import '../../../../shared/widgets/stock_badge.dart';
import '../../../../shared/widgets/stock_visuals.dart';
import '../../domain/entities/stock_item.dart';
import '../controllers/stock_controller.dart';

/// Animated detail screen for inspecting and editing a [StockItem].
class StockDetailPage extends StatefulWidget {
  final StockItem item;
  final StockController? controller;

  const StockDetailPage({
    super.key,
    required this.item,
    this.controller,
  });

  @override
  State<StockDetailPage> createState() => _StockDetailPageState();
}

class _StockDetailPageState extends State<StockDetailPage> {
  late StockItem _item;

  @override
  void initState() {
    super.initState();
    _item = widget.item;
  }

  Future<void> _openEditDialog() async {
    final nameCtrl = TextEditingController(text: _item.name);
    final categoryCtrl = TextEditingController(text: _item.category);
    final qtyCtrl = TextEditingController(text: '${_item.quantity}');
    final skuCtrl = TextEditingController(text: _item.sku);

    final updated = await showDialog<StockItem>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Edit Inventory Item'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameCtrl,
                decoration: const InputDecoration(labelText: 'Item Name'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: categoryCtrl,
                decoration: const InputDecoration(labelText: 'Category'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: qtyCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Quantity'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: skuCtrl,
                decoration: const InputDecoration(labelText: 'SKU / Location'),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              final qty = int.tryParse(qtyCtrl.text.trim()) ?? _item.quantity;
              Navigator.of(ctx).pop(
                _item.copyWith(
                  name: nameCtrl.text.trim().isEmpty
                      ? _item.name
                      : nameCtrl.text.trim(),
                  category: categoryCtrl.text.trim().isEmpty
                      ? _item.category
                      : categoryCtrl.text.trim(),
                  quantity: qty,
                  sku: skuCtrl.text.trim().isEmpty
                      ? _item.sku
                      : skuCtrl.text.trim(),
                  updatedAt: DateTime.now(),
                ),
              );
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );

    if (updated != null) {
      await widget.controller?.updateItem(updated);
      if (mounted) {
        setState(() => _item = updated);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Inventory item updated.'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  Future<void> _confirmDelete() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Item'),
        content: Text('Are you sure you want to delete "${_item.name}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
              foregroundColor: Theme.of(context).colorScheme.onError,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await widget.controller?.deleteItem(_item.id);
      if (mounted) {
        Navigator.of(context).pop();
      }
    }
  }

  Future<void> _stockInOut(int delta) async {
    await widget.controller?.adjustQuantity(_item, delta);
    if (mounted) {
      setState(() {
        _item = _item.copyWith(
          quantity: (_item.quantity + delta).clamp(0, 999999),
          updatedAt: DateTime.now(),
        );
      });
    }
  }

  StockItem get item => _item;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(_item.name),
        actions: [
          IconButton(
            onPressed: _openEditDialog,
            icon: const Icon(Icons.edit_outlined),
            tooltip: 'Edit item',
          ),
          IconButton(
            onPressed: _confirmDelete,
            icon: const Icon(Icons.delete_outline_rounded),
            tooltip: 'Delete item',
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Hero(
                tag: 'stock-visual-${item.id}',
                child: StockCategoryVisual(
                  category: item.category,
                  size: 128,
                  showLabel: true,
                ),
              ),
            ),
            const SizedBox(height: 24),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            item.name,
                            style: theme.textTheme.headlineSmall,
                          ),
                        ),
                        StockBadge(isLowStock: item.isLowStock),
                      ],
                    ),
                    const SizedBox(height: 16),
                    _DetailRow(
                      icon: Icons.qr_code_2_rounded,
                      label: 'SKU Code',
                      value: item.sku,
                    ),
                    _DetailRow(
                      icon: Icons.category_outlined,
                      label: 'Category',
                      value: item.category,
                    ),
                    _DetailRow(
                      icon: Icons.inventory_2_outlined,
                      label: 'Quantity in Stock',
                      value: '${item.quantity} units',
                    ),
                    _DetailRow(
                      icon: Icons.sell_outlined,
                      label: 'Unit Price',
                      value: '\$${item.unitPrice.toStringAsFixed(2)}',
                    ),
                    _DetailRow(
                      icon: Icons.account_balance_wallet_outlined,
                      label: 'Total Value',
                      value: '\$${item.totalValue.toStringAsFixed(2)}',
                      valueColor: colorScheme.primary,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color? valueColor;

  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
    this.valueColor,
  });

  Future<void> _confirmDelete() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Item'),
        content: Text('Are you sure you want to delete "${_item.name}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
              foregroundColor: Theme.of(context).colorScheme.onError,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await widget.controller?.deleteItem(_item.id);
      if (mounted) {
        Navigator.of(context).pop();
      }
    }
  }

  Future<void> _stockInOut(int delta) async {
    await widget.controller?.adjustQuantity(_item, delta);
    if (mounted) {
      setState(() {
        _item = _item.copyWith(
          quantity: (_item.quantity + delta).clamp(0, 999999),
          updatedAt: DateTime.now(),
        );
      });
    }
  }

  StockItem get item => _item;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(icon, size: 20, color: theme.colorScheme.secondary),
          const SizedBox(width: 12),
          Text(
            label,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const Spacer(),
          Text(
            value,
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w700,
              color: valueColor,
            ),
          ),
        ],
      ),
    );
  }
}
