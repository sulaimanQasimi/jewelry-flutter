import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/auth_provider.dart';
import '../../providers/app_provider.dart';
import '../form_modal.dart';
import '../luxury/custom_luxury_text_field.dart';

class CurrencyRateFormDialog extends StatefulWidget {
  final int? id;
  final String? initialDate;
  final double? initialUsdToAfn;
  final VoidCallback onSuccess;

  const CurrencyRateFormDialog({
    super.key,
    this.id,
    this.initialDate,
    this.initialUsdToAfn,
    required this.onSuccess,
  });

  static Future<void> showCreate(BuildContext context, VoidCallback onSuccess) {
    return showDialog(
      context: context,
      builder: (ctx) => CurrencyRateFormDialog(onSuccess: onSuccess),
    );
  }

  static Future<void> showEdit(
    BuildContext context, {
    required int id,
    required String date,
    required double usdToAfn,
    required VoidCallback onSuccess,
  }) {
    return showDialog(
      context: context,
      builder: (ctx) => CurrencyRateFormDialog(
        id: id,
        initialDate: date,
        initialUsdToAfn: usdToAfn,
        onSuccess: onSuccess,
      ),
    );
  }

  @override
  State<CurrencyRateFormDialog> createState() => _CurrencyRateFormDialogState();
}

class _CurrencyRateFormDialogState extends State<CurrencyRateFormDialog> {
  final _dateController = TextEditingController();
  final _rateController = TextEditingController();

  @override
  void initState() {
    super.initState();
    if (widget.initialDate != null) {
      _dateController.text = widget.initialDate!.length >= 10 ? widget.initialDate!.substring(0, 10) : widget.initialDate!;
    } else {
      final now = DateTime.now();
      _dateController.text = '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
    }
    _rateController.text = widget.initialUsdToAfn?.toString() ?? '';
  }

  @override
  void dispose() {
    _dateController.dispose();
    _rateController.dispose();
    super.dispose();
  }

  Future<bool> _submit() async {
    final date = _dateController.text.trim();
    if (date.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('تاریخ الزامی است')),
      );
      return false;
    }
    final rate = double.tryParse(_rateController.text.trim());
    if (rate == null || rate <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('نرخ ارز باید عدد مثبت باشد')),
      );
      return false;
    }
    final auth = context.read<AuthProvider>();
    final api = AppProvider.currencyRateApi(auth);
    try {
      if (widget.id != null) {
        final ok = await api.update(widget.id!, {'date': date, 'usdToAfn': rate});
        if (ok) {
          widget.onSuccess();
          if (mounted) Navigator.of(context).pop();
          return true;
        }
      } else {
        final ok = await api.create({'date': date, 'usdToAfn': rate});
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
      title: widget.id != null ? 'ویرایش نرخ ارز' : 'افزودن نرخ ارز',
      children: [
        CustomLuxuryTextField(
          controller: _dateController,
          labelText: 'تاریخ',
          hintText: 'YYYY-MM-DD',
        ),
        const SizedBox(height: 16),
        CustomLuxuryTextField(
          controller: _rateController,
          labelText: 'نرخ دالر به افغانی',
          hintText: 'نرخ',
          keyboardType: TextInputType.number,
        ),
      ],
      onCancel: () => Navigator.of(context).pop(),
      onSubmit: _submit,
      submitLabel: widget.id != null ? 'به‌روزرسانی' : 'ذخیره',
    );
  }
}
