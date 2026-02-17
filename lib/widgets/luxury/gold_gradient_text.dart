import 'package:flutter/material.dart';

import '../../theme/luxury_colors.dart';

/// Text with gold gradient fill
class GoldGradientText extends StatelessWidget {
  final String text;
  final double? fontSize;
  final FontWeight? fontWeight;
  final TextAlign? textAlign;

  const GoldGradientText({
    super.key,
    required this.text,
    this.fontSize,
    this.fontWeight,
    this.textAlign,
  });

  @override
  Widget build(BuildContext context) {
    return ShaderMask(
      blendMode: BlendMode.srcIn,
      shaderCallback: (bounds) => LuxuryColors.goldTextGradient.createShader(bounds),
      child: Text(
        text,
        textAlign: textAlign ?? TextAlign.center,
        style: TextStyle(
          fontSize: fontSize ?? 28,
          fontWeight: fontWeight ?? FontWeight.bold,
          color: Colors.white,
        ),
      ),
    );
  }
}
