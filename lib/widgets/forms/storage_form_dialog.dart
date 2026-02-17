import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/auth_provider.dart';
import '../../providers/app_provider.dart';
import '../form_modal.dart';
import '../luxury/custom_luxury_text_field.dart';

class StorageFormDialog extends StatefulWidget {
  final String? initialDate;
  final double? initialUsd;
  final double? initialAfn;
  final VoidCallback onSuccess;

  const StorageFormDialog({
    super.key,
    this.initialDate,
    this.initialUsd,
    this.initialAfn,
    required this.onSuccess,
  });

  static Future<void> show(
    BuildContext context, {
    String? date,
    double? usd,
    double? afn,
    required VoidCallback onSuccess,
  }) {
    return showDialog(
      context: context,
      builder: (ctx) => StorageFormDialog(
        initialDate: date,
        initialUsd: usd,
        initialAfn: afn,
        onSuccess: onSuccess,
      ),
    );
  }

  @override
  State<StorageFormDialog> createState() => _StorageFormDialogState();
}

class _StorageFormDialogState extends State<StorageFormDialog> {
  final _dateController = TextEditingController();
  final _usdController = TextEditingController();
  final _afnController = TextEditingController();

  @override
  void initState() {
    super.initState();
    if (widget.initialDate != null) {
      _dateController.text = widget.initialDate!.length >= 10
          ? widget.initialDate!.substring(0, 10)
          : widget.initialDate!;
    } else {
      final now = DateTime.now();
      _dateController.text =
          '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
    }
    _usdController.text = widget.initialUsd?.toStringAsFixed(0) ?? '';
    _afnController.text = widget.initialAfn?.toStringAsFixed(0) ?? '';
  }

  @override
  void dispose() {
    _dateController.dispose();
    _usdController.dispose();
    _afnController.dispose();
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
    final usd = double.tryParse(_usdController.text.trim()) ?? 0;
    final afn = double.tryParse(_afnController.text.trim()) ?? 0;
    final auth = context.read<AuthProvider>();
    final api = AppProvider.storageApi(auth);
    try {
      final ok = await api.set({
        'date': date,
        'usd': usd,
        'afn': afn,
      });
      if (ok) {
        widget.onSuccess();
        if (mounted) Navigator.of(context).pop();
        return true;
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
      title: widget.initialDate != null ? 'ویرایش دخل' : 'افزودن دخل',
      children: [
        CustomLuxuryTextField(
          controller: _dateController,
          labelText: 'تاریخ',
          hintText: 'YYYY-MM-DD',
        ),
        const SizedBox(height: 16),
        CustomLuxuryTextField(
          controller: _usdController,
          labelText: 'دلار (USD)',
          hintText: 'مبلغ دلار',
          keyboardType: TextInputType.number,
        ),
        const SizedBox(height: 16),
        CustomLuxuryTextField(
          controller: _afnController,
          labelText: 'افغانی (AFN)',
          hintText: 'مبلغ افغانی',
          keyboardType: TextInputType.number,
        ),
      ],
      onCancel: () => Navigator.of(context).pop(),
      onSubmit: _submit,
      submitLabel: 'ذخیره',
    );
  }
}
