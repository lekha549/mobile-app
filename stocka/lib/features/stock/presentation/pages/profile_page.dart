import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';
import '../controllers/stock_controller.dart';

/// Profile page for Stocka displaying user photo and personal details.
class ProfilePage extends StatelessWidget {
  final StockController controller;

  const ProfilePage({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return ListView(
      key: const ValueKey('profile'),
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                CircleAvatar(
                  radius: 42,
                  backgroundColor: AppTheme.espressoBrown,
                  child: const Icon(
                    Icons.person_rounded,
                    color: AppTheme.creamBackground,
                    size: 46,
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  'Stocka Manager',
                  style: textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: AppTheme.espressoBrown,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Smart Inventory, Safer Communities',
                  style: textTheme.bodySmall?.copyWith(
                    color: AppTheme.walnutBrown,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Personal Details',
                  style: textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 10),
                const ListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(Icons.email_outlined),
                  title: Text('Email'),
                  subtitle: Text('manager@stocka.app'),
                ),
                const ListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(Icons.phone_outlined),
                  title: Text('Phone'),
                  subtitle: Text('+1 234 567 8900'),
                ),
                const ListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(Icons.location_on_outlined),
                  title: Text('Community Hub'),
                  subtitle: Text('Central Relief Warehouse'),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
