import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/customer.dart';
import '../providers/auth_provider.dart';
import '../providers/app_provider.dart';
import '../theme/luxury_colors.dart';
import '../widgets/data_table_widget.dart';
import '../widgets/forms/customer_form_dialog.dart';

class CustomersScreen extends StatefulWidget {
  final bool inShell;

  const CustomersScreen({super.key, this.inShell = false});

  @override
  State<CustomersScreen> createState() => _CustomersScreenState();
}

class _CustomersScreenState extends State<CustomersScreen> {
  List<Customer> _customers = [];
  int _total = 0;
  int _page = 1;
  final int _limit = 10;
  bool _loading = true;
  String? _error;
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
      final res = await AppProvider.customerApi(auth).getList(
        page: _page,
        limit: _limit,
        search: _searchController.text.trim().isEmpty ? null : _searchController.text.trim(),
      );
      if (res.success) {
        setState(() {
          _customers = (reset || page != null) ? res.data : [..._customers, ...res.data];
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
    CustomerFormDialog.showCreate(context, () => _load(reset: true));
  }

  void _openEdit(Customer c) {
    CustomerFormDialog.showEdit(
      context,
      id: c.id,
      customerName: c.customerName,
      phone: c.phone,
      email: c.email,
      address: c.address,
      secondaryPhone: c.secondaryPhone,
      companyName: c.companyName,
      notes: c.notes,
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
                      'ثبت مشتریان',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: LuxuryColors.textOnDark,
                          ),
                    ),
                    Text(
                      'لیست مشتریان ثبت شده',
                      style: TextStyle(color: LuxuryColors.textSecondary, fontSize: 13),
                    ),
                  ],
                ),
              ),
              FilledButton.icon(
                onPressed: _openCreate,
                icon: const Icon(Icons.add),
                label: const Text('افزودن مشتری'),
                style: FilledButton.styleFrom(
                  backgroundColor: LuxuryColors.metallicGold,
                  foregroundColor: LuxuryColors.deepBlack,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _searchController,
            decoration: InputDecoration(
              hintText: 'نام، تلفن یا ایمیل...',
              prefixIcon: const Icon(Icons.search, color: LuxuryColors.hintGoldMuted),
              filled: true,
              fillColor: LuxuryColors.champagneFill(0.15),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide.none,
              ),
            ),
            onSubmitted: (_) => _load(reset: true),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: _error != null && _customers.isEmpty
                ? Center(child: Text(_error!, style: const TextStyle(color: Colors.red)))
                : DataTableWidget<Customer>(
                    columns: [
                      DataColumnDef(
                        key: 'id',
                        label: '#',
                        cellBuilder: (c) => Text('${c.id}', style: TextStyle(color: LuxuryColors.textOnDark)),
                      ),
                      DataColumnDef(
                        key: 'customerName',
                        label: 'نام مشتری',
                        cellBuilder: (c) => Text(c.customerName, style: TextStyle(color: LuxuryColors.textOnDark)),
                      ),
                      DataColumnDef(
                        key: 'phone',
                        label: 'شماره تماس',
                        cellBuilder: (c) => Text(c.phone, style: TextStyle(color: LuxuryColors.textOnDark)),
                      ),
                      DataColumnDef(
                        key: 'email',
                        label: 'ایمیل',
                        cellBuilder: (c) => Text(c.email ?? '—', style: TextStyle(color: LuxuryColors.textOnDark)),
                      ),
                      DataColumnDef(
                        key: 'actions',
                        label: 'عملیات',
                        cellBuilder: (c) => TextButton(
                          onPressed: () => _openEdit(c),
                          child: const Text('ویرایش'),
                        ),
                      ),
                    ],
                    data: _customers,
                    loading: _loading,
                    emptyMessage: 'مشتری یافت نشد',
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
        appBar: AppBar(title: const Text('ثبت مشتریان')),
        body: body,
      ),
    );
  }
}
