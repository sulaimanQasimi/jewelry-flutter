import 'package:flutter/material.dart';

/// Luxury jewelry design system colors
/// Premium palette: Deep Charcoal #1A1A1A, Champagne Gold #C5A059
class LuxuryColors {
  LuxuryColors._();

  // Primary palette (luxury jewelry brand)
  static const Color deepCharcoal = Color(0xFF1A1A1A);
  static const Color champagneGold = Color(0xFFC5A059);
  static const Color metallicGold = Color(0xFFD4AF37);
  static const Color deepBlack = Color(0xFF0F0F0F);
  static const Color softChampagne = Color(0xFFF5E6CC);

  // Gold variants
  static const Color goldLight = Color(0xFFE8C547);
  static const Color goldDark = Color(0xFFB8960C);
  static const Color goldMuted = Color(0xFFC9A227);

  // Text
  static const Color textOnDark = Color(0xFFFAFAFA);
  static const Color textOnGold = Color(0xFF0F0F0F);
  static const Color textSecondary = Color(0xFFB8A060);
  static const Color hintGold = Color(0xFFD4AF37);
  static const Color hintGoldMuted = Color(0xFFB8A060);

  // Gradients
  static const LinearGradient blackToGold = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [deepBlack, deepCharcoal, Color(0xFF2D2416), champagneGold],
    stops: [0.0, 0.4, 0.7, 1.0],
  );

  static const LinearGradient goldGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [goldLight, metallicGold, goldDark],
    stops: [0.0, 0.5, 1.0],
  );

  static const LinearGradient goldTextGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [goldLight, metallicGold],
  );

  // Champagne with opacity for inputs
  static Color champagneFill([double opacity = 0.08]) =>
      softChampagne.withOpacity(opacity);

  // Glow
  static Color goldGlow([double opacity = 0.4]) =>
      metallicGold.withOpacity(opacity);
}
