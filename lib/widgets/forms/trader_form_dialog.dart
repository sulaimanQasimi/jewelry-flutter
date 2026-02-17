import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/auth_provider.dart';
import '../../providers/app_provider.dart';
import '../form_modal.dart';
import '../luxury/custom_luxury_text_field.dart';

class TraderFormDialog extends StatefulWidget {
  final int? id;
  final String? initialName;
  final String? initialPhone;
  final String? initialAddress;
  final VoidCallback onSuccess;

  const TraderFormDialog({
    super.key,
    this.id,
    this.initialName,
    this.initialPhone,
    this.initialAddress,
    required this.onSuccess,
  });

  static Future<void> showCreate(BuildContext context, VoidCallback onSuccess) {
    return showDialog(
      context: context,
      builder: (ctx) => TraderFormDialog(onSuccess: onSuccess),
    );
  }

  static Future<void> showEdit(
    BuildContext context, {
    required int id,
    required String name,
    required String phone,
    String? address,
    required VoidCallback onSuccess,
  }) {
    return showDialog(
      context: context,
      builder: (ctx) => TraderFormDialog(
        id: id,
        initialName: name,
        initialPhone: phone,
        initialAddress: address,
        onSuccess: onSuccess,
      ),
    );
  }

  @override
  State<TraderFormDialog> createState() => _TraderFormDialogState();
}

class _TraderFormDialogState extends State<TraderFormDialog> {
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _addressController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _nameController.text = widget.initialName ?? '';
    _phoneController.text = widget.initialPhone ?? '';
    _addressController.text = widget.initialAddress ?? '';
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  Future<bool> _submit() async {
    final name = _nameController.text.trim();
    final phone = _phoneController.text.trim();
    if (name.isEmpty || phone.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('نام و شماره تماس الزامی است')),
      );
      return false;
    }
    final auth = context.read<AuthProvider>();
    final api = AppProvider.traderApi(auth);
    try {
      if (widget.id != null) {
        final ok = await api.update(widget.id!, {
          'name': name,
          'phone': phone,
          'address': _addressController.text.trim().isEmpty ? null : _addressController.text.trim(),
        });
        if (ok) {
          widget.onSuccess();
          if (mounted) Navigator.of(context).pop();
          return true;
        }
      } else {
        final ok = await api.create({
          'name': name,
          'phone': phone,
          'address': _addressController.text.trim().isEmpty ? null : _addressController.text.trim(),
        });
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
      title: widget.id != null ? 'ویرایش معامله‌دار' : 'افزودن معامله‌دار',
      children: [
        CustomLuxuryTextField(
          controller: _nameController,
          labelText: 'نام',
          hintText: 'نام معامله‌دار',
        ),
        const SizedBox(height: 16),
        CustomLuxuryTextField(
          controller: _phoneController,
          labelText: 'شماره تماس',
          hintText: 'شماره تماس',
          keyboardType: TextInputType.phone,
        ),
        const SizedBox(height: 16),
        CustomLuxuryTextField(
          controller: _addressController,
          labelText: 'آدرس',
          hintText: 'آدرس (اختیاری)',
        ),
      ],
      onCancel: () => Navigator.of(context).pop(),
      onSubmit: _submit,
      submitLabel: widget.id != null ? 'به‌روزرسانی' : 'ذخیره',
    );
  }
}
