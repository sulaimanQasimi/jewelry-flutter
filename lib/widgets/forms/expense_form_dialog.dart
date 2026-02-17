import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/auth_provider.dart';
import '../../providers/app_provider.dart';
import '../../theme/luxury_colors.dart';
import '../form_modal.dart';
import '../luxury/custom_luxury_text_field.dart';

class ExpenseFormDialog extends StatefulWidget {
  final int? id;
  final String? initialType;
  final String? initialDetail;
  final double? initialPrice;
  final String? initialCurrency;
  final String? initialDate;
  final VoidCallback onSuccess;

  const ExpenseFormDialog({
    super.key,
    this.id,
    this.initialType,
    this.initialDetail,
    this.initialPrice,
    this.initialCurrency,
    this.initialDate,
    required this.onSuccess,
  });

  static Future<void> showCreate(BuildContext context, VoidCallback onSuccess) {
    return showDialog(
      context: context,
      builder: (ctx) => ExpenseFormDialog(onSuccess: onSuccess),
    );
  }

  static Future<void> showEdit(
    BuildContext context, {
    required int id,
    required String type,
    required String detail,
    required double price,
    required String currency,
    required String date,
    required VoidCallback onSuccess,
  }) {
    return showDialog(
      context: context,
      builder: (ctx) => ExpenseFormDialog(
        id: id,
        initialType: type,
        initialDetail: detail,
        initialPrice: price,
        initialCurrency: currency,
        initialDate: date,
        onSuccess: onSuccess,
      ),
    );
  }

  @override
  State<ExpenseFormDialog> createState() => _ExpenseFormDialogState();
}

class _ExpenseFormDialogState extends State<ExpenseFormDialog> {
  final _typeController = TextEditingController();
  final _detailController = TextEditingController();
  final _priceController = TextEditingController();
  String _currency = 'افغانی';

  @override
  void initState() {
    super.initState();
    _typeController.text = widget.initialType ?? '';
    _detailController.text = widget.initialDetail ?? '';
    _priceController.text = widget.initialPrice?.toString() ?? '';
    _currency = widget.initialCurrency ?? 'افغانی';
    if (widget.initialDate != null) {
      _dateController.text = widget.initialDate!.length >= 10 ? widget.initialDate!.substring(0, 10) : widget.initialDate!;
    } else {
      final now = DateTime.now();
      _dateController.text = '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
    }
  }

  final _dateController = TextEditingController();

  @override
  void dispose() {
    _typeController.dispose();
    _detailController.dispose();
    _priceController.dispose();
    _dateController.dispose();
    super.dispose();
  }

  Future<bool> _submit() async {
    final type = _typeController.text.trim();
    final detail = _detailController.text.trim();
    final priceStr = _priceController.text.trim();
    if (type.isEmpty || detail.isEmpty || priceStr.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('نوع، جزئیات و مبلغ را وارد کنید')),
      );
      return false;
    }
    final price = double.tryParse(priceStr);
    if (price == null || price < 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('مبلغ معتبر وارد کنید')),
      );
      return false;
    }
    final auth = context.read<AuthProvider>();
    final api = AppProvider.expenseApi(auth);
    try {
      final date = _dateController.text.trim().isNotEmpty
          ? _dateController.text.trim()
          : DateTime.now().toIso8601String().substring(0, 10);
      final payload = {
        'type': type,
        'detail': detail,
        'price': price,
        'currency': _currency,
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
      title: widget.id != null ? 'ویرایش مصرف' : 'افزودن مصرف',
      children: [
        CustomLuxuryTextField(
          controller: _typeController,
          labelText: 'نوع',
          hintText: 'نوع مصارف',
        ),
        const SizedBox(height: 16),
        DropdownButtonFormField<String>(
          value: _currency,
          decoration: InputDecoration(
            labelText: 'واحد پول',
            filled: true,
            fillColor: LuxuryColors.champagneFill(0.12),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(20)),
          ),
          items: const [
            DropdownMenuItem(value: 'افغانی', child: Text('افغانی')),
            DropdownMenuItem(value: 'دالر', child: Text('دالر')),
          ],
          onChanged: (v) => setState(() => _currency = v ?? 'افغانی'),
        ),
        const SizedBox(height: 16),
        CustomLuxuryTextField(
          controller: _priceController,
          labelText: 'مبلغ',
          hintText: 'مبلغ',
          keyboardType: TextInputType.number,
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
          hintText: 'جزئیات مصارف',
        ),
      ],
      onCancel: () => Navigator.of(context).pop(),
      onSubmit: _submit,
      submitLabel: widget.id != null ? 'به‌روزرسانی' : 'ذخیره',
    );
  }
}
