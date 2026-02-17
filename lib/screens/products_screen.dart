import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';
import '../providers/app_provider.dart';
import '../models/product.dart';
import '../theme/app_colors.dart';
import '../utils/animation_extensions.dart';
import '../widgets/empty_state.dart';
import '../widgets/loading_skeleton.dart';

class ProductsScreen extends StatefulWidget {
  final bool inShell;

  const ProductsScreen({super.key, this.inShell = false});

  @override
  State<ProductsScreen> createState() => _ProductsScreenState();
}

class _ProductsScreenState extends State<ProductsScreen> {
  List<Product> _products = [];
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
    _debounce = Timer(const Duration(milliseconds: 300), () {
      _load(reset: true);
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.removeListener(_onSearchChanged);
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _load({bool reset = false}) async {
    if (reset) _page = 1;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final auth = context.read<AuthProvider>();
      final res = await AppProvider.productApi(auth).getList(
        page: _page,
        limit: _limit,
        search: _searchController.text.trim().isEmpty ? null : _searchController.text.trim(),
      );
      if (res.success) {
        setState(() {
          _products = reset ? res.data : [..._products, ...res.data];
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

  Widget _buildProductCard(Product p, int index) {
    return Card(
      elevation: 4,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.15),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(Icons.diamond_outlined, color: AppColors.primary, size: 32),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    p.productName ?? '-',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${p.gram ?? 0} گرم | ${p.karat ?? 0} عیار | ${p.purchasePriceToAfn ?? 0} افغانی',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.textSecondary),
                  ),
                  const SizedBox(height: 8),
                  Chip(
                    label: Text(p.isSold == 1 ? 'فروخته شده' : 'موجود', style: const TextStyle(fontSize: 12)),
                    backgroundColor: p.isSold == 1 ? AppColors.sales.withOpacity(0.2) : AppColors.inventory.withOpacity(0.2),
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 0),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ).fadeSlideIn(index: index);
  }

  Widget _buildBody() {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: TextField(
            controller: _searchController,
            decoration: InputDecoration(
              labelText: 'جستجو',
              hintText: 'نام محصول...',
              prefixIcon: const Icon(Icons.search),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              filled: true,
            ),
            onSubmitted: (_) => _load(reset: true),
          ),
        ).animate().fadeIn(duration: 300.ms).slideY(begin: -0.1, end: 0, curve: Curves.easeOut),
        Expanded(
          child: _loading && _products.isEmpty
              ? ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: 6,
                  itemBuilder: (_, i) => const ProductCardSkeleton(),
                )
              : _error != null && _products.isEmpty
                  ? Center(child: Text(_error!))
                  : _products.isEmpty
                      ? EmptyState(
                          icon: Icons.inventory_2_outlined,
                          message: 'محصولی یافت نشد',
                          actionLabel: 'تلاش مجدد',
                          onAction: () => _load(reset: true),
                        )
                      : RefreshIndicator(
                          onRefresh: () => _load(reset: true),
                          child: ListView.builder(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            itemCount: _products.length + (_hasMore ? 1 : 0),
                            itemBuilder: (context, i) {
                              if (i == _products.length) {
                                _load();
                                return const Padding(
                                  padding: EdgeInsets.all(16),
                                  child: Center(child: CircularProgressIndicator()),
                                );
                              }
                              return _buildProductCard(_products[i], i);
                            },
                          ),
                        ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    if (widget.inShell) {
      return _buildBody();
    }
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('محصولات'),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => Navigator.pop(context),
          ),
        ),
        body: _buildBody(),
      ),
    );
  }

  bool get _hasMore => _products.length < _total;
}
