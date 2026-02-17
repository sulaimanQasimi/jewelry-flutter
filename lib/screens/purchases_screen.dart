import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/purchase.dart';
import '../providers/auth_provider.dart';
import '../providers/app_provider.dart';
import '../theme/luxury_colors.dart';
import '../widgets/data_table_widget.dart';

class PurchasesScreen extends StatefulWidget {
  final bool inShell;

  const PurchasesScreen({super.key, this.inShell = false});

  @override
  State<PurchasesScreen> createState() => _PurchasesScreenState();
}

class _PurchasesScreenState extends State<PurchasesScreen> {
  List<Purchase> _purchases = [];
  int _total = 0;
  int _page = 1;
  final int _limit = 10;
  bool _loading = true;
  String? _error;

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
      final res = await AppProvider.purchaseApi(auth).getList(
        page: _page,
        limit: _limit,
      );
      if (res.success) {
        setState(() {
          _purchases = (reset || page != null) ? res.data : [..._purchases, ...res.data];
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
                      'خریدها',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: LuxuryColors.textOnDark,
                          ),
                    ),
                    Text(
                      'لیست خریدها از تمویل کنندگان',
                      style: TextStyle(color: LuxuryColors.textSecondary, fontSize: 13),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Expanded(
            child: _error != null && _purchases.isEmpty
                ? Center(child: Text(_error!, style: const TextStyle(color: Colors.red)))
                : DataTableWidget<Purchase>(
                    columns: [
                      DataColumnDef(
                        key: 'id',
                        label: '#',
                        cellBuilder: (p) => Text('${p.id}', style: TextStyle(color: LuxuryColors.textOnDark)),
                      ),
                      DataColumnDef(
                        key: 'bellNumber',
                        label: 'شماره بل',
                        cellBuilder: (p) => Text('${p.bellNumber}', style: TextStyle(color: LuxuryColors.textOnDark)),
                      ),
                      DataColumnDef(
                        key: 'supplierName',
                        label: 'تمویل‌کننده',
                        cellBuilder: (p) => Text(p.supplierName, style: TextStyle(color: LuxuryColors.textOnDark)),
                      ),
                      DataColumnDef(
                        key: 'totalAmount',
                        label: 'مبلغ کل',
                        cellBuilder: (p) => Text(
                          p.totalAmount != null ? '${p.totalAmount!.toStringAsFixed(0)} ${p.currency}' : '—',
                          style: TextStyle(color: LuxuryColors.textOnDark),
                        ),
                      ),
                      DataColumnDef(
                        key: 'paidAmount',
                        label: 'پرداختی',
                        cellBuilder: (p) => Text(
                          '${p.paidAmount.toStringAsFixed(0)} ${p.currency}',
                          style: TextStyle(color: LuxuryColors.textOnDark),
                        ),
                      ),
                      DataColumnDef(
                        key: 'date',
                        label: 'تاریخ',
                        cellBuilder: (p) => Text(p.date ?? '—', style: TextStyle(color: LuxuryColors.textOnDark)),
                      ),
                    ],
                    data: _purchases,
                    loading: _loading,
                    emptyMessage: 'خریدی یافت نشد',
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
        appBar: AppBar(title: const Text('خریدها')),
        body: body,
      ),
    );
  }
}
