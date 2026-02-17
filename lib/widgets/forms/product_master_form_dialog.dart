import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/auth_provider.dart';
import '../../providers/app_provider.dart';
import '../../theme/luxury_colors.dart';
import '../form_modal.dart';
import '../luxury/custom_luxury_text_field.dart';

class ProductMasterFormDialog extends StatefulWidget {
  final int? id;
  final String? initialName;
  final String? initialType;
  final double? initialGram;
  final double? initialKarat;
  final bool? initialIsActive;
  final VoidCallback onSuccess;

  const ProductMasterFormDialog({
    super.key,
    this.id,
    this.initialName,
    this.initialType,
    this.initialGram,
    this.initialKarat,
    this.initialIsActive,
    required this.onSuccess,
  });

  static Future<void> showCreate(BuildContext context, VoidCallback onSuccess) {
    return showDialog(
      context: context,
      builder: (ctx) => ProductMasterFormDialog(onSuccess: onSuccess),
    );
  }

  static Future<void> showEdit(
    BuildContext context, {
    required int id,
    required String name,
    required String type,
    required double gram,
    required double karat,
    bool isActive = true,
    required VoidCallback onSuccess,
  }) {
    return showDialog(
      context: context,
      builder: (ctx) => ProductMasterFormDialog(
        id: id,
        initialName: name,
        initialType: type,
        initialGram: gram,
        initialKarat: karat,
        initialIsActive: isActive,
        onSuccess: onSuccess,
      ),
    );
  }

  @override
  State<ProductMasterFormDialog> createState() => _ProductMasterFormDialogState();
}

class _ProductMasterFormDialogState extends State<ProductMasterFormDialog> {
  final _nameController = TextEditingController();
  final _typeController = TextEditingController();
  final _gramController = TextEditingController();
  final _karatController = TextEditingController();
  bool _isActive = true;

  @override
  void initState() {
    super.initState();
    _nameController.text = widget.initialName ?? '';
    _typeController.text = widget.initialType ?? '';
    _gramController.text = widget.initialGram?.toString() ?? '';
    _karatController.text = widget.initialKarat?.toString() ?? '';
    _isActive = widget.initialIsActive ?? true;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _typeController.dispose();
    _gramController.dispose();
    _karatController.dispose();
    super.dispose();
  }

  Future<bool> _submit() async {
    final name = _nameController.text.trim();
    final type = _typeController.text.trim();
    if (name.isEmpty || type.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('نام و نوع الزامی است')),
      );
      return false;
    }
    final gram = double.tryParse(_gramController.text.trim());
    final karat = double.tryParse(_karatController.text.trim());
    if (gram == null || karat == null || gram <= 0 || karat <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('وزن و عیار باید عدد مثبت باشد')),
      );
      return false;
    }
    final auth = context.read<AuthProvider>();
    final api = AppProvider.productMasterApi(auth);
    try {
      if (widget.id != null) {
        final ok = await api.update(widget.id!, {
          'name': name,
          'type': type,
          'gram': gram,
          'karat': karat,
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
          'type': type,
          'gram': gram,
          'karat': karat,
          'isActive': _isActive,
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
      title: widget.id != null ? 'ویرایش محصول اصلی' : 'افزودن محصول اصلی',
      children: [
        CustomLuxuryTextField(
          controller: _nameController,
          labelText: 'نام',
          hintText: 'نام محصول',
        ),
        const SizedBox(height: 16),
        CustomLuxuryTextField(
          controller: _typeController,
          labelText: 'نوع',
          hintText: 'نوع محصول',
        ),
        const SizedBox(height: 16),
        CustomLuxuryTextField(
          controller: _gramController,
          labelText: 'وزن (گرام)',
          hintText: 'وزن به گرم',
          keyboardType: TextInputType.number,
        ),
        const SizedBox(height: 16),
        CustomLuxuryTextField(
          controller: _karatController,
          labelText: 'عیار',
          hintText: 'عیار',
          keyboardType: TextInputType.number,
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
      onSubmit: _submit,
      submitLabel: widget.id != null ? 'به‌روزرسانی' : 'ذخیره',
    );
  }
}
