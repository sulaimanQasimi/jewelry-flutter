import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';

import '../models/company.dart';
import '../providers/auth_provider.dart';
import '../providers/app_provider.dart';
import '../theme/luxury_colors.dart';

class CompanyInfoScreen extends StatefulWidget {
  final bool inShell;

  const CompanyInfoScreen({super.key, this.inShell = false});

  @override
  State<CompanyInfoScreen> createState() => _CompanyInfoScreenState();
}

class _CompanyInfoScreenState extends State<CompanyInfoScreen> {
  Company? _company;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final auth = context.read<AuthProvider>();
      final res = await AppProvider.companyApi(auth).getCompanyData();
      if (res.success) {
        setState(() {
          _company = res.company;
          _loading = false;
        });
      } else {
        setState(() {
          _error = res.message ?? 'خطا در بارگذاری';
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

  @override
  Widget build(BuildContext context) {
    Widget body;
    if (_loading) {
      body = const Center(child: CircularProgressIndicator());
    } else if (_error != null) {
      body = Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 64, color: LuxuryColors.textSecondary),
            const SizedBox(height: 16),
            Text(_error!, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            TextButton(
              onPressed: _load,
              child: const Text('تلاش مجدد'),
            ),
          ],
        ),
      );
    } else if (_company == null) {
      body = Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.business_outlined, size: 64, color: LuxuryColors.textSecondary),
            const SizedBox(height: 16),
            Text(
              'اطلاعات شرکت ثبت نشده',
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ],
        ),
      );
    } else {
      final c = _company!;
      body = SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Card(
              elevation: 4,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        CircleAvatar(
                          radius: 40,
                          backgroundColor: LuxuryColors.metallicGold.withOpacity(0.2),
                          child: Icon(Icons.business, size: 48, color: LuxuryColors.metallicGold),
                        ),
                        const SizedBox(width: 20),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                c.companyName,
                                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                                      fontWeight: FontWeight.bold,
                                      color: LuxuryColors.textOnDark,
                                    ),
                              ),
                              if (c.slogan != null && c.slogan!.isNotEmpty)
                                Text(
                                  c.slogan!,
                                  style: TextStyle(
                                    color: LuxuryColors.softChampagne.withOpacity(0.9),
                                    fontStyle: FontStyle.italic,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    _InfoRow(icon: Icons.phone, label: 'تلفن', value: c.phone),
                    if (c.email != null && c.email!.isNotEmpty)
                      _InfoRow(icon: Icons.email, label: 'ایمیل', value: c.email!),
                    _InfoRow(icon: Icons.location_on, label: 'آدرس', value: c.address),
                  ],
                ),
              ),
            ).animate().fadeIn(duration: 400.ms).slideY(begin: 0.05, end: 0, curve: Curves.easeOut),
          ],
        ),
      );
    }

    if (widget.inShell) return body;
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(title: const Text('درباره ما')),
        body: body,
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _InfoRow({required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: LuxuryColors.metallicGold),
          const SizedBox(width: 12),
          Text('$label: ', style: const TextStyle(fontWeight: FontWeight.w600)),
          Expanded(child: Text(value, style: TextStyle(color: LuxuryColors.textSecondary))),
        ],
      ),
    );
  }
}
