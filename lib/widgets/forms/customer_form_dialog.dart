import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/auth_provider.dart';
import '../../providers/app_provider.dart';
import '../form_modal.dart';
import '../luxury/custom_luxury_text_field.dart';

class CustomerFormDialog extends StatefulWidget {
  final int? id;
  final String? initialName;
  final String? initialPhone;
  final String? initialEmail;
  final String? initialAddress;
  final String? initialSecondaryPhone;
  final String? initialCompanyName;
  final String? initialNotes;
  final VoidCallback onSuccess;

  const CustomerFormDialog({
    super.key,
    this.id,
    this.initialName,
    this.initialPhone,
    this.initialEmail,
    this.initialAddress,
    this.initialSecondaryPhone,
    this.initialCompanyName,
    this.initialNotes,
    required this.onSuccess,
  });

  static Future<void> showCreate(BuildContext context, VoidCallback onSuccess) {
    return showDialog(
      context: context,
      builder: (ctx) => CustomerFormDialog(onSuccess: onSuccess),
    );
  }

  static Future<void> showEdit(
    BuildContext context, {
    required int id,
    required String customerName,
    required String phone,
    String? email,
    String? address,
    String? secondaryPhone,
    String? companyName,
    String? notes,
    required VoidCallback onSuccess,
  }) {
    return showDialog(
      context: context,
      builder: (ctx) => CustomerFormDialog(
        id: id,
        initialName: customerName,
        initialPhone: phone,
        initialEmail: email,
        initialAddress: address,
        initialSecondaryPhone: secondaryPhone,
        initialCompanyName: companyName,
        initialNotes: notes,
        onSuccess: onSuccess,
      ),
    );
  }

  @override
  State<CustomerFormDialog> createState() => _CustomerFormDialogState();
}

class _CustomerFormDialogState extends State<CustomerFormDialog> {
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _addressController = TextEditingController();
  final _secondaryPhoneController = TextEditingController();
  final _companyNameController = TextEditingController();
  final _notesController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _nameController.text = widget.initialName ?? '';
    _phoneController.text = widget.initialPhone ?? '';
    _emailController.text = widget.initialEmail ?? '';
    _addressController.text = widget.initialAddress ?? '';
    _secondaryPhoneController.text = widget.initialSecondaryPhone ?? '';
    _companyNameController.text = widget.initialCompanyName ?? '';
    _notesController.text = widget.initialNotes ?? '';
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _addressController.dispose();
    _secondaryPhoneController.dispose();
    _companyNameController.dispose();
    _notesController.dispose();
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
    final api = AppProvider.customerApi(auth);
    try {
      final payload = {
        'customerName': name,
        'phone': phone,
        'email': _emailController.text.trim().isEmpty ? null : _emailController.text.trim(),
        'address': _addressController.text.trim().isEmpty ? null : _addressController.text.trim(),
        'secondaryPhone': _secondaryPhoneController.text.trim().isEmpty ? null : _secondaryPhoneController.text.trim(),
        'companyName': _companyNameController.text.trim().isEmpty ? null : _companyNameController.text.trim(),
        'notes': _notesController.text.trim().isEmpty ? null : _notesController.text.trim(),
      };
      if (widget.id != null) {
        final ok = await api.update(widget.id!, payload);
        if (ok) {
          widget.onSuccess();
          if (mounted) Navigator.of(context).pop();
          return true;
        }
      } else {
        payload['date'] = DateTime.now().toIso8601String();
        final res = await api.create(payload);
        if (res.success) {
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
      title: widget.id != null ? 'ویرایش مشتری' : 'افزودن مشتری',
      children: [
        CustomLuxuryTextField(
          controller: _nameController,
          labelText: 'نام مشتری',
          hintText: 'نام مشتری',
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
          controller: _emailController,
          labelText: 'ایمیل',
          hintText: 'ایمیل',
          keyboardType: TextInputType.emailAddress,
        ),
        const SizedBox(height: 16),
        CustomLuxuryTextField(
          controller: _secondaryPhoneController,
          labelText: 'شماره ثانوی',
          hintText: 'شماره ثانوی',
          keyboardType: TextInputType.phone,
        ),
        const SizedBox(height: 16),
        CustomLuxuryTextField(
          controller: _addressController,
          labelText: 'آدرس',
          hintText: 'آدرس',
        ),
        const SizedBox(height: 16),
        CustomLuxuryTextField(
          controller: _companyNameController,
          labelText: 'نام شرکت',
          hintText: 'نام شرکت',
        ),
        const SizedBox(height: 16),
        CustomLuxuryTextField(
          controller: _notesController,
          labelText: 'یادداشت',
          hintText: 'یادداشت',
        ),
      ],
      onCancel: () => Navigator.of(context).pop(),
      onSubmit: _submit,
      submitLabel: widget.id != null ? 'به‌روزرسانی' : 'ذخیره',
    );
  }
}
