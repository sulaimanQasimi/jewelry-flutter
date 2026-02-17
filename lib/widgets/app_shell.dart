import 'package:flutter/material.dart';

import '../screens/company_info_screen.dart';
import '../screens/currency_rates_screen.dart';
import '../screens/customers_screen.dart';
import '../screens/daily_report_screen.dart';
import '../screens/dashboard_screen.dart';
import '../screens/expenses_screen.dart';
import '../screens/loan_reports_screen.dart';
import '../screens/personal_expenses_screen.dart';
import '../screens/persons_screen.dart';
import '../screens/product_masters_screen.dart';
import '../screens/products_screen.dart';
import '../screens/purchases_screen.dart';
import '../screens/report_screen.dart';
import '../screens/sale_product_screen.dart';
import '../screens/storage_screen.dart';
import '../screens/store/store_cart_screen.dart';
import '../screens/store/store_home_screen.dart';
import '../screens/store/store_list_screen.dart';
import '../screens/suppliers_screen.dart';
import '../screens/traders_screen.dart';
import '../utils/responsive.dart';
import 'app_drawer.dart';
import 'luxury/luxury_bottom_nav.dart';
import '../screens/placeholder_screen.dart';

class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  String _currentRoute = AppRoutes.dashboard;

  static final _navItems = [
    LuxuryNavItem(label: 'خانه', icon: Icons.home_outlined, activeIcon: Icons.home),
    LuxuryNavItem(label: 'محصولات', icon: Icons.category_outlined, activeIcon: Icons.category),
    LuxuryNavItem(label: 'فروشگاه', icon: Icons.diamond_outlined, activeIcon: Icons.diamond),
    LuxuryNavItem(label: 'سبد', icon: Icons.shopping_cart_outlined, activeIcon: Icons.shopping_cart),
    LuxuryNavItem(label: 'پروفایل', icon: Icons.person_outline, activeIcon: Icons.person),
  ];

  static const _bottomNavRoutes = [
    AppRoutes.dashboard,
    AppRoutes.products,
    AppRoutes.saleProduct,
    null, // cart - placeholder
    null, // profile - placeholder
  ];

  int get _bottomNavIndex {
    if (_currentRoute == 'cart') return 3;
    if (_currentRoute == 'profile') return 4;
    final i = _bottomNavRoutes.indexOf(_currentRoute);
    if (i >= 0) return i;
    return 0;
  }

  Widget _buildBody() {
    Widget screen;
    switch (_currentRoute) {
      case AppRoutes.dashboard:
        screen = StoreHomeScreen(
          onGetStarted: () => setState(() => _currentRoute = AppRoutes.products),
        );
        break;
      case 'store-list':
        screen = const StoreListScreen();
        break;
      case 'cart':
        screen = const StoreCartScreen(inShell: true);
        break;
      case 'profile':
        screen = const PlaceholderScreen(title: 'پروفایل', icon: Icons.person);
        break;
      case AppRoutes.saleProduct:
        screen = const SaleProductScreen(inShell: true);
        break;
      case AppRoutes.productFromSupplier:
        screen = const PlaceholderScreen(title: 'خرید جنس از تمویل کننده', icon: Icons.shopping_bag);
        break;
      case AppRoutes.purchases:
        screen = const PurchasesScreen(inShell: true);
        break;
      case AppRoutes.addFragment:
        screen = const PlaceholderScreen(title: 'خرید شکسته', icon: Icons.extension);
        break;
      case AppRoutes.products:
        screen = const StoreListScreen();
        break;
      case AppRoutes.productMasters:
        screen = const ProductMastersScreen(inShell: true);
        break;
      case AppRoutes.registerProduct:
        screen = const PlaceholderScreen(title: 'ثبت اجناس شکسته', icon: Icons.add_circle_outline);
        break;
      case AppRoutes.registerSupplierProduct:
        screen = const PlaceholderScreen(title: 'ثبت اجناس', icon: Icons.add_box);
        break;
      case AppRoutes.warehouse:
        screen = const StorageScreen(inShell: true);
        break;
      case AppRoutes.expenses:
        screen = const ExpensesScreen(inShell: true);
        break;
      case AppRoutes.personalExpenses:
        screen = const PersonalExpensesScreen(inShell: true);
        break;
      case AppRoutes.currencyRates:
        screen = const CurrencyRatesScreen(inShell: true);
        break;
      case AppRoutes.customerRegistration:
        screen = const CustomersScreen(inShell: true);
        break;
      case AppRoutes.loanManagement:
        screen = const PlaceholderScreen(title: 'بلانس مشتریان', icon: Icons.credit_card);
        break;
      case AppRoutes.loanReports:
        screen = const LoanReportsScreen(inShell: true);
        break;
      case AppRoutes.suppliers:
        screen = const SuppliersScreen(inShell: true);
        break;
      case AppRoutes.persons:
        screen = const PersonsScreen(inShell: true);
        break;
      case AppRoutes.newTrade:
        screen = const TradersScreen(inShell: true);
        break;
      case AppRoutes.dailyReport:
        screen = const DailyReportScreen(inShell: true);
        break;
      case AppRoutes.report:
        screen = const ReportScreen(inShell: true);
        break;
      case AppRoutes.companyInfo:
        screen = const CompanyInfoScreen(inShell: true);
        break;
      default:
        screen = const DashboardScreen(inShell: true);
    }
    return KeyedSubtree(key: ValueKey<String>(_currentRoute), child: screen);
  }

  String _currentTitle() {
    const titles = {
      AppRoutes.dashboard: 'داشبورد',
      AppRoutes.saleProduct: 'فروش جنس',
      AppRoutes.productFromSupplier: 'خرید جنس از تمویل کننده',
      AppRoutes.purchases: 'خریدها',
      AppRoutes.addFragment: 'خرید شکسته',
      AppRoutes.products: 'اجناس',
      AppRoutes.productMasters: 'محصولات اصلی',
      AppRoutes.registerProduct: 'ثبت اجناس شکسته',
      AppRoutes.registerSupplierProduct: 'ثبت اجناس',
      AppRoutes.warehouse: 'انبار',
      AppRoutes.expenses: 'مصارف',
      AppRoutes.personalExpenses: 'مصارف شخصی',
      AppRoutes.currencyRates: 'نرخ ارز',
      AppRoutes.customerRegistration: 'ثبت مشتریان',
      AppRoutes.loanManagement: 'بلانس مشتریان',
      AppRoutes.loanReports: 'گزارش قرض',
      AppRoutes.suppliers: 'تمویل کنندگان',
      AppRoutes.persons: 'اشخاص',
      AppRoutes.newTrade: 'معامله داران',
      AppRoutes.dailyReport: 'گزارش یومیه',
      AppRoutes.report: 'گزارشات',
      AppRoutes.companyInfo: 'درباره ما',
    };
    return titles[_currentRoute] ??
        (_currentRoute == 'cart' ? 'سبد خرید' : _currentRoute == 'profile' ? 'پروفایل' : 'داشبورد');
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = Responsive.isMobile(context);
    final effectiveRoute = _currentRoute;
    final hideAppBar = effectiveRoute == AppRoutes.dashboard ||
        effectiveRoute == 'store-list';

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: hideAppBar
            ? null
            : AppBar(
                title: Text(_currentTitle()),
                leading: Builder(
                  builder: (context) => IconButton(
                    icon: const Icon(Icons.menu),
                    onPressed: () => Scaffold.of(context).openDrawer(),
                  ),
                ),
              ),
        drawer: AppDrawer(
          currentRoute: _currentRoute,
          onRouteSelected: (route) => setState(() => _currentRoute = route),
        ),
        body: AnimatedSwitcher(
          duration: const Duration(milliseconds: 300),
          switchInCurve: Curves.easeInOutCubic,
          switchOutCurve: Curves.easeInOutCubic,
          child: KeyedSubtree(
            key: ValueKey<String>(effectiveRoute),
            child: _buildBody(),
          ),
        ),
        bottomNavigationBar: isMobile
            ? LuxuryBottomNav(
                currentIndex: _bottomNavIndex >= 0 ? _bottomNavIndex : 0,
                onTap: (index) {
                  if (index == 2) {
                    setState(() => _currentRoute = AppRoutes.saleProduct);
                  } else if (index == 3) {
                    setState(() => _currentRoute = 'cart');
                  } else if (index == 4) {
                    setState(() => _currentRoute = 'profile');
                  } else {
                    setState(() => _currentRoute = _bottomNavRoutes[index] ?? AppRoutes.dashboard);
                  }
                },
                items: _navItems,
                showCenterButton: true,
              )
            : null,
      ),
    );
  }
}
