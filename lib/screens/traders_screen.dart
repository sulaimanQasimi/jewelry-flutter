import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/trader.dart';
import '../providers/auth_provider.dart';
import '../providers/app_provider.dart';
import '../theme/luxury_colors.dart';
import '../widgets/data_table_widget.dart';
import '../widgets/forms/trader_form_dialog.dart';

class TradersScreen extends StatefulWidget {
  final bool inShell;

  const TradersScreen({super.key, this.inShell = false});

  @override
  State<TradersScreen> createState() => _TradersScreenState();
}

class _TradersScreenState extends State<TradersScreen> {
  List<Trader> _traders = [];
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
      final res = await AppProvider.traderApi(auth).getList(
        page: _page,
        limit: _limit,
        search: _searchController.text.trim().isEmpty ? null : _searchController.text.trim(),
      );
      if (res.success) {
        setState(() {
          _traders = (reset || page != null) ? res.data : [..._traders, ...res.data];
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
    TraderFormDialog.showCreate(context, () => _load(reset: true));
  }

  void _openEdit(Trader t) {
    TraderFormDialog.showEdit(
      context,
      id: t.id,
      name: t.name,
      phone: t.phone,
      address: t.address,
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
                      'معامله داران',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: LuxuryColors.textOnDark,
                          ),
                    ),
                    Text(
                      'لیست معامله داران',
                      style: TextStyle(color: LuxuryColors.textSecondary, fontSize: 13),
                    ),
                  ],
                ),
              ),
              FilledButton.icon(
                onPressed: _openCreate,
                icon: const Icon(Icons.add),
                label: const Text('افزودن معامله‌دار'),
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
              hintText: 'نام یا تلفن...',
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
            child: _error != null && _traders.isEmpty
                ? Center(child: Text(_error!, style: const TextStyle(color: Colors.red)))
                : DataTableWidget<Trader>(
                    columns: [
                      DataColumnDef(
                        key: 'id',
                        label: '#',
                        cellBuilder: (t) => Text('${t.id}', style: TextStyle(color: LuxuryColors.textOnDark)),
                      ),
                      DataColumnDef(
                        key: 'name',
                        label: 'نام',
                        cellBuilder: (t) => Text(t.name, style: TextStyle(color: LuxuryColors.textOnDark)),
                      ),
                      DataColumnDef(
                        key: 'phone',
                        label: 'شماره تماس',
                        cellBuilder: (t) => Text(t.phone, style: TextStyle(color: LuxuryColors.textOnDark)),
                      ),
                      DataColumnDef(
                        key: 'address',
                        label: 'آدرس',
                        cellBuilder: (t) => Text(
                          t.address != null ? (t.address!.length > 40 ? '${t.address!.substring(0, 40)}…' : t.address!) : '—',
                          style: TextStyle(color: LuxuryColors.textOnDark),
                        ),
                      ),
                      DataColumnDef(
                        key: 'actions',
                        label: 'عملیات',
                        cellBuilder: (t) => TextButton(
                          onPressed: () => _openEdit(t),
                          child: const Text('ویرایش'),
                        ),
                      ),
                    ],
                    data: _traders,
                    loading: _loading,
                    emptyMessage: 'معامله داری یافت نشد',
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
        appBar: AppBar(title: const Text('معامله داران')),
        body: body,
      ),
    );
  }
}
