import 'package:flutter/material.dart';

import '../theme/luxury_colors.dart';

/// Placeholder for فروش جنس - full implementation requires Cart, SearchProduct, SearchCustomer
class SaleProductScreen extends StatelessWidget {
  final bool inShell;

  const SaleProductScreen({super.key, this.inShell = false});

  @override
  Widget build(BuildContext context) {
    final body = Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.shopping_cart_checkout, size: 80, color: LuxuryColors.metallicGold.withOpacity(0.6)),
          const SizedBox(height: 24),
          Text(
            'فروش جنس',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: LuxuryColors.textOnDark,
                ),
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: Text(
              'صفحه فروش جنس با جستجوی محصول، انتخاب مشتری و ثبت بل در نسخه بعدی اضافه خواهد شد.',
              textAlign: TextAlign.center,
              style: TextStyle(color: LuxuryColors.textSecondary),
            ),
          ),
        ],
      ),
    );

    if (inShell) return body;
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(title: const Text('فروش جنس')),
        body: body,
      ),
    );
  }
}
