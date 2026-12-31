import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';

/// Image-based category data model for Stocka.
class StockCategoryItem {
  final String name;
  final IconData icon;
  final Color tint;

  const StockCategoryItem({
    required this.name,
    required this.icon,
    required this.tint,
  });
}

/// Horizontal image-based category selector for Food, Water, Medicine,
/// First Aid, Clothing, Equipment, and Others.
class CategoryGrid extends StatelessWidget {
  final String selectedCategory;
  final ValueChanged<String> onSelected;

  const CategoryGrid({
    super.key,
    required this.selectedCategory,
    required this.onSelected,
  });

  static const List<StockCategoryItem> categories = [
    StockCategoryItem(
      name: 'Food',
      icon: Icons.restaurant_rounded,
      tint: Color(0xFFD9822B),
    ),
    StockCategoryItem(
      name: 'Water',
      icon: Icons.water_drop_rounded,
      tint: Color(0xFF4A90E2),
    ),
    StockCategoryItem(
      name: 'Medicine',
      icon: Icons.medication_rounded,
      tint: Color(0xFFC62828),
    ),
    StockCategoryItem(
      name: 'First Aid',
      icon: Icons.medical_services_rounded,
      tint: Color(0xFFE53935),
    ),
    StockCategoryItem(
      name: 'Clothing',
      icon: Icons.checkroom_rounded,
      tint: Color(0xFF6D4C41),
    ),
    StockCategoryItem(
      name: 'Equipment',
      icon: Icons.handyman_rounded,
      tint: Color(0xFF5D4037),
    ),
    StockCategoryItem(
      name: 'Others',
      icon: Icons.category_rounded,
      tint: Color(0xFF8D6E63),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 92,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: categories.length,
        separatorBuilder: (_, __) => const SizedBox(width: 10),
        itemBuilder: (context, index) {
          final cat = categories[index];
          final isSelected = selectedCategory == cat.name;

          return InkWell(
            onTap: () => onSelected(isSelected ? 'All' : cat.name),
            borderRadius: BorderRadius.circular(18),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 84,
              padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
              decoration: BoxDecoration(
                color: isSelected
                    ? AppTheme.espressoBrown
                    : AppTheme.creamSurface,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: isSelected
                      ? AppTheme.espressoBrown
                      : AppTheme.creamBorder,
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: isSelected
                          ? AppTheme.creamBackground.withValues(alpha: 0.18)
                          : cat.tint.withValues(alpha: 0.14),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      cat.icon,
                      size: 22,
                      color: isSelected ? AppTheme.creamBackground : cat.tint,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    cat.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: isSelected
                          ? AppTheme.creamBackground
                          : AppTheme.espressoBrown,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
