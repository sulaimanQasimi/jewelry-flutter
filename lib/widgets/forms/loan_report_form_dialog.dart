import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/customer.dart';
import '../../providers/auth_provider.dart';
import '../../providers/app_provider.dart';
import '../../theme/luxury_colors.dart';
import '../form_modal.dart';
import '../luxury/custom_luxury_text_field.dart';

class LoanReportFormDialog extends StatefulWidget {
  final int? id;
  final int? initialCId;
  final String? initialCName;
  final double? initialAmount;
  final String? initialCurrency;
  final String? initialDate;
  final String? initialDetail;
  final VoidCallback onSuccess;

  const LoanReportFormDialog({
    super.key,
    this.id,
    this.initialCId,
    this.initialCName,
    this.initialAmount,
    this.initialCurrency,
    this.initialDate,
    this.initialDetail,
    required this.onSuccess,
  });

  static Future<void> showCreate(BuildContext context, VoidCallback onSuccess) {
    return showDialog(
      context: context,
      builder: (ctx) => LoanReportFormDialog(onSuccess: onSuccess),
    );
  }

  static Future<void> showEdit(
    BuildContext context, {
    required int id,
    required int cId,
    required String cName,
    required double amount,
    required String currency,
    String? date,
    required String detail,
    required VoidCallback onSuccess,
  }) {
    return showDialog(
      context: context,
      builder: (ctx) => LoanReportFormDialog(
        id: id,
        initialCId: cId,
        initialCName: cName,
        initialAmount: amount,
        initialCurrency: currency,
        initialDate: date,
        initialDetail: detail,
        onSuccess: onSuccess,
      ),
    );
  }

  @override
  State<LoanReportFormDialog> createState() => _LoanReportFormDialogState();
}

class _LoanReportFormDialogState extends State<LoanReportFormDialog> {
  final _amountController = TextEditingController();
  final _detailController = TextEditingController();
  final _dateController = TextEditingController();
  String _currency = 'افغانی';
  int? _cId;
  String _cName = '';
  List<Customer> _customers = [];

  @override
  void initState() {
    super.initState();
    _amountController.text = widget.initialAmount?.toString() ?? '';
    _detailController.text = widget.initialDetail ?? '';
    _currency = widget.initialCurrency ?? 'افغانی';
    _cId = widget.initialCId;
    _cName = widget.initialCName ?? '';
    if (widget.initialDate != null) {
      _dateController.text = widget.initialDate!.length >= 10
          ? widget.initialDate!.substring(0, 10)
          : widget.initialDate!;
    } else {
      final now = DateTime.now();
      _dateController.text =
          '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
    }
    _loadCustomers();
  }

  Future<void> _loadCustomers() async {
    try {
      final auth = context.read<AuthProvider>();
      final res = await AppProvider.customerApi(auth).getList(limit: 500);
      if (res.success && mounted) {
        setState(() => _customers = res.data);
      }
    } catch (_) {}
  }

  @override
  void dispose() {
    _amountController.dispose();
    _detailController.dispose();
    _dateController.dispose();
    super.dispose();
  }

  Future<bool> _submit() async {
    if (_cId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('مشتری را انتخاب کنید')),
      );
      return false;
    }
    final amountStr = _amountController.text.trim();
    final detail = _detailController.text.trim();
    if (amountStr.isEmpty || detail.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('مبلغ و جزئیات الزامی است')),
      );
      return false;
    }
    final amount = double.tryParse(amountStr);
    if (amount == null || amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('مبلغ باید عدد مثبت باشد')),
      );
      return false;
    }
    final auth = context.read<AuthProvider>();
    final api = AppProvider.loanReportApi(auth);
    try {
      final date = _dateController.text.trim().isNotEmpty
          ? _dateController.text.trim()
          : DateTime.now().toIso8601String().substring(0, 10);
      final payload = {
        'cId': _cId,
        'cName': _cName,
        'amount': amount,
        'currency': _currency,
        'detail': detail,
        'date': date,
      };
      if (widget.id != null) {
        final ok = await api.update(widget.id!, payload);
        if (ok) {
          widget.onSuccess();
          if (mounted) Navigator.of(context).pop();
          return true;
        }
      } else {
        final ok = await api.create(payload);
        if (ok) {
          widget.onSuccess();
          if (mounted) Navigator.of(context).pop();
          return true;
        }
      }
    } catch (_) {}
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('خطا در ذخیره')),
      );
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    return FormModal(
      title: widget.id != null ? 'ویرایش گزارش قرض' : 'افزودن گزارش قرض',
      children: [
        DropdownButtonFormField<int?>(
          value: _cId,
          decoration: InputDecoration(
            labelText: 'مشتری',
            filled: true,
            fillColor: LuxuryColors.champagneFill(0.12),
            border:
                OutlineInputBorder(borderRadius: BorderRadius.circular(20)),
          ),
          items: [
            const DropdownMenuItem(value: null, child: Text('انتخاب مشتری...')),
            ..._customers.map((c) => DropdownMenuItem(
                  value: c.id,
                  child: Text(c.customerName),
                )),
          ],
          onChanged: (v) {
            setState(() {
              _cId = v;
              if (v != null) {
                final customer = _customers.firstWhere((c) => c.id == v);
                _cName = customer.customerName;
              } else {
                _cName = '';
              }
            });
          },
        ),
        const SizedBox(height: 16),
        CustomLuxuryTextField(
          controller: _amountController,
          labelText: 'مبلغ',
          hintText: 'مبلغ',
          keyboardType: TextInputType.number,
        ),
        const SizedBox(height: 16),
        DropdownButtonFormField<String>(
          value: _currency,
          decoration: InputDecoration(
            labelText: 'واحد پول',
            filled: true,
            fillColor: LuxuryColors.champagneFill(0.12),
            border:
                OutlineInputBorder(borderRadius: BorderRadius.circular(20)),
          ),
          items: const [
            DropdownMenuItem(value: 'افغانی', child: Text('افغانی')),
            DropdownMenuItem(value: 'دالر', child: Text('دالر')),
          ],
          onChanged: (v) => setState(() => _currency = v ?? 'افغانی'),
        ),
        const SizedBox(height: 16),
        CustomLuxuryTextField(
          controller: _dateController,
          labelText: 'تاریخ',
          hintText: 'YYYY-MM-DD',
        ),
        const SizedBox(height: 16),
        CustomLuxuryTextField(
          controller: _detailController,
          labelText: 'جزئیات',
          hintText: 'جزئیات قرض',
        ),
      ],
      onCancel: () => Navigator.of(context).pop(),
      onSubmit: _submit,
      submitLabel: widget.id != null ? 'به‌روزرسانی' : 'ذخیره',
    );
  }
}
