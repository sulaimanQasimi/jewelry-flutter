import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../theme/luxury_colors.dart';
import '../empty_state.dart';

/// Reusable luxury list screen with optional search, pagination, and card layout
class LuxuryListScreen<T> extends StatelessWidget {
  final String title;
  final String subtitle;
  final bool loading;
  final String? error;
  final List<T> items;
  final int total;
  final Future<void> Function(bool reset) onRefresh;
  final Widget Function(T item, int index) itemBuilder;
  final String emptyMessage;
  final Widget? searchField;

  const LuxuryListScreen({
    super.key,
    required this.title,
    this.subtitle = '',
    required this.loading,
    this.error,
    required this.items,
    required this.total,
    required this.onRefresh,
    required this.itemBuilder,
    this.emptyMessage = 'موردی یافت نشد',
    this.searchField,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: LuxuryColors.textOnDark,
                    ),
              ),
              if (subtitle.isNotEmpty) ...[
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: LuxuryColors.softChampagne.withOpacity(0.8),
                      ),
                ),
              ],
            ],
          ),
        ).animate().fadeIn(duration: 300.ms).slideY(begin: -0.05, end: 0, curve: Curves.easeOut),
        if (searchField != null) ...[
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: searchField,
          ),
          const SizedBox(height: 16),
        ],
        Expanded(
          child: _buildContent(context),
        ),
      ],
    );
  }

  Widget _buildContent(BuildContext context) {
    if (loading && items.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }
    if (error != null && items.isEmpty) {
      return Center(child: Text(error!));
    }
    if (items.isEmpty) {
      return EmptyState(
        icon: Icons.inbox_outlined,
        message: emptyMessage,
        actionLabel: 'تلاش مجدد',
        onAction: () { onRefresh(true); },
      );
    }
    return RefreshIndicator(
      onRefresh: () => onRefresh(true),
      child: ListView.builder(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: items.length + (_hasMore ? 1 : 0),
        itemBuilder: (context, i) {
          if (i == items.length) {
            onRefresh(false);
            return const Padding(
              padding: EdgeInsets.all(16),
              child: Center(child: CircularProgressIndicator()),
            );
          }
          return itemBuilder(items[i], i);
        },
      ),
    );
  }

  bool get _hasMore => items.length < total;
}
