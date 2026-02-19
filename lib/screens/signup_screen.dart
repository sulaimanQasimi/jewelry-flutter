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
import '../widgets/luxury/sparkle_overlay';

const String _kLottieDiamondUrl =
    'https://assets1.lottiefiles.com/packages/lf20_ydo1amjm.json';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _usernameController = TextEditingController();
  final _nameController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;

  @override
  void dispose() {
    _emailController.dispose();
    _usernameController.dispose();
    _nameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final auth = context.read<AuthProvider>();
    final ok = await auth.signUp(
      email: _emailController.text.trim(),
      username: _usernameController.text.trim().isEmpty ? null : _usernameController.text.trim(),
      password: _passwordController.text,
      name: _nameController.text.trim().isEmpty ? null : _nameController.text.trim(),
    );
    if (ok && mounted) {
      Navigator.of(context).pushReplacementNamed('/login');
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
                        SizedBox(height: isTablet ? 32 : 20),
                        _buildSignupCard(
                          context,
                          cardPadding,
                          isSmallPhone,
                          isTablet,
                        ),
                        SizedBox(height: 20),
                        TextButton(
                          onPressed: () => Navigator.of(context).pushReplacementNamed('/login'),
                          child: Text(
                            'قبلاً حساب دارید؟ ورود',
                            style: GoogleFonts.playfairDisplay(
                              color: LuxuryColors.champagneGold.withOpacity(0.95),
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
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
          text: 'ثبت نام',
          fontSize: isSmallPhone ? 22 : 26,
          fontWeight: FontWeight.bold,
          style: playfair(),
        ),
        const SizedBox(height: 6),
        Text(
          'Create account',
          style: playfair(
            fontSize: isSmallPhone ? 12 : 14,
            fontWeight: FontWeight.w500,
            color: LuxuryColors.softChampagne.withOpacity(0.9),
            letterSpacing: 2,
          ),
        ),
      ],
    );
  }

  Widget _buildSignupCard(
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
                    SizedBox(
                      height: isSmallPhone ? 56 : 72,
                      child: Lottie.network(
                        _kLottieDiamondUrl,
                        fit: BoxFit.contain,
                        errorBuilder: (_, __, ___) => Icon(
                          Icons.diamond_outlined,
                          size: isSmallPhone ? 48 : 60,
                          color: LuxuryColors.champagneGold,
                        ),
                      ),
                    ),
                    SizedBox(height: isSmallPhone ? 12 : 16),
                    Text(
                      'حساب جدید',
                      style: playfair(
                        fontSize: isSmallPhone ? 18 : 20,
                        fontWeight: FontWeight.w600,
                        color: LuxuryColors.softChampagne.withOpacity(0.98),
                      ),
                    ),
                    SizedBox(height: isSmallPhone ? 16 : 24),
                    CustomLuxuryTextField(
                      controller: _emailController,
                      labelText: 'ایمیل',
                      hintText: 'example@email.com',
                      prefixIcon: Icons.email_outlined,
                      underlineOnly: true,
                      validator: (v) {
                        if (v == null || v.trim().isEmpty) return 'ایمیل را وارد کنید';
                        if (!v.contains('@') || !v.contains('.')) return 'ایمیل معتبر وارد کنید';
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    CustomLuxuryTextField(
                      controller: _usernameController,
                      labelText: 'نام کاربری (اختیاری)',
                      hintText: 'username',
                      prefixIcon: Icons.person_outline,
                      underlineOnly: true,
                    ),
                    const SizedBox(height: 16),
                    CustomLuxuryTextField(
                      controller: _nameController,
                      labelText: 'نام (اختیاری)',
                      hintText: 'نام و نام خانوادگی',
                      prefixIcon: Icons.badge_outlined,
                      underlineOnly: true,
                    ),
                    const SizedBox(height: 16),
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
                      validator: (v) {
                        if (v == null || v.isEmpty) return 'رمز عبور را وارد کنید';
                        if (v.length < 4) return 'حداقل ۴ کاراکتر';
                        return null;
                      },
                    ),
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
                            ),
                          );
                        }
                        return const SizedBox.shrink();
                      },
                    ),
                    Consumer<AuthProvider>(
                      builder: (_, auth, __) => GoldShimmer(
                        borderRadius: BorderRadius.circular(25),
                        child: LuxuryButton(
                          label: 'ثبت نام',
                          onPressed: _submit,
                          isLoading: auth.isLoading,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
