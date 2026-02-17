import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../theme/luxury_colors.dart';

/// Luxury bottom navigation bar with gold accents, dark background, and smooth animations
class LuxuryBottomNav extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;
  final List<LuxuryNavItem> items;
  final bool showCenterButton;

  const LuxuryBottomNav({
    super.key,
    required this.currentIndex,
    required this.onTap,
    required this.items,
    this.showCenterButton = true,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            blurRadius: 20,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: ClipRRect(
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  LuxuryColors.deepBlack,
                  LuxuryColors.deepBlack.withOpacity(0.98),
                ],
              ),
              border: Border(
                top: BorderSide(
                  color: LuxuryColors.metallicGold.withOpacity(0.5),
                  width: 1,
                ),
              ),
            ),
            child: SafeArea(
              top: false,
              child: SizedBox(
                height: 64,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    ...items.asMap().entries.map((e) {
                      final index = e.key;
                      final item = e.value;
                      final isCenter = showCenterButton && index == 2;
                      if (isCenter) {
                        return _buildCenterButton(context);
                      }
                      return _buildNavItem(context, index, item);
                    }),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(BuildContext context, int index, LuxuryNavItem item) {
    final isSelected = currentIndex == index;
    return Expanded(
      child: _LuxuryNavItemWidget(
        item: item,
        isSelected: isSelected,
        onTap: () => onTap(index),
      ),
    );
  }

  Widget _buildCenterButton(BuildContext context) {
    return Expanded(
      child: Center(
        child: _CenterShopButton(
          onTap: () => onTap(2),
          isSelected: currentIndex == 2,
        ),
      ),
    );
  }
}

class _LuxuryNavItemWidget extends StatefulWidget {
  final LuxuryNavItem item;
  final bool isSelected;
  final VoidCallback onTap;

  const _LuxuryNavItemWidget({
    required this.item,
    required this.isSelected,
    required this.onTap,
  });

  @override
  State<_LuxuryNavItemWidget> createState() => _LuxuryNavItemWidgetState();
}

class _LuxuryNavItemWidgetState extends State<_LuxuryNavItemWidget> {
  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: widget.onTap,
        splashColor: LuxuryColors.metallicGold.withOpacity(0.2),
        highlightColor: LuxuryColors.metallicGold.withOpacity(0.1),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeInOutCubic,
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              AnimatedScale(
                scale: widget.isSelected ? 1.1 : 1.0,
                duration: const Duration(milliseconds: 250),
                curve: Curves.easeOutBack,
                child: Icon(
                  widget.isSelected ? widget.item.activeIcon : widget.item.icon,
                  size: 26,
                  color: widget.isSelected
                      ? LuxuryColors.metallicGold
                      : LuxuryColors.softChampagne.withOpacity(0.5),
                ),
              ),
              if (widget.isSelected)
                Container(
                  margin: const EdgeInsets.only(top: 4),
                  height: 2,
                  width: 20,
                  decoration: BoxDecoration(
                    gradient: LuxuryColors.goldGradient,
                    borderRadius: BorderRadius.circular(1),
                    boxShadow: [
                      BoxShadow(
                        color: LuxuryColors.goldGlow(0.5),
                        blurRadius: 4,
                      ),
                    ],
                  ),
                ).animate().fadeIn(duration: 200.ms).scale(begin: const Offset(0.5, 1)),
              const SizedBox(height: 2),
              AnimatedDefaultTextStyle(
                duration: const Duration(milliseconds: 250),
                style: TextStyle(
                  color: widget.isSelected
                      ? LuxuryColors.metallicGold
                      : LuxuryColors.softChampagne.withOpacity(0.5),
                  fontSize: 11,
                  fontWeight: widget.isSelected ? FontWeight.w600 : FontWeight.w500,
                ),
                child: Text(widget.item.label),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CenterShopButton extends StatefulWidget {
  final VoidCallback onTap;
  final bool isSelected;

  const _CenterShopButton({
    required this.onTap,
    required this.isSelected,
  });

  @override
  State<_CenterShopButton> createState() => _CenterShopButtonState();
}

class _CenterShopButtonState extends State<_CenterShopButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _bounceController;
  late Animation<double> _bounceAnimation;

  @override
  void initState() {
    super.initState();
    _bounceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _bounceAnimation = Tween<double>(begin: 1, end: 1.15).animate(
      CurvedAnimation(parent: _bounceController, curve: Curves.easeOutBack),
    );
  }

  @override
  void dispose() {
    _bounceController.dispose();
    super.dispose();
  }

  void _onTap() {
    _bounceController.forward(from: 0);
    _bounceController.reverse();
    widget.onTap();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _onTap,
      child: AnimatedBuilder(
        animation: _bounceAnimation,
        builder: (context, child) {
          return Transform.scale(
            scale: _bounceAnimation.value,
            child: child,
          );
        },
        child: Container(
          width: 56,
          height: 56,
          decoration: BoxDecoration(
            gradient: LuxuryColors.goldGradient,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: LuxuryColors.goldGlow(0.5),
                blurRadius: 16,
                spreadRadius: 0,
              ),
              BoxShadow(
                color: Colors.black.withOpacity(0.3),
                blurRadius: 8,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Icon(
            Icons.diamond,
            color: LuxuryColors.textOnGold,
            size: 28,
          ),
        ),
      ),
    );
  }
}

class LuxuryNavItem {
  final String label;
  final IconData icon;
  final IconData activeIcon;

  const LuxuryNavItem({
    required this.label,
    required this.icon,
    required this.activeIcon,
  });
}
