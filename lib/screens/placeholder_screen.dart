import 'package:flutter/material.dart';

import '../theme/luxury_colors.dart';

/// Placeholder screen for nav items not yet implemented
class PlaceholderScreen extends StatelessWidget {
  final String title;
  final IconData icon;

  const PlaceholderScreen({
    super.key,
    required this.title,
    this.icon = Icons.diamond_outlined,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 80,
            color: LuxuryColors.metallicGold.withOpacity(0.5),
          ),
          const SizedBox(height: 24),
          Text(
            title,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: LuxuryColors.softChampagne.withOpacity(0.9),
                ),
          ),
          const SizedBox(height: 8),
          Text(
            'به زودی',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: LuxuryColors.softChampagne.withOpacity(0.6),
                ),
          ),
        ],
      ),
    );
  }
}
