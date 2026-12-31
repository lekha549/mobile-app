import 'package:flutter/material.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/utils/responsive.dart';
import '../../../../shared/widgets/empty_state_view.dart';
import '../../../../shared/widgets/metric_card.dart';
import '../../../../shared/widgets/stock_visuals.dart';
import '../../domain/entities/stock_item.dart';
import '../controllers/stock_controller.dart';
import '../widgets/add_stock_dialog.dart';
import '../widgets/stock_item_card.dart';
import 'stock_detail_page.dart';

/// Responsive Material 3 dashboard for Stocka.
class StockDashboardPage extends StatefulWidget {
  final StockController controller;

  const StockDashboardPage({super.key, required this.controller});

  @override
  State<StockDashboardPage> createState() => _StockDashboardPageState();
}

class _StockDashboardPageState extends State<StockDashboardPage> {
  int _selectedNavIndex = 0;

  @override
  void initState() {
    super.initState();
    widget.controller.loadItems();
  }

  Future<void> _openAddDialog() async {
    final newItem = await showDialog<StockItem>(
      context: context,
      builder: (_) => const AddStockDialog(),
    );
    if (newItem != null) {
      await widget.controller.addItem(newItem);
    }
  }

  void _openDetail(StockItem item) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => StockDetailPage(item: item),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = Responsive.isMobile(context);

    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        return Scaffold(
          appBar: AppBar(
            title: const Row(
              children: [
                Icon(Icons.storefront_rounded),
                SizedBox(width: 10),
                Text(AppConstants.appName),
              ],
            ),
            actions: [
              IconButton(
                onPressed: widget.controller.loadItems,
                icon: const Icon(Icons.refresh_rounded),
                tooltip: 'Refresh inventory',
              ),
            ],
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: _openAddDialog,
            icon: const Icon(Icons.add_rounded),
            label: const Text('Add Stock'),
          ),
          bottomNavigationBar: isMobile
              ? NavigationBar(
                  selectedIndex: _selectedNavIndex,
                  onDestinationSelected: (i) =>
                      setState(() => _selectedNavIndex = i),
                  destinations: const [
                    NavigationDestination(
                      icon: Icon(Icons.inventory_2_outlined),
                      selectedIcon: Icon(Icons.inventory_2),
                      label: 'Inventory',
                    ),
                    NavigationDestination(
                      icon: Icon(Icons.warning_amber_outlined),
                      selectedIcon: Icon(Icons.warning_amber),
                      label: 'Low Stock',
                    ),
                  ],
                )
              : null,
          body: Row(
            children: [
              if (!isMobile)
                NavigationRail(
                  selectedIndex: _selectedNavIndex,
                  onDestinationSelected: (i) =>
                      setState(() => _selectedNavIndex = i),
                  labelType: NavigationRailLabelType.all,
                  destinations: const [
                    NavigationRailDestination(
                      icon: Icon(Icons.inventory_2_outlined),
                      selectedIcon: Icon(Icons.inventory_2),
                      label: Text('Inventory'),
                    ),
                    NavigationRailDestination(
                      icon: Icon(Icons.warning_amber_outlined),
                      selectedIcon: Icon(Icons.warning_amber),
                      label: Text('Low Stock'),
                    ),
                  ],
                ),
              Expanded(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 280),
                  child: _buildBody(context),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildBody(BuildContext context) {
    final controller = widget.controller;
    if (controller.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    final isLowStockTab = _selectedNavIndex == 1;
    final items = isLowStockTab
        ? controller.filteredItems.where((e) => e.isLowStock).toList()
        : controller.filteredItems;

    final columns = Responsive.gridColumns(context);

    return CustomScrollView(
      key: ValueKey(_selectedNavIndex),
      slivers: [
        SliverPadding(
          padding: Responsive.pagePadding(context),
          sliver: SliverList.list(
            children: [
              StockHeroBanner(
                title: isLowStockTab
                    ? 'Low Stock Attention'
                    : 'Welcome to Stocka',
                subtitle: isLowStockTab
                    ? 'Items below minimum threshold that need restocking.'
                    : 'Curated inventory tracking with warm clarity.',
                icon: isLowStockTab
                    ? Icons.warning_amber_rounded
                    : Icons.inventory_2_rounded,
              ),
              const SizedBox(height: 16),
              _buildMetricsRow(context, controller),
              const SizedBox(height: 16),
              _buildRecentActivities(context, controller),
              const SizedBox(height: 16),
              TextField(
                onChanged: controller.setSearchQuery,
                decoration: const InputDecoration(
                  hintText: 'Search by item name or SKU...',
                  prefixIcon: Icon(Icons.search_rounded),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                height: 40,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: controller.categories.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 8),
                  itemBuilder: (context, index) {
                    final category = controller.categories[index];
                    return FilterChip(
                      label: Text(category),
                      selected: controller.selectedCategory == category,
                      onSelected: (_) => controller.setCategory(category),
                    );
                  },
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
        if (items.isEmpty)
          SliverFillRemaining(
            hasScrollBody: false,
            child: EmptyStateView(
              icon: Icons.inventory_2_outlined,
              title: 'No stock items found',
              subtitle: 'Try adjusting your search or add a new stock item.',
              action: FilledButton.icon(
                onPressed: _openAddDialog,
                icon: const Icon(Icons.add_rounded),
                label: const Text('Add Stock'),
              ),
            ),
          )
        else
          SliverPadding(
            padding: Responsive.pagePadding(context).copyWith(top: 0),
            sliver: SliverGrid(
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: columns,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                mainAxisExtent: 176,
              ),
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  final item = items[index];
                  return TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0.94, end: 1.0),
                    duration: Duration(milliseconds: 220 + (index * 40)),
                    curve: Curves.easeOutCubic,
                    builder: (context, scale, child) => Transform.scale(
                      scale: scale,
                      child: child,
                    ),
                    child: StockItemCard(
                      item: item,
                      onTap: () => _openDetail(item),
                      onIncrement: () => controller.adjustQuantity(item, 1),
                      onDecrement: () => controller.adjustQuantity(item, -1),
                      onDelete: () => controller.deleteItem(item.id),
                    ),
                  );
                },
                childCount: items.length,
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildMetricsRow(BuildContext context, StockController controller) {
    final colorScheme = Theme.of(context).colorScheme;
    final availableCount =
        controller.items.where((item) => item.quantity > 0).length;
    final expiredCount =
        controller.items.where((item) => item.quantity == 0).length;

    final cards = [
      MetricCard(
        title: 'Total Stock',
        value: '${controller.totalUnits}',
        icon: Icons.widgets_outlined,
      ),
      MetricCard(
        title: 'Available Items',
        value: '$availableCount',
        icon: Icons.check_circle_outline_rounded,
        accentColor: colorScheme.secondary,
      ),
      MetricCard(
        title: 'Low Stock',
        value: '${controller.lowStockCount}',
        icon: Icons.warning_amber_rounded,
        accentColor: colorScheme.error,
      ),
      MetricCard(
        title: 'Expired Items',
        value: '$expiredCount',
        icon: Icons.event_busy_rounded,
        accentColor: colorScheme.tertiary,
      ),
    ];

    if (Responsive.isMobile(context)) {
      return GridView.count(
        crossAxisCount: 2,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
        childAspectRatio: 1.55,
        children: cards,
      );
    }

    return Row(
      children: cards
          .map((c) => Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(right: 12),
                  child: c,
                ),
              ))
          .toList(),
    );
  }

  Widget _buildRecentActivities(
      BuildContext context, StockController controller) {
    final recentItems = [...controller.items]
      ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    final topRecent = recentItems.take(3).toList();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.history_rounded,
                  size: 20,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(width: 8),
                Text(
                  'Recent Activities',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            if (topRecent.isEmpty)
              Text(
                'No recent stock activity yet.',
                style: Theme.of(context).textTheme.bodyMedium,
              )
            else
              ...topRecent.map(
                (item) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    children: [
                      const Icon(Icons.fiber_manual_record, size: 8),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          '${item.name} (${item.quantity} ${item.unit})',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Text(
                        item.isLowStock ? 'Low Stock' : 'Updated',
                        style: Theme.of(context).textTheme.labelSmall,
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
