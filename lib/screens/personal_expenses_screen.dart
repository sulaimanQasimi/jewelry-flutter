import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/personal_expense.dart';
import '../models/person.dart';
import '../providers/auth_provider.dart';
import '../providers/app_provider.dart';
import '../theme/luxury_colors.dart';
import '../widgets/data_table_widget.dart';
import '../widgets/forms/personal_expense_form_dialog.dart';

class PersonalExpensesScreen extends StatefulWidget {
  final bool inShell;

  const PersonalExpensesScreen({super.key, this.inShell = false});

  @override
  State<PersonalExpensesScreen> createState() => _PersonalExpensesScreenState();
}

class _PersonalExpensesScreenState extends State<PersonalExpensesScreen> {
  List<PersonalExpense> _items = [];
  List<Person> _persons = [];
  int _total = 0;
  int _page = 1;
  final int _limit = 10;
  bool _loading = true;
  String? _error;
  int? _personIdFilter;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _load();
      _loadPersons();
    });
  }

  Future<void> _loadPersons() async {
    try {
      final auth = context.read<AuthProvider>();
      final res = await AppProvider.personApi(auth).getList(limit: 500);
      if (res.success && mounted) {
        setState(() => _persons = res.data);
      }
    } catch (_) {}
  }

  Future<void> _load({bool reset = false, int? page, int? personId, bool updatePersonFilter = false}) async {
    if (!reset && page == null && !updatePersonFilter && _loading) return;
    if (page != null) _page = page;
    else if (reset) _page = 1;
    else _page++;
    if (updatePersonFilter) _personIdFilter = personId;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final auth = context.read<AuthProvider>();
      final res = await AppProvider.personalExpenseApi(auth).getList(
        page: _page,
        limit: _limit,
        personId: updatePersonFilter ? personId : _personIdFilter,
      );
      if (res.success) {
        setState(() {
          _items = (reset || page != null) ? res.data : [..._items, ...res.data];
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
    PersonalExpenseFormDialog.showCreate(context, () => _load(reset: true));
  }

  void _openEdit(PersonalExpense e) {
    PersonalExpenseFormDialog.showEdit(
      context,
      id: e.id,
      name: e.name,
      amount: e.amount,
      currency: e.currency,
      detail: e.detail,
      personId: e.personId,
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
                      'مصارف شخصی',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: LuxuryColors.textOnDark,
                          ),
                    ),
                    Text(
                      'لیست مصارف شخصی',
                      style: TextStyle(color: LuxuryColors.textSecondary, fontSize: 13),
                    ),
                  ],
                ),
              ),
              FilledButton.icon(
                onPressed: _openCreate,
                icon: const Icon(Icons.add),
                label: const Text('افزودن مصرف شخصی'),
                style: FilledButton.styleFrom(
                  backgroundColor: LuxuryColors.metallicGold,
                  foregroundColor: LuxuryColors.deepBlack,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (_persons.isNotEmpty)
            Row(
              children: [
                SizedBox(
                  width: 200,
                  child: DropdownButtonFormField<int?>(
                    value: _personIdFilter,
                    decoration: InputDecoration(
                      labelText: 'شخص',
                      filled: true,
                      fillColor: LuxuryColors.champagneFill(0.15),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    items: [
                      const DropdownMenuItem(value: null, child: Text('همه')),
                      ..._persons.map((p) => DropdownMenuItem(
                            value: p.id,
                            child: Text(p.name),
                          )),
                    ],
                    onChanged: (v) {
                      setState(() => _page = 1);
                      _load(reset: true, personId: v, updatePersonFilter: true);
                    },
                  ),
                ),
                const SizedBox(width: 12),
                TextButton(
                  onPressed: () {
                    setState(() => _page = 1);
                    _load(reset: true, personId: null, updatePersonFilter: true);
                  },
                  child: const Text('پاک کردن فیلتر'),
                ),
              ],
            ),
          const SizedBox(height: 16),
          Expanded(
            child: _error != null && _items.isEmpty
                ? Center(child: Text(_error!, style: const TextStyle(color: Colors.red)))
                : DataTableWidget<PersonalExpense>(
                    columns: [
                      DataColumnDef(
                        key: 'id',
                        label: '#',
                        cellBuilder: (e) => Text('${e.id}', style: TextStyle(color: LuxuryColors.textOnDark)),
                      ),
                      DataColumnDef(
                        key: 'name',
                        label: 'نام',
                        cellBuilder: (e) => Text(e.name, style: TextStyle(color: LuxuryColors.textOnDark)),
                      ),
                      DataColumnDef(
                        key: 'personName',
                        label: 'شخص',
                        cellBuilder: (e) => Text(e.personName ?? '—', style: TextStyle(color: LuxuryColors.textOnDark)),
                      ),
                      DataColumnDef(
                        key: 'amount',
                        label: 'مبلغ',
                        cellBuilder: (e) => Text(
                          '${e.amount.toStringAsFixed(0)} ${e.currency}',
                          style: TextStyle(color: LuxuryColors.textOnDark),
                        ),
                      ),
                      DataColumnDef(
                        key: 'createdAt',
                        label: 'تاریخ',
                        cellBuilder: (e) => Text(
                          e.createdAt ?? '—',
                          style: TextStyle(color: LuxuryColors.textOnDark),
                        ),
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
                    data: _items,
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
        appBar: AppBar(title: const Text('مصارف شخصی')),
        body: body,
      ),
    );
  }
}
