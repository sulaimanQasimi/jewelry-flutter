import 'package:flutter/material.dart';

import '../../theme/luxury_colors.dart';

/// Text with gold gradient fill
class GoldGradientText extends StatelessWidget {
  final String text;
  final double? fontSize;
  final FontWeight? fontWeight;
  final TextAlign? textAlign;
  /// Optional style; fontSize/fontWeight are merged with defaults.
  final TextStyle? style;

  const GoldGradientText({
    super.key,
    required this.text,
    this.fontSize,
    this.fontWeight,
    this.textAlign,
    this.style,
  });

  @override
  Widget build(BuildContext context) {
    return ShaderMask(
      blendMode: BlendMode.srcIn,
      shaderCallback: (bounds) => LuxuryColors.goldTextGradient.createShader(bounds),
      child: Text(
        text,
        textAlign: textAlign ?? TextAlign.center,
        style: (style ?? const TextStyle()).copyWith(
          fontSize: fontSize ?? style?.fontSize ?? 28,
          fontWeight: fontWeight ?? style?.fontWeight ?? FontWeight.bold,
          color: Colors.white,
        ),
      ),
    );
  }
}
