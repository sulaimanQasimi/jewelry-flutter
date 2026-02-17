import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';
import '../providers/app_provider.dart';
import '../services/api/transaction_api.dart';
import '../theme/luxury_colors.dart';

class ReportScreen extends StatefulWidget {
  final bool inShell;

  const ReportScreen({super.key, this.inShell = false});

  @override
  State<ReportScreen> createState() => _ReportScreenState();
}

class _ReportScreenState extends State<ReportScreen> {
  late final TextEditingController _dateFromController;
  late final TextEditingController _dateToController;
  SaleReportResponse? _data;
  bool _loading = false;
  String? _error;
  bool _showProducts = false;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _dateToController = TextEditingController(text: _formatDate(now));
    _dateFromController = TextEditingController(text: _formatDate(now.subtract(const Duration(days: 30))));
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  @override
  void dispose() {
    _dateFromController.dispose();
    _dateToController.dispose();
    super.dispose();
  }

  String _formatDate(DateTime d) => '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  String _formatNum(num? n) => n != null ? n.toStringAsFixed(0) : '0';

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final auth = context.read<AuthProvider>();
      final res = await AppProvider.transactionApi(auth).getSaleReport(
        dateFrom: _dateFromController.text.trim(),
        dateTo: _dateToController.text.trim(),
      );
      if (res.success) {
        setState(() {
          _data = res;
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

  @override
  Widget build(BuildContext context) {
    final body = SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'گزارشات',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: LuxuryColors.textOnDark,
                ),
          ),
          const SizedBox(height: 4),
          Text(
            'گزارش فروش بر اساس بازه تاریخی',
            style: TextStyle(color: LuxuryColors.softChampagne.withOpacity(0.8)),
          ),
          const SizedBox(height: 24),
          Card(
            elevation: 4,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'فیلتر بازه زمانی',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: LuxuryColors.textOnDark,
                        ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('از تاریخ', style: TextStyle(color: LuxuryColors.textSecondary, fontSize: 12)),
                            TextField(
                              controller: _dateFromController,
                              decoration: InputDecoration(
                                hintText: 'YYYY-MM-DD',
                                filled: true,
                                fillColor: LuxuryColors.champagneFill(0.15),
                                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('تا تاریخ', style: TextStyle(color: LuxuryColors.textSecondary, fontSize: 12)),
                            TextField(
                              controller: _dateToController,
                              decoration: InputDecoration(
                                hintText: 'YYYY-MM-DD',
                                filled: true,
                                fillColor: LuxuryColors.champagneFill(0.15),
                                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _loading ? null : _load,
                      child: Text(_loading ? 'در حال بارگذاری...' : 'بارگذاری گزارش'),
                    ),
                  ),
                ],
              ),
            ),
          ).animate().fadeIn().slideY(begin: -0.02, end: 0, curve: Curves.easeOut),
          if (_error != null) ...[
            const SizedBox(height: 16),
            Card(
              color: Colors.red.withOpacity(0.2),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Text(_error!, style: const TextStyle(color: Colors.red)),
              ),
            ),
          ],
          if (_data != null && _error == null) ...[
            const SizedBox(height: 24),
            _buildSummaryCard(),
            if (_data!.products.isNotEmpty) ...[
              const SizedBox(height: 16),
              _buildProductsSection(),
            ],
            if (_data!.totalProducts == 0)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Center(
                    child: Text(
                      'در این بازه زمانی فروشی ثبت نشده است',
                      style: TextStyle(color: LuxuryColors.textSecondary),
                    ),
                  ),
                ),
              ),
          ],
        ],
      ),
    );

    if (widget.inShell) return body;
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(title: const Text('گزارشات')),
        body: body,
      ),
    );
  }

  Widget _buildSummaryCard() {
    final d = _data!;
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'خلاصه فروش',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: LuxuryColors.textOnDark,
                  ),
            ),
            Text(
              'از ${_dateFromController.text} تا ${_dateToController.text}',
              style: TextStyle(color: LuxuryColors.textSecondary, fontSize: 13),
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                _StatChip('تعداد محصولات', _formatNum(d.totalProducts)),
                _StatChip('وزن کل (گرم)', _formatNum(d.totalGram)),
                _StatChip('مبلغ کل', '${_formatNum(d.totalAmount)} افغانی'),
                _StatChip('باقی‌مانده', '${_formatNum(d.remainAmount)} افغانی'),
                _StatChip('تخفیف', '${_formatNum(d.totalDiscount)} افغانی'),
              ],
            ),
          ],
        ),
      ),
    ).animate().fadeIn(delay: 100.ms).slideY(begin: 0.03, end: 0, curve: Curves.easeOut);
  }

  Widget _buildProductsSection() {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        onTap: () => setState(() => _showProducts = !_showProducts),
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'لیست محصولات فروخته شده (${_data!.products.length})',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: LuxuryColors.textOnDark,
                        ),
                  ),
                  Icon(_showProducts ? Icons.expand_less : Icons.expand_more),
                ],
              ),
              if (_showProducts) ...[
                const SizedBox(height: 12),
                ..._data!.products.asMap().entries.map((e) {
                  final p = e.value;
                  final price = p.price is Map ? (p.price as Map)['price'] : null;
                  final currency = p.price is Map ? (p.price as Map)['currency'] : '';
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(p.name ?? '—'),
                        Text(p.barcode ?? '—', style: const TextStyle(fontFamily: 'monospace')),
                        Text('${_formatNum(p.gram)}g'),
                        Text('${_formatNum(price)} $currency'),
                      ],
                    ),
                  );
                }),
              ],
            ],
          ),
        ),
      ),
    ).animate().fadeIn(delay: 150.ms).slideY(begin: 0.03, end: 0, curve: Curves.easeOut);
  }
}

class _StatChip extends StatelessWidget {
  final String label;
  final String value;

  const _StatChip(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: LuxuryColors.metallicGold.withOpacity(0.15),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: TextStyle(color: LuxuryColors.textSecondary, fontSize: 12)),
          Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        ],
      ),
    );
  }
}
