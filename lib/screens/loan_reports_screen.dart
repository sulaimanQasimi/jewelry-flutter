import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/loan_report.dart';
import '../models/customer.dart';
import '../providers/auth_provider.dart';
import '../providers/app_provider.dart';
import '../theme/luxury_colors.dart';
import '../widgets/data_table_widget.dart';
import '../widgets/forms/loan_report_form_dialog.dart';

class LoanReportsScreen extends StatefulWidget {
  final bool inShell;

  const LoanReportsScreen({super.key, this.inShell = false});

  @override
  State<LoanReportsScreen> createState() => _LoanReportsScreenState();
}

class _LoanReportsScreenState extends State<LoanReportsScreen> {
  List<LoanReport> _reports = [];
  List<Customer> _customers = [];
  int _total = 0;
  int _page = 1;
  final int _limit = 10;
  bool _loading = true;
  String? _error;
  int? _customerIdFilter;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _load();
      _loadCustomers();
    });
  }

  Future<void> _loadCustomers() async {
    try {
      final auth = context.read<AuthProvider>();
      final res = await AppProvider.customerApi(auth).getList(limit: 500);
      if (res.success && mounted) {
        setState(() => _customers = res.data);
      }
    } catch (_) {}
  }

  Future<void> _load({bool reset = false, int? page, int? customerId, bool updateFilter = false}) async {
    if (!reset && page == null && !updateFilter && _loading) return;
    if (page != null) _page = page;
    else if (reset) _page = 1;
    else _page++;
    if (updateFilter) _customerIdFilter = customerId;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final auth = context.read<AuthProvider>();
      final res = await AppProvider.loanReportApi(auth).getList(
        page: _page,
        limit: _limit,
        customerId: updateFilter ? customerId : _customerIdFilter,
      );
      if (res.success) {
        setState(() {
          _reports = (reset || page != null) ? res.data : [..._reports, ...res.data];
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
    LoanReportFormDialog.showCreate(context, () => _load(reset: true));
  }

  void _openEdit(LoanReport r) {
    LoanReportFormDialog.showEdit(
      context,
      id: r.id,
      cId: r.cId,
      cName: r.cName,
      amount: r.amount,
      currency: r.currency,
      date: r.date,
      detail: r.detail,
      onSuccess: () => _load(reset: true),
    );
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
                      'گزارش قرض',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: LuxuryColors.textOnDark,
                          ),
                    ),
                    Text(
                      'گزارش وام و قرض مشتریان',
                      style: TextStyle(color: LuxuryColors.textSecondary, fontSize: 13),
                    ),
                  ],
                ),
              ),
              FilledButton.icon(
                onPressed: _openCreate,
                icon: const Icon(Icons.add),
                label: const Text('افزودن قرض'),
                style: FilledButton.styleFrom(
                  backgroundColor: LuxuryColors.metallicGold,
                  foregroundColor: LuxuryColors.deepBlack,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (_customers.isNotEmpty)
            Row(
              children: [
                SizedBox(
                  width: 200,
                  child: DropdownButtonFormField<int?>(
                    value: _customerIdFilter,
                    decoration: InputDecoration(
                      labelText: 'مشتری',
                      filled: true,
                      fillColor: LuxuryColors.champagneFill(0.15),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    items: [
                      const DropdownMenuItem(value: null, child: Text('همه')),
                      ..._customers.map((c) => DropdownMenuItem(
                            value: c.id,
                            child: Text(c.customerName),
                          )),
                    ],
                    onChanged: (v) {
                      setState(() => _page = 1);
                      _load(reset: true, customerId: v, updateFilter: true);
                    },
                  ),
                ),
                const SizedBox(width: 12),
                TextButton(
                  onPressed: () {
                    setState(() => _page = 1);
                    _load(reset: true, customerId: null, updateFilter: true);
                  },
                  child: const Text('پاک کردن فیلتر'),
                ),
              ],
            ),
          const SizedBox(height: 16),
          Expanded(
            child: _error != null && _reports.isEmpty
                ? Center(child: Text(_error!, style: const TextStyle(color: Colors.red)))
                : DataTableWidget<LoanReport>(
                    columns: [
                      DataColumnDef(
                        key: 'id',
                        label: '#',
                        cellBuilder: (r) => Text('${r.id}', style: TextStyle(color: LuxuryColors.textOnDark)),
                      ),
                      DataColumnDef(
                        key: 'cName',
                        label: 'مشتری',
                        cellBuilder: (r) => Text(r.cName, style: TextStyle(color: LuxuryColors.textOnDark)),
                      ),
                      DataColumnDef(
                        key: 'amount',
                        label: 'مبلغ',
                        cellBuilder: (r) => Text(
                          '${r.amount.toStringAsFixed(0)} ${r.currency}',
                          style: TextStyle(color: LuxuryColors.textOnDark),
                        ),
                      ),
                      DataColumnDef(
                        key: 'detail',
                        label: 'جزئیات',
                        cellBuilder: (r) => Text(
                          r.detail.length > 30 ? '${r.detail.substring(0, 30)}…' : r.detail,
                          style: TextStyle(color: LuxuryColors.textOnDark),
                        ),
                      ),
                      DataColumnDef(
                        key: 'date',
                        label: 'تاریخ',
                        cellBuilder: (r) => Text(r.date ?? '—', style: TextStyle(color: LuxuryColors.textOnDark)),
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
                    data: _reports,
                    loading: _loading,
                    emptyMessage: 'گزارشی یافت نشد',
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
        appBar: AppBar(title: const Text('گزارش قرض')),
        body: body,
      ),
    );
  }
}
