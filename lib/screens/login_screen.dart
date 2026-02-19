import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lottie/lottie.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';
import '../theme/luxury_colors.dart';
import '../widgets/luxury/custom_luxury_text_field.dart';
import '../widgets/luxury/gold_gradient_text.dart';
import '../widgets/luxury/gold_gradient.dart';
import '../widgets/luxury/luxury_button.dart';
import '../widgets/luxury/sparkle_overlay.dart';

/// Placeholder Lottie URL for diamond/jewelry; replace with your own asset if needed.
const String _kLottieDiamondUrl =
    'https://assets1.lottiefiles.com/packages/lf20_ydo1amjm.json';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final auth = context.read<AuthProvider>();
    final ok = await auth.login(
      _emailController.text.trim(),
      _passwordController.text,
    );
    if (ok && mounted) {
      Navigator.of(context).pushReplacementNamed('/dashboard');
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final isSmallPhone = size.width < 360 || size.height < 640;
    final isTablet = size.width >= 600;
    final cardPadding = isTablet ? 40.0 : (isSmallPhone ? 20.0 : 28.0);
    final horizontalPadding = isTablet ? 48.0 : (isSmallPhone ? 16.0 : 24.0);
    final maxCardWidth = isTablet ? 420.0 : double.infinity;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        body: SparkleOverlay(
          child: Container(
            width: double.infinity,
            height: double.infinity,
            decoration: const BoxDecoration(
              gradient: LuxuryColors.blackToGold,
            ),
            child: SafeArea(
              child: Center(
                child: SingleChildScrollView(
                  padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: maxCardWidth),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _buildLogoSection(isSmallPhone),
                        SizedBox(height: isTablet ? 40 : 28),
                        _buildLoginCard(
                          context,
                          cardPadding,
                          isSmallPhone,
                          isTablet,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLogoSection(bool isSmallPhone) {
    final playfair = GoogleFonts.playfairDisplay;
    return Column(
      children: [
        GoldGradientText(
          text: 'سیستم مدیریت زرگری',
          fontSize: isSmallPhone ? 22 : 26,
          fontWeight: FontWeight.bold,
          style: playfair(),
        ).animate().fadeIn(delay: 150.ms).slideY(begin: 0.2, end: 0, curve: Curves.easeOut),
        const SizedBox(height: 6),
        Text(
          'Timeless Elegance',
          style: playfair(
            fontSize: isSmallPhone ? 12 : 14,
            fontWeight: FontWeight.w500,
            color: LuxuryColors.softChampagne.withOpacity(0.9),
            letterSpacing: 3,
          ),
        ).animate().fadeIn(delay: 250.ms).slideY(begin: 0.2, end: 0, curve: Curves.easeOut),
      ],
    );
  }

  Widget _buildLoginCard(
    BuildContext context,
    double cardPadding,
    bool isSmallPhone,
    bool isTablet,
  ) {
    final playfair = GoogleFonts.playfairDisplay;

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: LuxuryColors.champagneGold, width: 1),
        boxShadow: [
          BoxShadow(
            color: LuxuryColors.champagneGold.withOpacity(0.12),
            blurRadius: 28,
            spreadRadius: 0,
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(27),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(27),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  LuxuryColors.softChampagne.withOpacity(0.08),
                  LuxuryColors.champagneGold.withOpacity(0.05),
                ],
              ),
            ),
            child: Padding(
              padding: EdgeInsets.all(cardPadding),
              child: Form(
                key: _formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Lottie at top of login card (diamond/jewelry placeholder)
                    SizedBox(
                      height: isSmallPhone ? 72 : 88,
                      child: Lottie.network(
                        _kLottieDiamondUrl,
                        fit: BoxFit.contain,
                        errorBuilder: (_, __, ___) => Icon(
                          Icons.diamond_outlined,
                          size: isSmallPhone ? 56 : 72,
                          color: LuxuryColors.champagneGold,
                        ),
                      ),
                    ).animate().fadeIn(delay: 280.ms).scale(begin: const Offset(0.9, 0.9), end: const Offset(1, 1), curve: Curves.easeOut),
                    SizedBox(height: isSmallPhone ? 12 : 16),
                    Text(
                      'ورود به پنل مدیریت',
                      style: playfair(
                        fontSize: isSmallPhone ? 18 : 20,
                        fontWeight: FontWeight.w600,
                        color: LuxuryColors.softChampagne.withOpacity(0.98),
                      ),
                    ).animate().fadeIn(delay: 300.ms).slideY(begin: 0.1, end: 0, curve: Curves.easeOut),
                    SizedBox(height: isSmallPhone ? 20 : 28),
                    CustomLuxuryTextField(
                      controller: _emailController,
                      labelText: 'ایمیل یا نام کاربری',
                      hintText: 'example@email.com',
                      prefixIcon: Icons.email_outlined,
                      underlineOnly: true,
                      validator: (v) => (v == null || v.trim().isEmpty) ? 'وارد کنید' : null,
                    ).animate().fadeIn(delay: 400.ms).slideY(begin: 0.12, end: 0, curve: Curves.easeOut),
                    const SizedBox(height: 20),
                    CustomLuxuryTextField(
                      controller: _passwordController,
                      labelText: 'رمز عبور',
                      hintText: '••••••••',
                      prefixIcon: Icons.lock_outline,
                      obscureText: _obscurePassword,
                      underlineOnly: true,
                      suffix: IconButton(
                        icon: Icon(
                          _obscurePassword ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                          color: LuxuryColors.hintGoldMuted.withOpacity(0.8),
                          size: 20,
                        ),
                        style: IconButton.styleFrom(
                          padding: const EdgeInsets.all(4),
                          minimumSize: const Size(40, 40),
                        ),
                        onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                      ),
                      validator: (v) => (v == null || v.isEmpty) ? 'وارد کنید' : null,
                    ).animate().fadeIn(delay: 450.ms).slideY(begin: 0.12, end: 0, curve: Curves.easeOut),
                    const SizedBox(height: 8),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: GestureDetector(
                        onTap: () {},
                        child: Text(
                          'رمز عبور را فراموش کرده‌اید؟',
                          style: playfair(
                            fontSize: 13,
                            color: LuxuryColors.champagneGold.withOpacity(0.9),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ).animate().fadeIn(delay: 500.ms),
                    const SizedBox(height: 24),
                    Consumer<AuthProvider>(
                      builder: (_, auth, __) {
                        if (auth.error != null) {
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 16),
                            child: Text(
                              auth.error!,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: Colors.redAccent.withOpacity(0.9),
                                fontSize: 14,
                              ),
                            ).animate().shake(hz: 4, duration: 400.ms, curve: Curves.easeInOut),
                          );
                        }
                        return const SizedBox.shrink();
                      },
                    ),
                    Consumer<AuthProvider>(
                      builder: (_, auth, __) => GoldShimmer(
                        borderRadius: BorderRadius.circular(25),
                        child: LuxuryButton(
                          label: 'ورود',
                          onPressed: _submit,
                          isLoading: auth.isLoading,
                        ),
                      ),
                    ).animate().fadeIn(delay: 550.ms).slideY(begin: 0.12, end: 0, curve: Curves.easeOut),
                    const SizedBox(height: 24),
                    Row(
                      children: [
                        Expanded(
                          child: Container(
                            height: 1,
                            color: LuxuryColors.champagneGold.withOpacity(0.35),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: Text(
                            'یا',
                            style: playfair(
                              color: LuxuryColors.softChampagne.withOpacity(0.7),
                              fontSize: 13,
                            ),
                          ),
                        ),
                        Expanded(
                          child: Container(
                            height: 1,
                            color: LuxuryColors.champagneGold.withOpacity(0.35),
                          ),
                        ),
                      ],
                    ).animate().fadeIn(delay: 600.ms),
                    const SizedBox(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        _SocialButton(icon: Icons.g_mobiledata_rounded, onTap: () {}),
                        const SizedBox(width: 16),
                        _SocialButton(icon: Icons.apple, onTap: () {}),
                      ],
                    ).animate().fadeIn(delay: 650.ms).slideY(begin: 0.08, end: 0, curve: Curves.easeOut),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    ).animate().fadeIn(delay: 280.ms).scale(begin: const Offset(0.95, 0.95), end: const Offset(1, 1), curve: Curves.easeOutCubic);
  }
}

class _SocialButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _SocialButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
          decoration: BoxDecoration(
            color: LuxuryColors.champagneFill(0.15),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: LuxuryColors.softChampagne.withOpacity(0.2),
            ),
          ),
          child: Icon(
            icon,
            size: 28,
            color: LuxuryColors.softChampagne.withOpacity(0.9),
          ),
        ),
      ),
    );
  }
}
