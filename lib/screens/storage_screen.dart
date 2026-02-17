import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/storage.dart';
import '../models/fragment.dart';
import '../providers/auth_provider.dart';
import '../providers/app_provider.dart';
import '../theme/luxury_colors.dart';
import '../widgets/data_table_widget.dart';
import '../widgets/forms/storage_form_dialog.dart';
import '../widgets/forms/fragment_form_dialog.dart';

class StorageScreen extends StatefulWidget {
  final bool inShell;

  const StorageScreen({super.key, this.inShell = false});

  @override
  State<StorageScreen> createState() => _StorageScreenState();
}

class _StorageScreenState extends State<StorageScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  // Storage state
  List<Storage> _storages = [];
  int _storageTotal = 0;
  int _storagePage = 1;
  final int _storageLimit = 10;
  bool _storageLoading = true;
  String? _storageError;
  String _dateFrom = '';
  String _dateTo = '';

  // Fragment state
  List<Fragment> _fragments = [];
  int _fragmentTotal = 0;
  int _fragmentPage = 1;
  final int _fragmentLimit = 10;
  bool _fragmentLoading = true;
  String? _fragmentError;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _tabController.addListener(_onTabChanged);
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadStorages());
  }

  void _onTabChanged() {
    if (!_tabController.indexIsChanging) return;
    if (_tabController.index == 0 && _storages.isEmpty) {
      _loadStorages();
    } else if (_tabController.index == 1 && _fragments.isEmpty) {
      _loadFragments();
    }
  }

  @override
  void dispose() {
    _tabController.removeListener(_onTabChanged);
    _tabController.dispose();
    super.dispose();
  }

  // --- Storage loading ---
  Future<void> _loadStorages({bool reset = false, int? page}) async {
    if (!reset && page == null && _storageLoading) return;
    if (page != null) _storagePage = page;
    else if (reset) _storagePage = 1;
    else _storagePage++;
    setState(() {
      _storageLoading = true;
      _storageError = null;
    });
    try {
      final auth = context.read<AuthProvider>();
      final res = await AppProvider.storageApi(auth).getList(
        page: _storagePage,
        limit: _storageLimit,
        dateFrom: _dateFrom.isEmpty ? null : _dateFrom,
        dateTo: _dateTo.isEmpty ? null : _dateTo,
      );
      if (res.success) {
        setState(() {
          _storages = (reset || page != null) ? res.data : [..._storages, ...res.data];
          _storageTotal = res.total;
          _storageLoading = false;
        });
      } else {
        setState(() {
          _storageError = 'خطا در بارگذاری';
          _storageLoading = false;
        });
      }
    } catch (_) {
      setState(() {
        _storageError = 'خطا در اتصال به سرور';
        _storageLoading = false;
      });
    }
  }

  // --- Fragment loading ---
  Future<void> _loadFragments({bool reset = false, int? page}) async {
    if (!reset && page == null && _fragmentLoading) return;
    if (page != null) _fragmentPage = page;
    else if (reset) _fragmentPage = 1;
    else _fragmentPage++;
    setState(() {
      _fragmentLoading = true;
      _fragmentError = null;
    });
    try {
      final auth = context.read<AuthProvider>();
      final res = await AppProvider.fragmentApi(auth).getList(
        page: _fragmentPage,
        limit: _fragmentLimit,
      );
      if (res.success) {
        setState(() {
          _fragments = (reset || page != null) ? res.data : [..._fragments, ...res.data];
          _fragmentTotal = res.total;
          _fragmentLoading = false;
        });
      } else {
        setState(() {
          _fragmentError = 'خطا در بارگذاری';
          _fragmentLoading = false;
        });
      }
    } catch (_) {
      setState(() {
        _fragmentError = 'خطا در اتصال به سرور';
        _fragmentLoading = false;
      });
    }
  }

  void _openCreateStorage() {
    StorageFormDialog.show(
      context,
      onSuccess: () => _loadStorages(reset: true),
    );
  }

  void _openEditStorage(Storage s) {
    StorageFormDialog.show(
      context,
      date: s.date,
      usd: s.usd,
      afn: s.afn,
      onSuccess: () => _loadStorages(reset: true),
    );
  }

  void _openCreateFragment() {
    FragmentFormDialog.showCreate(context, () => _loadFragments(reset: true));
  }

  void _openEditFragment(Fragment f) {
    FragmentFormDialog.showEdit(
      context,
      id: f.id,
      gram: f.gram,
      wareHouse: f.wareHouse,
      changedToPasa: f.changedToPasa,
      remain: f.remain,
      amount: f.amount,
      detail: f.detail,
      isCompleted: f.isCompleted,
      onSuccess: () => _loadFragments(reset: true),
    );
  }

  Widget _buildStorageTab() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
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
                  _loadStorages(reset: true);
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
                  _loadStorages(reset: true);
                },
              ),
            ),
            TextButton(
              onPressed: () {
                setState(() {
                  _dateFrom = '';
                  _dateTo = '';
                });
                _loadStorages(reset: true);
              },
              child: const Text('پاک کردن فیلتر'),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            FilledButton.icon(
              onPressed: _openCreateStorage,
              icon: const Icon(Icons.add),
              label: const Text('افزودن دخل'),
              style: FilledButton.styleFrom(
                backgroundColor: LuxuryColors.metallicGold,
                foregroundColor: LuxuryColors.deepBlack,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Expanded(
          child: _storageError != null && _storages.isEmpty
              ? Center(child: Text(_storageError!, style: const TextStyle(color: Colors.red)))
              : DataTableWidget<Storage>(
                  columns: [
                    DataColumnDef(
                      key: 'id',
                      label: '#',
                      cellBuilder: (s) => Text('${s.id}', style: TextStyle(color: LuxuryColors.textOnDark)),
                    ),
                    DataColumnDef(
                      key: 'date',
                      label: 'تاریخ',
                      cellBuilder: (s) => Text(s.date, style: TextStyle(color: LuxuryColors.textOnDark)),
                    ),
                    DataColumnDef(
                      key: 'usd',
                      label: 'دلار',
                      cellBuilder: (s) => Text(
                        s.usd.toStringAsFixed(0),
                        style: TextStyle(color: LuxuryColors.textOnDark),
                      ),
                    ),
                    DataColumnDef(
                      key: 'afn',
                      label: 'افغانی',
                      cellBuilder: (s) => Text(
                        s.afn.toStringAsFixed(0),
                        style: TextStyle(color: LuxuryColors.textOnDark),
                      ),
                    ),
                    DataColumnDef(
                      key: 'actions',
                      label: 'عملیات',
                      cellBuilder: (s) => TextButton(
                        onPressed: () => _openEditStorage(s),
                        child: const Text('ویرایش'),
                      ),
                    ),
                  ],
                  data: _storages,
                  loading: _storageLoading,
                  emptyMessage: 'دخلی یافت نشد',
                  page: _storagePage,
                  limit: _storageLimit,
                  total: _storageTotal,
                  onPageChange: (p) {
                    setState(() => _storagePage = p);
                    _loadStorages(page: p);
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildFragmentTab() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            FilledButton.icon(
              onPressed: _openCreateFragment,
              icon: const Icon(Icons.add),
              label: const Text('افزودن شکسته'),
              style: FilledButton.styleFrom(
                backgroundColor: LuxuryColors.metallicGold,
                foregroundColor: LuxuryColors.deepBlack,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Expanded(
          child: _fragmentError != null && _fragments.isEmpty
              ? Center(child: Text(_fragmentError!, style: const TextStyle(color: Colors.red)))
              : DataTableWidget<Fragment>(
                  columns: [
                    DataColumnDef(
                      key: 'id',
                      label: '#',
                      cellBuilder: (f) => Text('${f.id}', style: TextStyle(color: LuxuryColors.textOnDark)),
                    ),
                    DataColumnDef(
                      key: 'gram',
                      label: 'گرم',
                      cellBuilder: (f) => Text(
                        f.gram.toStringAsFixed(1),
                        style: TextStyle(color: LuxuryColors.textOnDark),
                      ),
                    ),
                    DataColumnDef(
                      key: 'wareHouse',
                      label: 'انبار',
                      cellBuilder: (f) => Text(
                        f.wareHouse.toStringAsFixed(0),
                        style: TextStyle(color: LuxuryColors.textOnDark),
                      ),
                    ),
                    DataColumnDef(
                      key: 'changedToPasa',
                      label: 'تبدیل به پاسا',
                      cellBuilder: (f) => Text(
                        f.changedToPasa.toStringAsFixed(0),
                        style: TextStyle(color: LuxuryColors.textOnDark),
                      ),
                    ),
                    DataColumnDef(
                      key: 'remain',
                      label: 'باقی‌مانده',
                      cellBuilder: (f) => Text(
                        f.remain != null ? f.remain!.toStringAsFixed(0) : '—',
                        style: TextStyle(color: LuxuryColors.textOnDark),
                      ),
                    ),
                    DataColumnDef(
                      key: 'amount',
                      label: 'مبلغ',
                      cellBuilder: (f) => Text(
                        f.amount.toStringAsFixed(0),
                        style: TextStyle(color: LuxuryColors.textOnDark),
                      ),
                    ),
                    DataColumnDef(
                      key: 'detail',
                      label: 'توضیحات',
                      cellBuilder: (f) => Text(
                        f.detail != null
                            ? (f.detail!.length > 20 ? '${f.detail!.substring(0, 20)}…' : f.detail!)
                            : '—',
                        style: TextStyle(color: LuxuryColors.textOnDark),
                      ),
                    ),
                    DataColumnDef(
                      key: 'isCompleted',
                      label: 'وضعیت',
                      cellBuilder: (f) => Text(
                        f.isCompleted ? 'تکمیل' : 'در حال',
                        style: TextStyle(color: LuxuryColors.textOnDark),
                      ),
                    ),
                    DataColumnDef(
                      key: 'date',
                      label: 'تاریخ',
                      cellBuilder: (f) => Text(
                        f.date ?? '—',
                        style: TextStyle(color: LuxuryColors.textOnDark),
                      ),
                    ),
                    DataColumnDef(
                      key: 'actions',
                      label: 'عملیات',
                      cellBuilder: (f) => TextButton(
                        onPressed: () => _openEditFragment(f),
                        child: const Text('ویرایش'),
                      ),
                    ),
                  ],
                  data: _fragments,
                  loading: _fragmentLoading,
                  emptyMessage: 'شکسته‌ای یافت نشد',
                  page: _fragmentPage,
                  limit: _fragmentLimit,
                  total: _fragmentTotal,
                  onPageChange: (p) {
                    setState(() => _fragmentPage = p);
                    _loadFragments(page: p);
                  },
                ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final body = Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'انبار',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: LuxuryColors.textOnDark,
                ),
          ),
          Text(
            'مدیریت دخل و شکسته‌ها',
            style: TextStyle(color: LuxuryColors.textSecondary, fontSize: 13),
          ),
          const SizedBox(height: 16),
          TabBar(
            controller: _tabController,
            indicatorColor: LuxuryColors.metallicGold,
            labelColor: LuxuryColors.metallicGold,
            unselectedLabelColor: LuxuryColors.textSecondary,
            tabs: const [
              Tab(text: 'دخل (تاریخ / USD / AFN)'),
              Tab(text: 'شکسته‌ها'),
            ],
          ),
          const SizedBox(height: 16),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildStorageTab(),
                _buildFragmentTab(),
              ],
            ),
          ),
        ],
      ),
    );

    if (widget.inShell) return body;
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(title: const Text('انبار')),
        body: body,
      ),
    );
  }
}
