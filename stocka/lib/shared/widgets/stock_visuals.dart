import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';

/// Reusable category-aware visual artwork and hero banner for Stocka screens.
class StockCategoryVisual extends StatelessWidget {
  final String category;
  final double size;
  final bool showLabel;

  const StockCategoryVisual({
    super.key,
    required this.category,
    this.size = 56,
    this.showLabel = false,
  });

  IconData _iconForCategory(String cat) {
    switch (cat.toLowerCase()) {
      case 'electronics':
        return Icons.keyboard_alt_outlined;
      case 'accessories':
        return Icons.usb_rounded;
      case 'office':
        return Icons.desk_outlined;
      case 'audio':
        return Icons.headphones_outlined;
      default:
        return Icons.inventory_2_outlined;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppTheme.espressoBrown, AppTheme.walnutBrown],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(size * 0.28),
        boxShadow: [
          BoxShadow(
            color: AppTheme.espressoBrown.withValues(alpha: 0.18),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned(
            right: -size * 0.15,
            bottom: -size * 0.15,
            child: Icon(
              _iconForCategory(category),
              size: size * 0.7,
              color: AppTheme.warmCaramel.withValues(alpha: 0.22),
            ),
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                _iconForCategory(category),
                size: size * 0.45,
                color: AppTheme.creamBackground,
              ),
              if (showLabel) ...[
                const SizedBox(height: 6),
                Text(
                  category,
                  style: TextStyle(
                    color: AppTheme.creamBackground.withValues(alpha: 0.9),
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

/// Top hero banner with warm brown/cream gradient and inventory illustration.
class StockHeroBanner extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;

  const StockHeroBanner({
    super.key,
    required this.title,
    required this.subtitle,
    this.icon = Icons.storefront_rounded,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppTheme.espressoBrown, AppTheme.walnutBrown],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: AppTheme.espressoBrown.withValues(alpha: 0.22),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: AppTheme.creamBackground,
                        fontWeight: FontWeight.w700,
                      ),
                ),
                const SizedBox(height: 6),
                Text(
                  subtitle,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppTheme.creamBackground.withValues(alpha: 0.85),
                      ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppTheme.warmCaramel.withValues(alpha: 0.22),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: AppTheme.warmCaramel.withValues(alpha: 0.45),
              ),
            ),
            child: Icon(
              icon,
              size: 34,
              color: AppTheme.creamBackground,
            ),
          ),
        ],
      ),
    );
  }
}
