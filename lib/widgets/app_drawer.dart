import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';
import '../theme/luxury_colors.dart';

/// Route keys matching Next.js SideBar
class AppRoutes {
  static const dashboard = 'dashboard';
  static const saleProduct = 'sale-product';
  static const productFromSupplier = 'product-from-supplier';
  static const purchases = 'purchases';
  static const addFragment = 'add-fragment';
  static const products = 'products';
  static const productMasters = 'product-masters';
  static const registerProduct = 'register-product';
  static const registerSupplierProduct = 'register-supplier-product';
  static const warehouse = 'ware-house';
  static const expenses = 'expenses';
  static const personalExpenses = 'personal-expenses';
  static const currencyRates = 'currency-rates';
  static const customerRegistration = 'customer-registration';
  static const loanManagement = 'loan-management';
  static const loanReports = 'loan-reports';
  static const suppliers = 'suppliers';
  static const persons = 'persons';
  static const newTrade = 'new-trade';
  static const dailyReport = 'daily-report';
  static const report = 'report';
  static const companyInfo = 'company-information';
}

class _DrawerGroup {
  final String id;
  final String label;
  final IconData icon;
  final List<_DrawerItem> items;

  _DrawerGroup({
    required this.id,
    required this.label,
    required this.icon,
    required this.items,
  });
}

class _DrawerItem {
  final String route;
  final String label;
  final IconData icon;

  _DrawerItem({required this.route, required this.label, required this.icon});
}

class AppDrawer extends StatefulWidget {
  final String currentRoute;
  final ValueChanged<String> onRouteSelected;

  const AppDrawer({
    super.key,
    required this.currentRoute,
    required this.onRouteSelected,
  });

  @override
  State<AppDrawer> createState() => _AppDrawerState();
}

class _AppDrawerState extends State<AppDrawer> {
  final Set<String> _collapsedGroups = {};

  static final _groups = [
    _DrawerGroup(
      id: 'dashboard',
      label: 'داشبورد',
      icon: Icons.dashboard_outlined,
      items: [_DrawerItem(route: AppRoutes.dashboard, label: 'خلاصه', icon: Icons.dashboard)],
    ),
    _DrawerGroup(
      id: 'sales',
      label: 'فروش و خرید',
      icon: Icons.diamond_outlined,
      items: [
        _DrawerItem(route: AppRoutes.saleProduct, label: 'فروش جنس', icon: Icons.diamond),
        _DrawerItem(route: AppRoutes.productFromSupplier, label: 'خرید جنس از تمویل کننده', icon: Icons.shopping_bag),
        _DrawerItem(route: AppRoutes.purchases, label: 'خریدها', icon: Icons.shopping_cart),
        _DrawerItem(route: AppRoutes.addFragment, label: 'خرید شکسته', icon: Icons.extension),
      ],
    ),
    _DrawerGroup(
      id: 'products',
      label: 'محصولات و انبار',
      icon: Icons.inventory_2_outlined,
      items: [
        _DrawerItem(route: AppRoutes.products, label: 'اجناس', icon: Icons.inventory),
        _DrawerItem(route: AppRoutes.productMasters, label: 'محصولات اصلی', icon: Icons.layers),
        _DrawerItem(route: AppRoutes.registerProduct, label: 'ثبت اجناس شکسته', icon: Icons.add_circle_outline),
        _DrawerItem(route: AppRoutes.registerSupplierProduct, label: 'ثبت اجناس', icon: Icons.add_box),
        _DrawerItem(route: AppRoutes.warehouse, label: 'انبار', icon: Icons.warehouse),
      ],
    ),
    _DrawerGroup(
      id: 'finance',
      label: 'مالی و مصارف',
      icon: Icons.receipt_long_outlined,
      items: [
        _DrawerItem(route: AppRoutes.expenses, label: 'مصارف', icon: Icons.receipt_long),
        _DrawerItem(route: AppRoutes.personalExpenses, label: 'مصارف شخصی', icon: Icons.account_balance_wallet),
        _DrawerItem(route: AppRoutes.currencyRates, label: 'نرخ ارز', icon: Icons.attach_money),
      ],
    ),
    _DrawerGroup(
      id: 'customers',
      label: 'مشتریان و وام',
      icon: Icons.credit_card_outlined,
      items: [
        _DrawerItem(route: AppRoutes.customerRegistration, label: 'ثبت مشتریان', icon: Icons.person_add),
        _DrawerItem(route: AppRoutes.loanManagement, label: 'بلانس مشتریان', icon: Icons.credit_card),
        _DrawerItem(route: AppRoutes.loanReports, label: 'گزارش قرض', icon: Icons.description),
      ],
    ),
    _DrawerGroup(
      id: 'parties',
      label: 'اشخاص و طرف‌ها',
      icon: Icons.people_outline,
      items: [
        _DrawerItem(route: AppRoutes.suppliers, label: 'لیست تمویل کنندگان', icon: Icons.store),
        _DrawerItem(route: AppRoutes.persons, label: 'اشخاص', icon: Icons.person_outline),
        _DrawerItem(route: AppRoutes.newTrade, label: 'معامله داران', icon: Icons.handshake),
      ],
    ),
    _DrawerGroup(
      id: 'reports',
      label: 'گزارشات',
      icon: Icons.bar_chart_outlined,
      items: [
        _DrawerItem(route: AppRoutes.dailyReport, label: 'گزارش یومیه', icon: Icons.calendar_today),
        _DrawerItem(route: AppRoutes.report, label: 'گزارشات', icon: Icons.bar_chart),
      ],
    ),
    _DrawerGroup(
      id: 'settings',
      label: 'تنظیمات',
      icon: Icons.settings_outlined,
      items: [
        _DrawerItem(route: AppRoutes.companyInfo, label: 'درباره ما', icon: Icons.info_outline),
      ],
    ),
  ];

  void _toggleGroup(String id) {
    setState(() {
      if (_collapsedGroups.contains(id)) {
        _collapsedGroups.remove(id);
      } else {
        _collapsedGroups.add(id);
      }
    });
  }

  bool _isGroupActive(_DrawerGroup g) =>
      g.items.any((i) => i.route == widget.currentRoute);

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: Container(
        color: LuxuryColors.deepBlack,
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Icon(Icons.diamond_outlined, size: 36, color: LuxuryColors.metallicGold),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'سیستم مدیریت زرگری',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: LuxuryColors.textOnDark,
                            ),
                      ),
                    ),
                  ],
                ),
              ),
              const Divider(color: LuxuryColors.softChampagne, height: 1),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  children: _groups.map((g) {
                    final isCollapsed = _collapsedGroups.contains(g.id);
                    final hasActive = _isGroupActive(g);
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        InkWell(
                          onTap: () => _toggleGroup(g.id),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                            child: Row(
                              children: [
                                Icon(
                                  g.icon,
                                  size: 20,
                                  color: hasActive ? LuxuryColors.metallicGold : LuxuryColors.textSecondary,
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    g.label,
                                    style: TextStyle(
                                      fontWeight: hasActive ? FontWeight.bold : FontWeight.w500,
                                      color: hasActive ? LuxuryColors.metallicGold : LuxuryColors.textOnDark,
                                    ),
                                  ),
                                ),
                                Icon(
                                  isCollapsed ? Icons.expand_more : Icons.expand_less,
                                  size: 20,
                                  color: LuxuryColors.textSecondary,
                                ),
                              ],
                            ),
                          ),
                        ),
                        if (!isCollapsed)
                          ...g.items.map((item) {
                            final isSelected = item.route == widget.currentRoute;
                            return ListTile(
                              leading: Icon(
                                item.icon,
                                size: 20,
                                color: isSelected ? LuxuryColors.metallicGold : LuxuryColors.textSecondary,
                              ),
                              title: Text(
                                item.label,
                                style: TextStyle(
                                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                                  color: isSelected ? LuxuryColors.metallicGold : LuxuryColors.textOnDark,
                                ),
                              ),
                              selected: isSelected,
                              onTap: () {
                                widget.onRouteSelected(item.route);
                                Navigator.pop(context);
                              },
                            );
                          }),
                      ],
                    );
                  }).toList(),
                ),
              ),
              const Divider(color: LuxuryColors.softChampagne, height: 1),
              ListTile(
                leading: const Icon(Icons.logout, color: LuxuryColors.textSecondary),
                title: Text(
                  'خروج',
                  style: TextStyle(color: LuxuryColors.textOnDark),
                ),
                onTap: () async {
                  Navigator.pop(context);
                  await context.read<AuthProvider>().logout();
                  if (context.mounted) {
                    Navigator.of(context).pushNamedAndRemoveUntil('/login', (r) => false);
                  }
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
