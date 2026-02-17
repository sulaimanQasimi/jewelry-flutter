import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/expense.dart';
import '../providers/auth_provider.dart';
import '../providers/app_provider.dart';
import '../theme/luxury_colors.dart';
import '../widgets/data_table_widget.dart';
import '../widgets/forms/expense_form_dialog.dart';

class ExpensesScreen extends StatefulWidget {
  final bool inShell;

  const ExpensesScreen({super.key, this.inShell = false});

  @override
  State<ExpensesScreen> createState() => _ExpensesScreenState();
}

class _ExpensesScreenState extends State<ExpensesScreen> {
  List<Expense> _expenses = [];
  int _total = 0;
  int _page = 1;
  final int _limit = 10;
  bool _loading = true;
  String? _error;
  String? _typeFilter;
  String _dateFrom = '';
  String _dateTo = '';
  final _searchController = TextEditingController();
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
    _searchController.addListener(_onSearchChanged);
  }

  void _onSearchChanged() {
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), () => _load(reset: true));
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.removeListener(_onSearchChanged);
    _searchController.dispose();
    super.dispose();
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
      final res = await AppProvider.expenseApi(auth).getList(
        page: _page,
        limit: _limit,
        type: _typeFilter,
        dateFrom: _dateFrom.isEmpty ? null : _dateFrom,
        dateTo: _dateTo.isEmpty ? null : _dateTo,
      );
      if (res.success) {
        setState(() {
          _expenses = (reset || page != null) ? res.data : [..._expenses, ...res.data];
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
    ExpenseFormDialog.showCreate(context, () => _load(reset: true));
  }

  void _openEdit(Expense e) {
    ExpenseFormDialog.showEdit(
      context,
      id: e.id,
      type: e.type,
      detail: e.detail,
      price: e.price,
      currency: e.currency,
      date: e.date,
      onSuccess: () => _load(reset: true),
    );
  }

  void _resetFilters() {
    setState(() {
      _typeFilter = null;
      _dateFrom = '';
      _dateTo = '';
      _searchController.clear();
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
                      'مصارف',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: LuxuryColors.textOnDark,
                          ),
                    ),
                    Text(
                      'لیست مصارف',
                      style: TextStyle(color: LuxuryColors.textSecondary, fontSize: 13),
                    ),
                  ],
                ),
              ),
              FilledButton.icon(
                onPressed: _openCreate,
                icon: const Icon(Icons.add),
                label: const Text('افزودن مصرف'),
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
                width: 200,
                child: TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: 'جستجو...',
                    prefixIcon: const Icon(Icons.search, color: LuxuryColors.hintGoldMuted),
                    filled: true,
                    fillColor: LuxuryColors.champagneFill(0.15),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                  ),
                  onSubmitted: (_) => _load(reset: true),
                ),
              ),
              SizedBox(
                width: 160,
                child: DropdownButtonFormField<String?>(
                  value: _typeFilter,
                  decoration: InputDecoration(
                    labelText: 'نوع',
                    filled: true,
                    fillColor: LuxuryColors.champagneFill(0.15),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                  ),
                  items: const [
                    DropdownMenuItem(value: null, child: Text('همه')),
                    DropdownMenuItem(value: 'خرید', child: Text('خرید')),
                    DropdownMenuItem(value: 'فروش', child: Text('فروش')),
                    DropdownMenuItem(value: 'عمومی', child: Text('عمومی')),
                    DropdownMenuItem(value: 'سایر', child: Text('سایر')),
                  ],
                  onChanged: (v) {
                    setState(() => _typeFilter = v);
                    _load(reset: true);
                  },
                ),
              ),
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
            child: _error != null && _expenses.isEmpty
                ? Center(child: Text(_error!, style: const TextStyle(color: Colors.red)))
                : DataTableWidget<Expense>(
                    columns: [
                      DataColumnDef(
                        key: 'id',
                        label: '#',
                        cellBuilder: (e) => Text('${e.id}', style: TextStyle(color: LuxuryColors.textOnDark)),
                      ),
                      DataColumnDef(
                        key: 'type',
                        label: 'نوع',
                        cellBuilder: (e) => Text(e.type, style: TextStyle(color: LuxuryColors.textOnDark)),
                      ),
                      DataColumnDef(
                        key: 'detail',
                        label: 'جزئیات',
                        cellBuilder: (e) => Text(
                          e.detail.length > 40 ? '${e.detail.substring(0, 40)}…' : e.detail,
                          style: TextStyle(color: LuxuryColors.textOnDark),
                        ),
                      ),
                      DataColumnDef(
                        key: 'price',
                        label: 'مبلغ',
                        cellBuilder: (e) => Text(
                          '${e.price.toStringAsFixed(0)} ${e.currency}',
                          style: TextStyle(color: LuxuryColors.textOnDark),
                        ),
                      ),
                      DataColumnDef(
                        key: 'date',
                        label: 'تاریخ',
                        cellBuilder: (e) => Text(e.date, style: TextStyle(color: LuxuryColors.textOnDark)),
                      ),
                      DataColumnDef(
                        key: 'actions',
                        label: 'عملیات',
                        cellBuilder: (e) => TextButton(
                          onPressed: () => _openEdit(e),
                          child: const Text('ویرایش'),
                        ),
                      ),
                    ],
                    data: _expenses,
                    loading: _loading,
                    emptyMessage: 'مصرفی یافت نشد',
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
        appBar: AppBar(title: const Text('مصارف')),
        body: body,
      ),
    );
  }
}
