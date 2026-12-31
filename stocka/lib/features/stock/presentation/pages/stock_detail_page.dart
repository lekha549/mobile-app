import 'package:flutter/material.dart';
import '../../../../shared/widgets/stock_badge.dart';
import '../../../../shared/widgets/stock_visuals.dart';
import '../../domain/entities/stock_item.dart';

/// Animated detail screen for inspecting a [StockItem].
class StockDetailPage extends StatelessWidget {
  final StockItem item;

  const StockDetailPage({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(item.name),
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
