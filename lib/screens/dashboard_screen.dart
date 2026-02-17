import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';

import '../providers/auth_provider.dart';
import '../providers/app_provider.dart';
import '../models/dashboard_stats.dart';
import '../theme/app_colors.dart';
import '../utils/responsive.dart';
import '../utils/animation_extensions.dart';
import '../widgets/stat_card.dart';
import '../widgets/loading_skeleton.dart';

class DashboardScreen extends StatefulWidget {
  final bool inShell;

  const DashboardScreen({super.key, this.inShell = false});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  DashboardStats? _stats;
  List<DayData> _last7Days = [];
  List<SalesByType> _salesByType = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final auth = context.read<AuthProvider>();
      final res = await AppProvider.dashboardApi(auth).getStats();
      if (res.success && res.stats != null) {
        setState(() {
          _stats = res.stats;
          _last7Days = res.last7Days;
          _salesByType = res.salesByType;
          _loading = false;
        });
      } else {
        setState(() {
          _error = res.message ?? 'خطا در بارگذاری';
          _loading = false;
        });
      }
    } catch (_) {
      setState(() {
        _error = 'خطا در اتصال به سرور';
        _loading = false;
      });
    }
  }

  String _fmt(int n) => n.toString().replaceAllMapped(
        RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
        (m) => '${m[1]},',
      );

  Widget _buildBody() {
    if (_loading) {
      return _buildLoadingState();
    }
    if (_error != null) {
      return Center(child: Text(_error!));
    }
    return RefreshIndicator(
      onRefresh: _load,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildStatCards(),
          const SizedBox(height: 24),
          if (_last7Days.isNotEmpty) _buildChart(),
          const SizedBox(height: 24),
                    if (_salesByType.isNotEmpty) _buildPieChart(),
        ],
      ),
    );
  }

  Widget _buildLoadingState() {
    final count = Responsive.dashboardCrossAxisCount(context);
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        GridView.count(
          crossAxisCount: count,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 1.4,
          children: List.generate(4, (_) => const StatCardSkeleton()),
        ),
      ],
    );
  }

  Widget _buildStatCards() {
    if (_stats == null) return const SizedBox.shrink();
    final s = _stats!;
    final count = Responsive.dashboardCrossAxisCount(context);
    final cards = [
      StatCard(label: 'فروش امروز', value: _fmt(s.todaySales), icon: Icons.trending_up, color: AppColors.sales),
      StatCard(label: 'باقی‌مانده امروز', value: _fmt(s.todayRemaining), icon: Icons.account_balance_wallet, color: AppColors.remaining),
      StatCard(label: 'محصولات موجود', value: _fmt(s.productsAvailable), icon: Icons.inventory_2, color: AppColors.inventory),
      StatCard(label: 'محصولات فروخته شده', value: _fmt(s.productsSold), icon: Icons.sell, color: AppColors.sold),
    ];
    return GridView.count(
      crossAxisCount: count,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 12,
      crossAxisSpacing: 12,
      childAspectRatio: 1.4,
      children: cards.asMap().entries.map<Widget>((e) => e.value.fadeScaleIn(index: e.key)).toList(),
    );
  }

  Widget _buildChart() {
    final spots = _last7Days
        .asMap()
        .entries
        .map((e) => FlSpot(e.key.toDouble(), e.value.total.toDouble()))
        .toList();
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('فروش ۷ روز گذشته', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 16),
            SizedBox(
              height: 200,
              child: LineChart(
                LineChartData(
                  gridData: const FlGridData(show: true),
                  titlesData: FlTitlesData(
                    leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: true, reservedSize: 32)),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (v, meta) {
                          final i = v.toInt();
                          if (i < 0 || i >= _last7Days.length) return const SizedBox.shrink();
                          return Text(
                            _last7Days[i].date.length >= 5
                                ? _last7Days[i].date.substring(5)
                                : _last7Days[i].date,
                            style: const TextStyle(fontSize: 10),
                          );
                        },
                      ),
                    ),
                    topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  ),
                  borderData: FlBorderData(show: true),
                  lineBarsData: [
                    LineChartBarData(
                      spots: spots,
                      isCurved: true,
                      color: AppColors.primary,
                      barWidth: 2,
                      dotData: const FlDotData(show: true),
                      belowBarData: BarAreaData(show: true, color: AppColors.primary.withOpacity(0.2)),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    ).animate().fadeIn(duration: 400.ms).slideY(begin: 0.05, end: 0, curve: Curves.easeOut);
  }

  Widget _buildPieChart() {
    final colors = [
      AppColors.primary,
      AppColors.inventory,
      AppColors.sales,
      AppColors.sold,
      AppColors.remaining,
      Colors.pink,
    ];
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('فروش بر اساس نوع', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 16),
            SizedBox(
              height: 200,
              child: PieChart(
                PieChartData(
                  sections: _salesByType.asMap().entries.map((e) {
                    return PieChartSectionData(
                      value: e.value.value.toDouble(),
                      title: e.value.label,
                      color: colors[e.key % colors.length],
                      radius: 60,
                    );
                  }).toList(),
                  sectionsSpace: 2,
                  centerSpaceRadius: 0,
                ),
              ),
            ),
          ],
        ),
      ),
    ).animate().fadeIn(duration: 400.ms, delay: 100.ms).slideY(begin: 0.05, end: 0, curve: Curves.easeOut);
  }

  @override
  Widget build(BuildContext context) {
    if (widget.inShell) {
      return _buildBody();
    }
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('داشبورد'),
          actions: [
            IconButton(
              icon: const Icon(Icons.logout),
              onPressed: () async {
                await context.read<AuthProvider>().logout();
                if (mounted) {
                  Navigator.of(context).pushReplacementNamed('/login');
                }
              },
            ),
          ],
        ),
        body: _buildBody(),
      ),
    );
  }
}
