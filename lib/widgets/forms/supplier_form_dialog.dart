import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/auth_provider.dart';
import '../../providers/app_provider.dart';
import '../../theme/luxury_colors.dart';
import '../form_modal.dart';
import '../luxury/custom_luxury_text_field.dart';

class SupplierFormDialog extends StatefulWidget {
  final int? id;
  final String? initialName;
  final String? initialPhone;
  final String? initialAddress;
  final bool? initialIsActive;
  final VoidCallback onSuccess;

  const SupplierFormDialog({
    super.key,
    this.id,
    this.initialName,
    this.initialPhone,
    this.initialAddress,
    this.initialIsActive,
    required this.onSuccess,
  });

  static Future<void> showCreate(BuildContext context, VoidCallback onSuccess) {
    return showDialog(
      context: context,
      builder: (ctx) => SupplierFormDialog(onSuccess: onSuccess),
    );
  }

  static Future<void> showEdit(
    BuildContext context, {
    required int id,
    required String name,
    required String phone,
    String? address,
    bool isActive = true,
    required VoidCallback onSuccess,
  }) {
    return showDialog(
      context: context,
      builder: (ctx) => SupplierFormDialog(
        id: id,
        initialName: name,
        initialPhone: phone,
        initialAddress: address,
        initialIsActive: isActive,
        onSuccess: onSuccess,
      ),
    );
  }

  @override
  State<SupplierFormDialog> createState() => _SupplierFormDialogState();
}

class _SupplierFormDialogState extends State<SupplierFormDialog> {
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _addressController = TextEditingController();
  bool _isActive = true;

  @override
  void initState() {
    super.initState();
    _nameController.text = widget.initialName ?? '';
    _phoneController.text = widget.initialPhone ?? '';
    _addressController.text = widget.initialAddress ?? '';
    _isActive = widget.initialIsActive ?? true;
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
    final api = AppProvider.supplierApi(auth);
    try {
      if (widget.id != null) {
        final ok = await api.update(widget.id!, {
          'name': name,
          'phone': phone,
          'address': _addressController.text.trim().isEmpty ? null : _addressController.text.trim(),
          'isActive': _isActive,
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
      title: widget.id != null ? 'ویرایش تمویل‌کننده' : 'افزودن تمویل‌کننده',
      children: [
        CustomLuxuryTextField(
          controller: _nameController,
          labelText: 'نام',
          hintText: 'نام تمویل‌کننده',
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
        if (widget.id != null) ...[
          const SizedBox(height: 16),
          CheckboxListTile(
            title: Text('فعال', style: TextStyle(color: LuxuryColors.textOnDark)),
            value: _isActive,
            onChanged: (v) => setState(() => _isActive = v ?? true),
            activeColor: LuxuryColors.metallicGold,
          ),
        ],
      ],
      onCancel: () => Navigator.of(context).pop(),
      onSubmit: () async {
        final ok = await _submit();
        return ok;
      },
      submitLabel: widget.id != null ? 'به‌روزرسانی' : 'ذخیره',
    );
  }
}
