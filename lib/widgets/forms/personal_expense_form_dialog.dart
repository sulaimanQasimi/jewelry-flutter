import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/auth_provider.dart';
import '../../providers/app_provider.dart';
import '../../theme/luxury_colors.dart';
import '../form_modal.dart';
import '../luxury/custom_luxury_text_field.dart';

class PersonalExpenseFormDialog extends StatefulWidget {
  final int? id;
  final String? initialName;
  final double? initialAmount;
  final String? initialCurrency;
  final String? initialDetail;
  final int? initialPersonId;
  final VoidCallback onSuccess;

  const PersonalExpenseFormDialog({
    super.key,
    this.id,
    this.initialName,
    this.initialAmount,
    this.initialCurrency,
    this.initialDetail,
    this.initialPersonId,
    required this.onSuccess,
  });

  static Future<void> showCreate(BuildContext context, VoidCallback onSuccess) {
    return showDialog(
      context: context,
      builder: (ctx) => PersonalExpenseFormDialog(onSuccess: onSuccess),
    );
  }

  static Future<void> showEdit(
    BuildContext context, {
    required int id,
    required String name,
    required double amount,
    required String currency,
    String? detail,
    int? personId,
    required VoidCallback onSuccess,
  }) {
    return showDialog(
      context: context,
      builder: (ctx) => PersonalExpenseFormDialog(
        id: id,
        initialName: name,
        initialAmount: amount,
        initialCurrency: currency,
        initialDetail: detail,
        initialPersonId: personId,
        onSuccess: onSuccess,
      ),
    );
  }

  @override
  State<PersonalExpenseFormDialog> createState() => _PersonalExpenseFormDialogState();
}

class _PersonalExpenseFormDialogState extends State<PersonalExpenseFormDialog> {
  final _nameController = TextEditingController();
  final _amountController = TextEditingController();
  final _detailController = TextEditingController();
  String _currency = 'افغانی';
  int? _personId;
  List<Map<String, dynamic>> _persons = [];

  @override
  void initState() {
    super.initState();
    _nameController.text = widget.initialName ?? '';
    _amountController.text = widget.initialAmount?.toString() ?? '';
    _detailController.text = widget.initialDetail ?? '';
    _currency = widget.initialCurrency ?? 'افغانی';
    _personId = widget.initialPersonId;
    _loadPersons();
  }

  Future<void> _loadPersons() async {
    try {
      final auth = context.read<AuthProvider>();
      final res = await AppProvider.personApi(auth).getList(limit: 500);
      if (res.success && mounted) {
        setState(() {
          _persons = res.data.map((p) => {'id': p.id, 'name': p.name}).toList();
        });
      }
    } catch (_) {}
  }

  @override
  void dispose() {
    _nameController.dispose();
    _amountController.dispose();
    _detailController.dispose();
    super.dispose();
  }

  Future<bool> _submit() async {
    final name = _nameController.text.trim();
    final amountStr = _amountController.text.trim();
    if (name.isEmpty || amountStr.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('نام و مبلغ الزامی است')),
      );
      return false;
    }
    final amount = double.tryParse(amountStr);
    if (amount == null || amount < 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('مبلغ معتبر وارد کنید')),
      );
      return false;
    }
    final auth = context.read<AuthProvider>();
    final api = AppProvider.personalExpenseApi(auth);
    try {
      final payload = {
        'name': name,
        'amount': amount,
        'currency': _currency,
        'detail': _detailController.text.trim().isEmpty ? null : _detailController.text.trim(),
        if (_personId != null) 'personId': _personId,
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
      title: widget.id != null ? 'ویرایش مصرف شخصی' : 'افزودن مصرف شخصی',
      children: [
        CustomLuxuryTextField(
          controller: _nameController,
          labelText: 'نام',
          hintText: 'نام مصرف',
        ),
        const SizedBox(height: 16),
        if (_persons.isNotEmpty)
          DropdownButtonFormField<int?>(
            value: _personId,
            decoration: InputDecoration(
              labelText: 'شخص',
              filled: true,
              fillColor: LuxuryColors.champagneFill(0.12),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(20)),
            ),
            items: [
              const DropdownMenuItem(value: null, child: Text('—')),
              ..._persons.map((p) => DropdownMenuItem(
                    value: p['id'] as int,
                    child: Text(p['name'] as String),
                  )),
            ],
            onChanged: (v) => setState(() => _personId = v),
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
          controller: _amountController,
          labelText: 'مبلغ',
          hintText: 'مبلغ',
          keyboardType: TextInputType.number,
        ),
        const SizedBox(height: 16),
        CustomLuxuryTextField(
          controller: _detailController,
          labelText: 'جزئیات',
          hintText: 'جزئیات',
        ),
      ],
      onCancel: () => Navigator.of(context).pop(),
      onSubmit: _submit,
      submitLabel: widget.id != null ? 'به‌روزرسانی' : 'ذخیره',
    );
  }
}
