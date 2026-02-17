import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/auth_provider.dart';
import '../../providers/app_provider.dart';
import '../form_modal.dart';
import '../luxury/custom_luxury_text_field.dart';

class PersonFormDialog extends StatefulWidget {
  final int? id;
  final String? initialName;
  final String? initialPhone;
  final VoidCallback onSuccess;

  const PersonFormDialog({
    super.key,
    this.id,
    this.initialName,
    this.initialPhone,
    required this.onSuccess,
  });

  static Future<void> showCreate(BuildContext context, VoidCallback onSuccess) {
    return showDialog(
      context: context,
      builder: (ctx) => PersonFormDialog(onSuccess: onSuccess),
    );
  }

  static Future<void> showEdit(
    BuildContext context, {
    required int id,
    required String name,
    required String phone,
    required VoidCallback onSuccess,
  }) {
    return showDialog(
      context: context,
      builder: (ctx) => PersonFormDialog(
        id: id,
        initialName: name,
        initialPhone: phone,
        onSuccess: onSuccess,
      ),
    );
  }

  @override
  State<PersonFormDialog> createState() => _PersonFormDialogState();
}

class _PersonFormDialogState extends State<PersonFormDialog> {
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _nameController.text = widget.initialName ?? '';
    _phoneController.text = widget.initialPhone ?? '';
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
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
    final api = AppProvider.personApi(auth);
    try {
      if (widget.id != null) {
        final ok = await api.update(widget.id!, {'name': name, 'phone': phone});
        if (ok) {
          widget.onSuccess();
          if (mounted) Navigator.of(context).pop();
          return true;
        }
      } else {
        final ok = await api.create({'name': name, 'phone': phone});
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
      title: widget.id != null ? 'ویرایش شخص' : 'افزودن شخص',
      children: [
        CustomLuxuryTextField(
          controller: _nameController,
          labelText: 'نام',
          hintText: 'نام شخص',
        ),
        const SizedBox(height: 16),
        CustomLuxuryTextField(
          controller: _phoneController,
          labelText: 'شماره تماس',
          hintText: 'شماره تماس',
          keyboardType: TextInputType.phone,
        ),
      ],
      onCancel: () => Navigator.of(context).pop(),
      onSubmit: _submit,
      submitLabel: widget.id != null ? 'به‌روزرسانی' : 'ذخیره',
    );
  }
}
