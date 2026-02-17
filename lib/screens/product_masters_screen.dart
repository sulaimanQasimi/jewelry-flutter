import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/product_master.dart';
import '../providers/auth_provider.dart';
import '../providers/app_provider.dart';
import '../theme/luxury_colors.dart';
import '../widgets/data_table_widget.dart';
import '../widgets/forms/product_master_form_dialog.dart';

class ProductMastersScreen extends StatefulWidget {
  final bool inShell;

  const ProductMastersScreen({super.key, this.inShell = false});

  @override
  State<ProductMastersScreen> createState() => _ProductMastersScreenState();
}

class _ProductMastersScreenState extends State<ProductMastersScreen> {
  List<ProductMaster> _items = [];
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
      final res = await AppProvider.productMasterApi(auth).getList(
        page: _page,
        limit: _limit,
        search: _searchController.text.trim().isEmpty ? null : _searchController.text.trim(),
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
    ProductMasterFormDialog.showCreate(context, () => _load(reset: true));
  }

  void _openEdit(ProductMaster pm) {
    ProductMasterFormDialog.showEdit(
      context,
      id: pm.id,
      name: pm.name,
      type: pm.type,
      gram: pm.gram,
      karat: pm.karat,
      isActive: pm.isActive,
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
                      'محصولات اصلی',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: LuxuryColors.textOnDark,
                          ),
                    ),
                    Text(
                      'انواع محصولات و عیار',
                      style: TextStyle(color: LuxuryColors.textSecondary, fontSize: 13),
                    ),
                  ],
                ),
              ),
              FilledButton.icon(
                onPressed: _openCreate,
                icon: const Icon(Icons.add),
                label: const Text('افزودن محصول اصلی'),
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
              hintText: 'جستجو...',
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
            child: _error != null && _items.isEmpty
                ? Center(child: Text(_error!, style: const TextStyle(color: Colors.red)))
                : DataTableWidget<ProductMaster>(
                    columns: [
                      DataColumnDef(
                        key: 'id',
                        label: '#',
                        cellBuilder: (pm) => Text('${pm.id}', style: TextStyle(color: LuxuryColors.textOnDark)),
                      ),
                      DataColumnDef(
                        key: 'name',
                        label: 'نام',
                        cellBuilder: (pm) => Text(pm.name, style: TextStyle(color: LuxuryColors.textOnDark)),
                      ),
                      DataColumnDef(
                        key: 'type',
                        label: 'نوع',
                        cellBuilder: (pm) => Text(pm.type, style: TextStyle(color: LuxuryColors.textOnDark)),
                      ),
                      DataColumnDef(
                        key: 'gram',
                        label: 'وزن (گرام)',
                        cellBuilder: (pm) => Text(
                          pm.gram.toStringAsFixed(1),
                          style: TextStyle(color: LuxuryColors.textOnDark),
                        ),
                      ),
                      DataColumnDef(
                        key: 'karat',
                        label: 'عیار',
                        cellBuilder: (pm) => Text(
                          pm.karat.toStringAsFixed(1),
                          style: TextStyle(color: LuxuryColors.textOnDark),
                        ),
                      ),
                      DataColumnDef(
                        key: 'isActive',
                        label: 'وضعیت',
                        cellBuilder: (pm) => Text(
                          pm.isActive ? 'فعال' : 'غیرفعال',
                          style: TextStyle(color: LuxuryColors.textOnDark),
                        ),
                      ),
                      DataColumnDef(
                        key: 'actions',
                        label: 'عملیات',
                        cellBuilder: (pm) => TextButton(
                          onPressed: () => _openEdit(pm),
                          child: const Text('ویرایش'),
                        ),
                      ),
                    ],
                    data: _items,
                    loading: _loading,
                    emptyMessage: 'محصولی یافت نشد',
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
        appBar: AppBar(title: const Text('محصولات اصلی')),
        body: body,
      ),
    );
  }
}
