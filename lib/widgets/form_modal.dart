import 'package:flutter/material.dart';

import '../theme/luxury_colors.dart';
import 'luxury/luxury_button.dart';

/// Reusable form modal dialog with luxury styling
class FormModal extends StatelessWidget {
  final String title;
  final List<Widget> children;
  final VoidCallback? onCancel;
  final Future<bool> Function()? onSubmit;
  final String submitLabel;
  final bool submitting;

  const FormModal({
    super.key,
    required this.title,
    required this.children,
    this.onCancel,
    this.onSubmit,
    this.submitLabel = 'ذخیره',
    this.submitting = false,
  });

  static Future<T?> show<T>({
    required BuildContext context,
    required String title,
    required List<Widget> children,
    String submitLabel = 'ذخیره',
    Future<bool> Function()? onSubmit,
  }) async {
    return showDialog<T>(
      context: context,
      builder: (ctx) => _FormModalDialog(
        title: title,
        children: children,
        submitLabel: submitLabel,
        onSubmit: onSubmit,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Dialog(
        backgroundColor: LuxuryColors.deepBlack,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 500, maxHeight: 600),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  title,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: LuxuryColors.textOnDark,
                      ),
                ),
                const SizedBox(height: 20),
                Flexible(
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: children,
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                const Divider(color: LuxuryColors.softChampagne, height: 1),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    if (onCancel != null)
                      TextButton(
                        onPressed: submitting ? null : onCancel,
                        child: const Text('لغو'),
                      ),
                    const SizedBox(width: 12),
                    if (onSubmit != null)
                      _SubmitButton(
                        onSubmit: onSubmit!,
                        submitLabel: submitLabel,
                        submitting: submitting,
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _FormModalDialog extends StatefulWidget {
  final String title;
  final List<Widget> children;
  final String submitLabel;
  final Future<bool> Function()? onSubmit;

  const _FormModalDialog({
    required this.title,
    required this.children,
    this.submitLabel = 'ذخیره',
    this.onSubmit,
  });

  @override
  State<_FormModalDialog> createState() => _FormModalDialogState();
}

class _FormModalDialogState extends State<_FormModalDialog> {
  bool _submitting = false;

  Future<bool> _handleSubmit() async {
    if (widget.onSubmit == null) return false;
    setState(() => _submitting = true);
    try {
      final ok = await widget.onSubmit!();
      if (ok && mounted) Navigator.of(context).pop(true);
      return ok;
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return FormModal(
      title: widget.title,
      children: widget.children,
      submitLabel: widget.submitLabel,
      submitting: _submitting,
      onCancel: () => Navigator.of(context).pop(false),
      onSubmit: widget.onSubmit != null ? _handleSubmit : null,
    );
  }
}

class _SubmitButton extends StatefulWidget {
  final Future<bool> Function() onSubmit;
  final String submitLabel;
  final bool submitting;

  const _SubmitButton({
    required this.onSubmit,
    required this.submitLabel,
    this.submitting = false,
  });

  @override
  State<_SubmitButton> createState() => _SubmitButtonState();
}

class _SubmitButtonState extends State<_SubmitButton> {
  bool _loading = false;

  Future<void> _handlePress() async {
    if (_loading || widget.submitting) return;
    setState(() => _loading = true);
    try {
      await widget.onSubmit();
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final loading = _loading || widget.submitting;
    return LuxuryButton(
      onPressed: loading ? null : _handlePress,
      label: loading ? 'در حال ذخیره...' : widget.submitLabel,
    );
  }
}
