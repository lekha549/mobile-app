import 'package:flutter/material.dart';

/// Reusable status badge indicating stock health.
class StockBadge extends StatelessWidget {
  final bool isLowStock;

  const StockBadge({super.key, required this.isLowStock});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final bgColor = isLowStock
        ? colorScheme.errorContainer
        : colorScheme.primaryContainer;
    final fgColor = isLowStock
        ? colorScheme.onErrorContainer
        : colorScheme.onPrimaryContainer;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        isLowStock ? 'Low Stock' : 'In Stock',
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: fgColor,
              fontWeight: FontWeight.w600,
            ),
      ),
    );
  }
}
