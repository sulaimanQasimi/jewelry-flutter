import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

/// Reusable animation durations and helpers
class AppAnimations {
  AppAnimations._();

  static const Duration fast = Duration(milliseconds: 200);
  static const Duration normal = Duration(milliseconds: 400);
  static const Duration slow = Duration(milliseconds: 600);

  /// Delay for staggered list items
  static Duration listItemDelay(int index) => Duration(milliseconds: 50 * index);

  /// Delay for stat cards
  static Duration statCardDelay(int index) => Duration(milliseconds: 80 * index);

  /// Delay for form fields
  static Duration formFieldDelay(int index) => Duration(milliseconds: 100 * index);
}

/// Extension to simplify common animations
extension AnimateExtension on Widget {
  Widget fadeSlideIn({Duration? delay, int index = 0}) => animate(delay: delay ?? AppAnimations.listItemDelay(index))
      .fadeIn(duration: AppAnimations.normal, curve: Curves.easeOut)
      .slideY(begin: 0.1, end: 0, duration: AppAnimations.normal, curve: Curves.easeOut);

  Widget fadeScaleIn({Duration? delay, int index = 0}) => animate(delay: delay ?? AppAnimations.statCardDelay(index))
      .fadeIn(duration: AppAnimations.normal, curve: Curves.easeOut)
      .scale(begin: const Offset(0.9, 0.9), end: const Offset(1, 1), duration: AppAnimations.normal, curve: Curves.easeOut);
}
