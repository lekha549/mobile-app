import 'package:flutter/material.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/utils/responsive.dart';
import '../../../../shared/widgets/category_grid.dart';
import '../../../../shared/widgets/empty_state_view.dart';
import '../../../../shared/widgets/metric_card.dart';
import '../../../../shared/widgets/stock_visuals.dart';
import '../../domain/entities/stock_item.dart';
import '../controllers/stock_controller.dart';
import '../widgets/add_stock_dialog.dart';
import '../widgets/reports_view.dart';
import '../widgets/stock_item_card.dart';
import 'profile_page.dart';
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
        builder: (_) => StockDetailPage(
          item: item,
          controller: widget.controller,
        ),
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
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) =>
                          ReportsPage(items: widget.controller.items),
                    ),
                  );
                },
                icon: const Icon(Icons.bar_chart_rounded),
                tooltip: 'Reports',
              ),
              IconButton(
                onPressed: () => _openNotificationsSheet(context),
                icon: Badge(
                  isLabelVisible: widget.controller.lowStockCount > 0 ||
                      widget.controller.transactions.isNotEmpty,
                  child: const Icon(Icons.notifications_none_rounded),
                ),
                tooltip: 'Notifications',
              ),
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
                      icon: Icon(Icons.home_outlined),
                      selectedIcon: Icon(Icons.home),
                      label: 'Home',
                    ),
                    NavigationDestination(
                      icon: Icon(Icons.inventory_2_outlined),
                      selectedIcon: Icon(Icons.inventory_2),
                      label: 'Inventory',
                    ),
                    NavigationDestination(
                      icon: Icon(Icons.notifications_outlined),
                      selectedIcon: Icon(Icons.notifications),
                      label: 'Alerts',
                    ),
                    NavigationDestination(
                      icon: Icon(Icons.health_and_safety_outlined),
                      selectedIcon: Icon(Icons.health_and_safety),
                      label: 'Safety Guide',
                    ),
                    NavigationDestination(
                      icon: Icon(Icons.person_outline),
                      selectedIcon: Icon(Icons.person),
                      label: 'Profile',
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
                      icon: Icon(Icons.home_outlined),
                      selectedIcon: Icon(Icons.home),
                      label: Text('Home'),
                    ),
                    NavigationRailDestination(
                      icon: Icon(Icons.inventory_2_outlined),
                      selectedIcon: Icon(Icons.inventory_2),
                      label: Text('Inventory'),
                    ),
                    NavigationRailDestination(
                      icon: Icon(Icons.notifications_outlined),
                      selectedIcon: Icon(Icons.notifications),
                      label: Text('Alerts'),
                    ),
                    NavigationRailDestination(
                      icon: Icon(Icons.health_and_safety_outlined),
                      selectedIcon: Icon(Icons.health_and_safety),
                      label: Text('Safety Guide'),
                    ),
                    NavigationRailDestination(
                      icon: Icon(Icons.person_outline),
                      selectedIcon: Icon(Icons.person),
                      label: Text('Profile'),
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

    if (_selectedNavIndex == 3) {
      return _buildSafetyGuideView(context);
    }
    if (_selectedNavIndex == 4) {
      return ProfilePage(controller: widget.controller);
    }

    final isAlertsTab = _selectedNavIndex == 2;
    final items = isAlertsTab
        ? controller.filteredItems
            .where((e) => e.isLowStock || e.quantity == 0)
            .toList()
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
                title: isAlertsTab
                    ? 'Stock Alerts'
                    : _selectedNavIndex == 1
                        ? 'Inventory'
                        : 'Welcome to Stocka',
                subtitle: isAlertsTab
                    ? 'Items below minimum threshold or out of stock.'
                    : 'Curated inventory tracking with warm clarity.',
                icon: isAlertsTab
                    ? Icons.notifications_active_rounded
                    : Icons.inventory_2_rounded,
              ),
              const SizedBox(height: 16),
              if (controller.lowStockCount > 0 && _selectedNavIndex != 2)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Card(
                    color: Theme.of(context).colorScheme.errorContainer,
                    child: ListTile(
                      leading: Icon(
                        Icons.warning_amber_rounded,
                        color: Theme.of(context).colorScheme.onErrorContainer,
                      ),
                      title: Text(
                        '${controller.lowStockCount} item(s) running low on stock',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          color:
                              Theme.of(context).colorScheme.onErrorContainer,
                        ),
                      ),
                      subtitle: Text(
                        'Tap to view low stock alerts',
                        style: TextStyle(
                          color:
                              Theme.of(context).colorScheme.onErrorContainer,
                        ),
                      ),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () => setState(() => _selectedNavIndex = 2),
                    ),
                  ),
                ),
              if (controller.items.any((e) => e.quantity == 0) &&
                  _selectedNavIndex != 2)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Card(
                    color: Theme.of(context).colorScheme.tertiaryContainer,
                    child: ListTile(
                      leading: Icon(
                        Icons.event_busy_rounded,
                        color:
                            Theme.of(context).colorScheme.onTertiaryContainer,
                      ),
                      title: Text(
                        '${controller.items.where((e) => e.quantity == 0).length} expired / soon-to-expire item(s)',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          color: Theme.of(context)
                              .colorScheme
                              .onTertiaryContainer,
                        ),
                      ),
                      subtitle: Text(
                        'Tap to review expiry alerts',
                        style: TextStyle(
                          color: Theme.of(context)
                              .colorScheme
                              .onTertiaryContainer,
                        ),
                      ),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () => setState(() => _selectedNavIndex = 2),
                    ),
                  ),
                ),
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
              CategoryGrid(
                selectedCategory: controller.selectedCategory,
                onSelected: controller.setCategory,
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
                      onDelete: () async {
                        final confirmed = await showDialog<bool>(
                          context: context,
                          builder: (ctx) => AlertDialog(
                            title: const Text('Delete Item'),
                            content: Text(
                                'Are you sure you want to delete "${item.name}"?'),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.of(ctx).pop(false),
                                child: const Text('Cancel'),
                              ),
                              FilledButton(
                                onPressed: () => Navigator.of(ctx).pop(true),
                                child: const Text('Delete'),
                              ),
                            ],
                          ),
                        );
                        if (confirmed == true) {
                          await controller.deleteItem(item.id);
                        }
                      },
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

  void _openNotificationsSheet(BuildContext context) {
    final controller = widget.controller;
    final expiryItems =
        controller.items.where((e) => e.quantity == 0).toList();

    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Notifications',
              style: Theme.of(ctx).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
            ),
            const SizedBox(height: 12),
            if (controller.transactions.isEmpty && expiryItems.isEmpty)
              const Text('You are all caught up — no new notifications.')
            else ...[
              ...controller.transactions.take(3).map(
                    (tx) => ListTile(
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(Icons.sync_alt_rounded),
                      title: Text('Stock Update: ${tx.itemName}'),
                      subtitle: Text('${tx.type} • ${tx.quantity} units'),
                    ),
                  ),
              ...expiryItems.take(3).map(
                    (item) => ListTile(
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(Icons.event_busy_rounded),
                      title: Text('Expiry Reminder: ${item.name}'),
                      subtitle: const Text('Check and restock or remove item'),
                    ),
                  ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildSafetyGuideView(BuildContext context) {
    final guides = [
      (
        'Flood Safety',
        'Move to higher ground, avoid walking or driving through floodwater, and keep emergency water & dry food sealed.',
        Icons.flood_rounded,
        const Color(0xFF1E88E5),
      ),
      (
        'Fire Safety',
        'Stay low under smoke, use stairs instead of elevators, check exits, and keep fire extinguishers accessible.',
        Icons.local_fire_department_rounded,
        const Color(0xFFE53935),
      ),
      (
        'Earthquake Safety',
        'Drop, Cover, and Hold On under sturdy furniture away from windows; shut off gas if you smell a leak.',
        Icons.landslide_rounded,
        const Color(0xFF8D6E63),
      ),
      (
        'First Aid Essentials',
        'Clean wounds with sterile water, apply pressure to bleeding, and keep bandages, antiseptics, and medications stocked.',
        Icons.medical_services_rounded,
        const Color(0xFF43A047),
      ),
    ];

    return ListView.separated(
      key: const ValueKey('safety_guide'),
      padding: Responsive.pagePadding(context),
      itemCount: guides.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final (title, desc, icon, tint) = guides[index];
        return Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: tint.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Icon(icon, color: tint, size: 28),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: Theme.of(context)
                            .textTheme
                            .titleMedium
                            ?.copyWith(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        desc,
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildProfileView(BuildContext context) {
    return ListView(
      key: const ValueKey('profile'),
      padding: Responsive.pagePadding(context),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 28,
                  backgroundColor: Theme.of(context).colorScheme.primary,
                  child: Icon(
                    Icons.person_rounded,
                    color: Theme.of(context).colorScheme.onPrimary,
                    size: 30,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Stocka Manager',
                        style: Theme.of(context)
                            .textTheme
                            .titleMedium
                            ?.copyWith(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Smart Inventory, Safer Communities',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
