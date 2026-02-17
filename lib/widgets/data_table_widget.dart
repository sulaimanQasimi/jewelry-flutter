import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

import '../theme/app_colors.dart';

/// Column definition for DataTableWidget
class DataColumnDef<T> {
  final String key;
  final String label;
  final Widget Function(T row) cellBuilder;

  const DataColumnDef({
    required this.key,
    required this.label,
    required this.cellBuilder,
  });
}

/// Reusable data table with M3 dark styling
class DataTableWidget<T> extends StatelessWidget {
  final List<DataColumnDef<T>> columns;
  final List<T> data;
  final String Function(T)? keySelector;
  final bool loading;
  final String emptyMessage;
  final int? page;
  final int? limit;
  final int? total;
  final void Function(int)? onPageChange;
  final void Function(int)? onLimitChange;

  const DataTableWidget({
    super.key,
    required this.columns,
    required this.data,
    this.keySelector,
    this.loading = false,
    this.emptyMessage = 'موردی یافت نشد',
    this.page,
    this.limit,
    this.total,
    this.onPageChange,
    this.onLimitChange,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppColors.outline.withOpacity(0.2),
          width: 1,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: DataTable(
                headingRowColor: WidgetStateProperty.all(
                  AppColors.primaryContainer.withOpacity(0.3),
                ),
                headingTextStyle: TextStyle(
                  color: colorScheme.onSurface,
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                ),
                dataRowColor: WidgetStateProperty.resolveWith((states) {
                  if (states.contains(WidgetState.hovered)) {
                    return AppColors.surfaceContainerHighest;
                  }
                  return Colors.transparent;
                }),
                dataTextStyle: TextStyle(
                  color: colorScheme.onSurface,
                  fontSize: 13,
                ),
                columns: columns
                    .map((c) => DataColumn(
                          label: Text(c.label),
                          numeric: false,
                        ))
                    .toList(),
                rows: _buildRows(context, colorScheme),
              ),
            ),
          ),
          if (page != null && limit != null && total != null && total! > 0) ...[
            Divider(height: 1, color: AppColors.outline.withOpacity(0.2)),
            _buildPagination(context),
          ],
        ],
      ),
    );
  }

  List<DataRow> _buildRows(BuildContext context, ColorScheme colorScheme) {
    if (loading) {
      return List.generate(
        5,
        (index) => DataRow(
          cells: List.generate(
            columns.length,
            (_) => DataCell(
              _ShimmerSkeleton(
                width: 80 + (index % 3) * 20,
                height: 16,
              ),
            ),
          ),
        ),
      );
    }
    if (data.isEmpty) {
      return [
        DataRow(
          cells: List.generate(
            columns.length,
            (i) => DataCell(
              i == 0
                  ? Padding(
                      padding: const EdgeInsets.all(32),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.inbox_outlined,
                            size: 48,
                            color: colorScheme.onSurfaceVariant.withOpacity(0.5),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            emptyMessage,
                            style: TextStyle(
                              color: colorScheme.onSurfaceVariant,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    )
                  : const SizedBox.shrink(),
            ),
          ),
        ),
      ];
    }
    return data.asMap().entries.map((entry) {
      final index = entry.key;
      final row = entry.value;
      final rowColor = index.isEven
          ? Colors.transparent
          : AppColors.surfaceContainer.withOpacity(0.5);
      return DataRow(
        color: WidgetStateProperty.all(rowColor),
        cells: columns
            .map((col) => DataCell(
                  col.cellBuilder(row),
                ))
            .toList(),
      );
    }).toList();
  }

  Widget _buildPagination(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final totalPages = (total! / limit!).ceil();
    final hasPrev = page! > 1;
    final hasNext = page! < totalPages;
    final start = (page! - 1) * limit! + 1;
    final end = (start + limit! - 1).clamp(0, total!);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            'نمایش $start–$end از $total',
            style: TextStyle(
              color: colorScheme.onSurfaceVariant,
              fontSize: 12,
            ),
          ),
          Row(
            children: [
              IconButton(
                icon: const Icon(Icons.first_page),
                onPressed: hasPrev && page! > 1
                    ? () => onPageChange?.call(1)
                    : null,
                color: colorScheme.primary,
              ),
              IconButton(
                icon: const Icon(Icons.chevron_right),
                onPressed: hasPrev ? () => onPageChange?.call(page! - 1) : null,
                color: colorScheme.primary,
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Text(
                  'صفحه $page از $totalPages',
                  style: TextStyle(
                    color: colorScheme.onSurfaceVariant,
                    fontSize: 12,
                  ),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.chevron_left),
                onPressed: hasNext ? () => onPageChange?.call(page! + 1) : null,
                color: colorScheme.primary,
              ),
              IconButton(
                icon: const Icon(Icons.last_page),
                onPressed: hasNext && page! < totalPages
                    ? () => onPageChange?.call(totalPages)
                    : null,
                color: colorScheme.primary,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ShimmerSkeleton extends StatelessWidget {
  final double width;
  final double height;

  const _ShimmerSkeleton({required this.width, required this.height});

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: AppColors.surfaceContainer,
      highlightColor: AppColors.surfaceContainerHighest,
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: AppColors.surfaceContainer,
          borderRadius: BorderRadius.circular(4),
        ),
      ),
    );
  }
}
