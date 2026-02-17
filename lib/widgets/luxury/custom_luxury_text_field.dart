import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../theme/luxury_colors.dart';

/// Luxury-styled text field with gold focus, champagne fill, and smooth animations
class CustomLuxuryTextField extends StatefulWidget {
  final TextEditingController? controller;
  final String? labelText;
  final String? hintText;
  final IconData? prefixIcon;
  final bool obscureText;
  final Widget? suffix;
  final String? Function(String?)? validator;
  final void Function(String)? onChanged;
  final TextInputType? keyboardType;
  final List<TextInputFormatter>? inputFormatters;
  final bool enabled;

  const CustomLuxuryTextField({
    super.key,
    this.controller,
    this.labelText,
    this.hintText,
    this.prefixIcon,
    this.obscureText = false,
    this.suffix,
    this.validator,
    this.onChanged,
    this.keyboardType,
    this.inputFormatters,
    this.enabled = true,
  });

  @override
  State<CustomLuxuryTextField> createState() => _CustomLuxuryTextFieldState();
}

class _CustomLuxuryTextFieldState extends State<CustomLuxuryTextField>
    with SingleTickerProviderStateMixin {
  late FocusNode _focusNode;
  late AnimationController _glowController;
  late Animation<double> _glowAnimation;

  @override
  void initState() {
    super.initState();
    _focusNode = FocusNode();
    _glowController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _glowAnimation = CurvedAnimation(
      parent: _glowController,
      curve: Curves.easeOut,
    );
    _focusNode.addListener(_onFocusChange);
  }

  void _onFocusChange() {
    if (_focusNode.hasFocus) {
      _glowController.forward();
    } else {
      _glowController.reverse();
    }
  }

  @override
  void dispose() {
    _focusNode.removeListener(_onFocusChange);
    _focusNode.dispose();
    _glowController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _glowAnimation,
      builder: (context, child) {
        return Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              if (_glowAnimation.value > 0)
                BoxShadow(
                  color: LuxuryColors.metallicGold.withOpacity(0.2 * _glowAnimation.value),
                  blurRadius: 12 * _glowAnimation.value,
                  spreadRadius: 0,
                ),
            ],
          ),
          child: TextFormField(
            controller: widget.controller,
            focusNode: _focusNode,
            obscureText: widget.obscureText,
            validator: widget.validator,
            onChanged: widget.onChanged,
            keyboardType: widget.keyboardType,
            inputFormatters: widget.inputFormatters,
            enabled: widget.enabled,
            style: const TextStyle(
              color: LuxuryColors.textOnDark,
              fontSize: 16,
              fontWeight: FontWeight.w500,
            ),
            decoration: InputDecoration(
              labelText: widget.labelText,
              hintText: widget.hintText,
              hintStyle: TextStyle(
                color: LuxuryColors.hintGoldMuted.withOpacity(0.7),
                fontWeight: FontWeight.w400,
              ),
              labelStyle: TextStyle(
                color: LuxuryColors.hintGoldMuted.withOpacity(0.9),
                fontWeight: FontWeight.w500,
              ),
              floatingLabelStyle: const TextStyle(
                color: LuxuryColors.metallicGold,
                fontWeight: FontWeight.w600,
              ),
              prefixIcon: widget.prefixIcon != null
                  ? Icon(
                      widget.prefixIcon,
                      color: _focusNode.hasFocus
                          ? LuxuryColors.metallicGold
                          : LuxuryColors.hintGoldMuted.withOpacity(0.8),
                      size: 22,
                    )
                  : null,
              suffixIcon: widget.suffix,
              filled: true,
              fillColor: LuxuryColors.champagneFill(0.12),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 20,
                vertical: 18,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(20),
                borderSide: BorderSide(
                  color: LuxuryColors.softChampagne.withOpacity(0.2),
                ),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(20),
                borderSide: BorderSide(
                  color: LuxuryColors.softChampagne.withOpacity(0.25),
                  width: 1,
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(20),
                borderSide: const BorderSide(
                  color: LuxuryColors.metallicGold,
                  width: 2,
                ),
              ),
              errorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(20),
                borderSide: BorderSide(
                  color: Colors.redAccent.withOpacity(0.8),
                  width: 1,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
