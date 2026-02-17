import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';
import '../providers/app_provider.dart';
import '../models/daily_transaction.dart';
import '../theme/app_colors.dart';
import '../utils/animation_extensions.dart';
import '../widgets/empty_state.dart';

class DailyReportScreen extends StatefulWidget {
  final bool inShell;

  const DailyReportScreen({super.key, this.inShell = false});

  @override
  State<DailyReportScreen> createState() => _DailyReportScreenState();
}

class _DailyReportScreenState extends State<DailyReportScreen> {
  List<DailyTransaction> _transactions = [];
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
      final res = await AppProvider.transactionApi(auth).getDailyReport();
      if (res.success) {
        setState(() {
          _transactions = res.daily;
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

  String _fmt(num n) => n.toString().replaceAllMapped(
        RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
        (m) => '${m[1]},',
      );

  Widget _buildSummaryCard() {
    final total = _transactions.fold<double>(0, (s, t) => s + t.totalAmount);
    final paid = _transactions.fold<double>(0, (s, t) => s + t.paidAmount);
    final remaining = _transactions.fold<double>(0, (s, t) => s + t.remainingAmount);

    return Card(
      elevation: 4,
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _summaryItem('مبلغ کل', _fmt(total), AppColors.primary),
            _summaryItem('پرداخت شده', _fmt(paid), AppColors.sales),
            _summaryItem('باقی‌مانده', _fmt(remaining), AppColors.remaining),
          ],
        ),
      ),
    ).animate().fadeIn(duration: 400.ms).slideY(begin: 0.05, end: 0, curve: Curves.easeOut);
  }

  Widget _summaryItem(String label, String value, Color color) {
    return Column(
      children: [
        Text(
          value,
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
                color: color,
              ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.textSecondary),
        ),
      ],
    );
  }

  Widget _buildTransactionCard(DailyTransaction t, int index) {
    return Card(
      elevation: 4,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          leading: CircleAvatar(
            backgroundColor: AppColors.primary.withOpacity(0.2),
            child: Icon(Icons.person, color: AppColors.primary),
          ),
          title: Text(
            t.customerName ?? 'مشتری',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
          ),
          subtitle: Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              'مبلغ کل: ${_fmt(t.totalAmount)} | پرداخت: ${_fmt(t.paidAmount)} | باقی: ${_fmt(t.remainingAmount)}',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.textSecondary),
            ),
          ),
          children: [
            if (t.customerPhone != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Row(
                  children: [
                    const Icon(Icons.phone, size: 18, color: AppColors.textSecondary),
                    const SizedBox(width: 8),
                    Text('تلفن: ${t.customerPhone}'),
                  ],
                ),
              ),
            if (t.bellNumber != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  children: [
                    const Icon(Icons.receipt, size: 18, color: AppColors.textSecondary),
                    const SizedBox(width: 8),
                    Text('شماره بل: ${t.bellNumber}'),
                  ],
                ),
              ),
            ...t.products.map(
              (p) => Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Row(
                  children: [
                    Icon(Icons.diamond_outlined, size: 16, color: AppColors.primary.withOpacity(0.8)),
                    const SizedBox(width: 8),
                    Text('${p.name ?? "-"} | ${p.gram ?? 0} گرم | ${p.karat ?? 0} عیار'),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    ).fadeSlideIn(index: index);
  }

  Widget _buildBody() {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_error != null) {
      return Center(child: Text(_error!));
    }
    if (_transactions.isEmpty) {
      return EmptyState(
        icon: Icons.receipt_long_outlined,
        message: 'تراکنشی امروز ثبت نشده',
        actionLabel: 'تلاش مجدد',
        onAction: _load,
      );
    }
    return RefreshIndicator(
      onRefresh: _load,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildSummaryCard(),
          ..._transactions.asMap().entries.map((e) => _buildTransactionCard(e.value, e.key)),
        ],
      ),
    );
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
          title: const Text('گزارش روزانه'),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => Navigator.pop(context),
          ),
        ),
        body: _buildBody(),
      ),
    );
  }
}
