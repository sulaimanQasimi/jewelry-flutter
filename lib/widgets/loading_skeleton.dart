import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

/// Shimmer skeleton for loading states
class LoadingSkeleton extends StatelessWidget {
  final double width;
  final double height;
  final BorderRadius? borderRadius;

  const LoadingSkeleton({
    super.key,
    this.width = double.infinity,
    this.height = 16,
    this.borderRadius,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: Colors.grey.shade300,
        borderRadius: borderRadius ?? BorderRadius.circular(8),
      ),
    ).animate(onPlay: (c) => c.repeat(reverse: true)).fadeIn(duration: 600.ms, curve: Curves.easeInOut);
  }
}

/// Skeleton for a stat card
class StatCardSkeleton extends StatelessWidget {
  const StatCardSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const LoadingSkeleton(width: 44, height: 44, borderRadius: BorderRadius.all(Radius.circular(12))),
            const SizedBox(height: 12),
            const LoadingSkeleton(width: 80, height: 24),
            const SizedBox(height: 8),
            LoadingSkeleton(width: 100, height: 14),
          ],
        ),
      ),
    );
  }
}

/// Skeleton for a product list item
class ProductCardSkeleton extends StatelessWidget {
  const ProductCardSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            const LoadingSkeleton(width: 56, height: 56, borderRadius: BorderRadius.all(Radius.circular(12))),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const LoadingSkeleton(height: 18, width: 120),
                  const SizedBox(height: 8),
                  LoadingSkeleton(height: 14, width: 180),
                  const SizedBox(height: 8),
                  LoadingSkeleton(height: 24, width: 80, borderRadius: BorderRadius.all(Radius.circular(12))),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
