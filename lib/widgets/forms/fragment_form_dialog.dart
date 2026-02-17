import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/auth_provider.dart';
import '../../providers/app_provider.dart';
import '../../theme/luxury_colors.dart';
import '../form_modal.dart';
import '../luxury/custom_luxury_text_field.dart';

class FragmentFormDialog extends StatefulWidget {
  final int? id;
  final double? initialGram;
  final double? initialWareHouse;
  final double? initialChangedToPasa;
  final double? initialRemain;
  final double? initialAmount;
  final String? initialDetail;
  final bool? initialIsCompleted;
  final VoidCallback onSuccess;

  const FragmentFormDialog({
    super.key,
    this.id,
    this.initialGram,
    this.initialWareHouse,
    this.initialChangedToPasa,
    this.initialRemain,
    this.initialAmount,
    this.initialDetail,
    this.initialIsCompleted,
    required this.onSuccess,
  });

  static Future<void> showCreate(BuildContext context, VoidCallback onSuccess) {
    return showDialog(
      context: context,
      builder: (ctx) => FragmentFormDialog(onSuccess: onSuccess),
    );
  }

  static Future<void> showEdit(
    BuildContext context, {
    required int id,
    required double gram,
    double wareHouse = 0,
    double changedToPasa = 0,
    double? remain,
    required double amount,
    String? detail,
    bool isCompleted = false,
    required VoidCallback onSuccess,
  }) {
    return showDialog(
      context: context,
      builder: (ctx) => FragmentFormDialog(
        id: id,
        initialGram: gram,
        initialWareHouse: wareHouse,
        initialChangedToPasa: changedToPasa,
        initialRemain: remain,
        initialAmount: amount,
        initialDetail: detail,
        initialIsCompleted: isCompleted,
        onSuccess: onSuccess,
      ),
    );
  }

  @override
  State<FragmentFormDialog> createState() => _FragmentFormDialogState();
}

class _FragmentFormDialogState extends State<FragmentFormDialog> {
  final _gramController = TextEditingController();
  final _wareHouseController = TextEditingController();
  final _changedToPasaController = TextEditingController();
  final _remainController = TextEditingController();
  final _amountController = TextEditingController();
  final _detailController = TextEditingController();
  bool _isCompleted = false;

  @override
  void initState() {
    super.initState();
    _gramController.text = widget.initialGram?.toString() ?? '';
    _wareHouseController.text = widget.initialWareHouse?.toString() ?? '0';
    _changedToPasaController.text =
        widget.initialChangedToPasa?.toString() ?? '0';
    _remainController.text = widget.initialRemain?.toString() ?? '';
    _amountController.text = widget.initialAmount?.toString() ?? '';
    _detailController.text = widget.initialDetail ?? '';
    _isCompleted = widget.initialIsCompleted ?? false;
  }

  @override
  void dispose() {
    _gramController.dispose();
    _wareHouseController.dispose();
    _changedToPasaController.dispose();
    _remainController.dispose();
    _amountController.dispose();
    _detailController.dispose();
    super.dispose();
  }

  Future<bool> _submit() async {
    final gramStr = _gramController.text.trim();
    final amountStr = _amountController.text.trim();
    if (gramStr.isEmpty || amountStr.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('گرم و مبلغ الزامی است')),
      );
      return false;
    }
    final gram = double.tryParse(gramStr);
    final amount = double.tryParse(amountStr);
    if (gram == null || gram <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('گرم باید عدد مثبت باشد')),
      );
      return false;
    }
    if (amount == null || amount < 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('مبلغ معتبر وارد کنید')),
      );
      return false;
    }
    final wareHouse =
        double.tryParse(_wareHouseController.text.trim()) ?? 0;
    final changedToPasa =
        double.tryParse(_changedToPasaController.text.trim()) ?? 0;
    final remainStr = _remainController.text.trim();
    final remain = remainStr.isEmpty ? null : double.tryParse(remainStr);

    final auth = context.read<AuthProvider>();
    final api = AppProvider.fragmentApi(auth);
    try {
      final payload = {
        'gram': gram,
        'wareHouse': wareHouse,
        'changedToPasa': changedToPasa,
        'remain': remain,
        'amount': amount,
        'detail': _detailController.text.trim().isEmpty
            ? null
            : _detailController.text.trim(),
        'isCompleted': _isCompleted,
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
      title: widget.id != null ? 'ویرایش شکسته' : 'افزودن شکسته',
      children: [
        CustomLuxuryTextField(
          controller: _gramController,
          labelText: 'گرم',
          hintText: 'وزن به گرم',
          keyboardType: TextInputType.number,
        ),
        const SizedBox(height: 16),
        CustomLuxuryTextField(
          controller: _wareHouseController,
          labelText: 'انبار',
          hintText: 'مقدار انبار',
          keyboardType: TextInputType.number,
        ),
        const SizedBox(height: 16),
        CustomLuxuryTextField(
          controller: _changedToPasaController,
          labelText: 'تبدیل به پاسا',
          hintText: 'مقدار تبدیل شده',
          keyboardType: TextInputType.number,
        ),
        const SizedBox(height: 16),
        CustomLuxuryTextField(
          controller: _remainController,
          labelText: 'باقی‌مانده',
          hintText: 'باقی‌مانده (اختیاری)',
          keyboardType: TextInputType.number,
        ),
        const SizedBox(height: 16),
        CustomLuxuryTextField(
          controller: _amountController,
          labelText: 'مبلغ',
          hintText: 'مبلغ',
          keyboardType: TextInputType.number,
        ),
        const SizedBox(height: 16),
        CustomLuxuryTextField(
          controller: _detailController,
          labelText: 'توضیحات',
          hintText: 'توضیحات (اختیاری)',
        ),
        const SizedBox(height: 16),
        CheckboxListTile(
          title: Text('تکمیل شده', style: TextStyle(color: LuxuryColors.textOnDark)),
          value: _isCompleted,
          onChanged: (v) => setState(() => _isCompleted = v ?? false),
          activeColor: LuxuryColors.metallicGold,
        ),
      ],
      onCancel: () => Navigator.of(context).pop(),
      onSubmit: _submit,
      submitLabel: widget.id != null ? 'به‌روزرسانی' : 'ذخیره',
    );
  }
}
