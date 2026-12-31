import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/stock_item.dart';

/// Displays inventory reports using a Pie Chart and a Bar Graph.
class ReportsPage extends StatelessWidget {
  final List<StockItem> items;

  const ReportsPage({super.key, required this.items});

  @override
  Widget build(BuildContext context) {
    final categoryTotals = <String, int>{};
    for (final item in items) {
      categoryTotals[item.category] =
          (categoryTotals[item.category] ?? 0) + item.quantity;
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Inventory Reports')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Stock by Category (Pie Chart)',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    height: 180,
                    child: Center(
                      child: CustomPaint(
                        size: const Size(160, 160),
                        painter: _PieChartPainter(categoryTotals),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 12,
                    runSpacing: 6,
                    children: categoryTotals.entries
                        .toList()
                        .asMap()
                        .entries
                        .map((entry) {
                      final color = _palette[entry.key % _palette.length];
                      return Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 10,
                            height: 10,
                            decoration: BoxDecoration(
                              color: color,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text('${entry.value.key}: ${entry.value.value}'),
                        ],
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Item Quantities (Bar Graph)',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    height: 180,
                    width: double.infinity,
                    child: CustomPaint(
                      painter: _BarGraphPainter(items.take(6).toList()),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

const List<Color> _palette = [
  AppTheme.espressoBrown,
  AppTheme.warmCaramel,
  AppTheme.walnutBrown,
  Color(0xFF8D6E63),
  Color(0xFFD7CCC8),
];

class _PieChartPainter extends CustomPainter {
  final Map<String, int> data;

  _PieChartPainter(this.data);

  @override
  void paint(Canvas canvas, Size size) {
    final total = data.values.fold<int>(0, (sum, v) => sum + v);
    if (total == 0) return;

    final rect = Rect.fromLTWH(0, 0, size.width, size.height);
    var startAngle = -math.pi / 2;
    var index = 0;

    for (final value in data.values) {
      final sweep = (value / total) * 2 * math.pi;
      final paint = Paint()
        ..color = _palette[index % _palette.length]
        ..style = PaintingStyle.fill;
      canvas.drawArc(rect, startAngle, sweep, true, paint);
      startAngle += sweep;
      index++;
    }
  }

  @override
  bool shouldRepaint(covariant _PieChartPainter oldDelegate) => true;
}

class _BarGraphPainter extends CustomPainter {
  final List<StockItem> items;

  _BarGraphPainter(this.items);

  @override
  void paint(Canvas canvas, Size size) {
    if (items.isEmpty) return;
    final maxQty = items.map((e) => e.quantity).reduce(math.max);
    final safeMax = maxQty == 0 ? 1 : maxQty;
    final barWidth = (size.width / items.length) * 0.55;
    final spacing = size.width / items.length;

    for (var i = 0; i < items.length; i++) {
      final ratio = items[i].quantity / safeMax;
      final barHeight = ratio * (size.height - 24);
      final left = i * spacing + (spacing - barWidth) / 2;
      final top = size.height - barHeight - 16;

      final rect = RRect.fromRectAndRadius(
        Rect.fromLTWH(left, top, barWidth, barHeight),
        const Radius.circular(6),
      );
      final paint = Paint()
        ..color = _palette[i % _palette.length]
        ..style = PaintingStyle.fill;
      canvas.drawRRect(rect, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _BarGraphPainter oldDelegate) => true;
}
