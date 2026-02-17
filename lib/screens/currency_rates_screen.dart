import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/currency_rate.dart';
import '../providers/auth_provider.dart';
import '../providers/app_provider.dart';
import '../theme/luxury_colors.dart';
import '../widgets/data_table_widget.dart';
import '../widgets/forms/currency_rate_form_dialog.dart';

class CurrencyRatesScreen extends StatefulWidget {
  final bool inShell;

  const CurrencyRatesScreen({super.key, this.inShell = false});

  @override
  State<CurrencyRatesScreen> createState() => _CurrencyRatesScreenState();
}

class _CurrencyRatesScreenState extends State<CurrencyRatesScreen> {
  List<CurrencyRate> _rates = [];
  int _total = 0;
  int _page = 1;
  final int _limit = 10;
  bool _loading = true;
  String? _error;
  String _dateFrom = '';
  String _dateTo = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load({bool reset = false, int? page}) async {
    if (!reset && page == null && _loading) return;
    if (page != null) _page = page;
    else if (reset) _page = 1;
    else _page++;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final auth = context.read<AuthProvider>();
      final res = await AppProvider.currencyRateApi(auth).getList(
        page: _page,
        limit: _limit,
        dateFrom: _dateFrom.isEmpty ? null : _dateFrom,
        dateTo: _dateTo.isEmpty ? null : _dateTo,
      );
      if (res.success) {
        setState(() {
          _rates = (reset || page != null) ? res.data : [..._rates, ...res.data];
          _total = res.total;
          _loading = false;
        });
      } else {
        setState(() {
          _error = 'خطا در بارگذاری';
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

  void _openCreate() {
    CurrencyRateFormDialog.showCreate(context, () => _load(reset: true));
  }

  void _openEdit(CurrencyRate r) {
    CurrencyRateFormDialog.showEdit(
      context,
      id: r.id,
      date: r.date,
      usdToAfn: r.usdToAfn,
      onSuccess: () => _load(reset: true),
    );
  }

  void _resetFilters() {
    setState(() {
      _dateFrom = '';
      _dateTo = '';
    });
    _load(reset: true);
  }

  @override
  Widget build(BuildContext context) {
    final body = Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'نرخ ارز',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: LuxuryColors.textOnDark,
                          ),
                    ),
                    Text(
                      'تاریخچه نرخ دلار به افغانی',
                      style: TextStyle(color: LuxuryColors.textSecondary, fontSize: 13),
                    ),
                  ],
                ),
              ),
              FilledButton.icon(
                onPressed: _openCreate,
                icon: const Icon(Icons.add),
                label: const Text('افزودن نرخ ارز'),
                style: FilledButton.styleFrom(
                  backgroundColor: LuxuryColors.metallicGold,
                  foregroundColor: LuxuryColors.deepBlack,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 12,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.end,
            children: [
              SizedBox(
                width: 160,
                child: TextField(
                  decoration: InputDecoration(
                    labelText: 'از تاریخ',
                    hintText: 'YYYY-MM-DD',
                    filled: true,
                    fillColor: LuxuryColors.champagneFill(0.15),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                  ),
                  onChanged: (v) {
                    _dateFrom = v;
                    _load(reset: true);
                  },
                ),
              ),
              SizedBox(
                width: 160,
                child: TextField(
                  decoration: InputDecoration(
                    labelText: 'تا تاریخ',
                    hintText: 'YYYY-MM-DD',
                    filled: true,
                    fillColor: LuxuryColors.champagneFill(0.15),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                  ),
                  onChanged: (v) {
                    _dateTo = v;
                    _load(reset: true);
                  },
                ),
              ),
              TextButton(
                onPressed: _resetFilters,
                child: const Text('پاک کردن فیلتر'),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Expanded(
            child: _error != null && _rates.isEmpty
                ? Center(child: Text(_error!, style: const TextStyle(color: Colors.red)))
                : DataTableWidget<CurrencyRate>(
                    columns: [
                      DataColumnDef(
                        key: 'id',
                        label: '#',
                        cellBuilder: (r) => Text('${r.id}', style: TextStyle(color: LuxuryColors.textOnDark)),
                      ),
                      DataColumnDef(
                        key: 'date',
                        label: 'تاریخ',
                        cellBuilder: (r) => Text(r.date, style: TextStyle(color: LuxuryColors.textOnDark)),
                      ),
                      DataColumnDef(
                        key: 'usdToAfn',
                        label: 'نرخ دالر به افغانی',
                        cellBuilder: (r) => Text(
                          r.usdToAfn.toStringAsFixed(0),
                          style: TextStyle(color: LuxuryColors.textOnDark),
                        ),
                      ),
                      DataColumnDef(
                        key: 'actions',
                        label: 'عملیات',
                        cellBuilder: (r) => TextButton(
                          onPressed: () => _openEdit(r),
                          child: const Text('ویرایش'),
                        ),
                      ),
                    ],
                    data: _rates,
                    loading: _loading,
                    emptyMessage: 'نرخی یافت نشد',
                    page: _page,
                    limit: _limit,
                    total: _total,
                    onPageChange: (p) {
                      setState(() => _page = p);
                      _load(page: p);
                    },
                  ),
          ),
        ],
      ),
    );

    if (widget.inShell) return body;
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(title: const Text('نرخ ارز')),
        body: body,
      ),
    );
  }
}
