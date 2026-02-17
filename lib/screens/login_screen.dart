import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';
import '../theme/luxury_colors.dart';
import '../widgets/luxury/custom_luxury_text_field.dart';
import '../widgets/luxury/gold_gradient_text.dart';
import '../widgets/luxury/luxury_button.dart';
import '../widgets/luxury/sparkle_overlay.dart';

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
                        // Logo section
                        _buildLogoSection(isSmallPhone),
                        SizedBox(height: isTablet ? 40 : 28),
                        // Login card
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
    return Column(
      children: [
        Icon(
          Icons.diamond_outlined,
          size: isSmallPhone ? 64 : 80,
          color: LuxuryColors.metallicGold,
        )
            .animate()
            .fadeIn(duration: 600.ms)
            .scale(begin: const Offset(0.8, 0.8), end: const Offset(1, 1), curve: Curves.elasticOut),
        const SizedBox(height: 16),
        GoldGradientText(
          text: 'سیستم مدیریت زرگری',
          fontSize: isSmallPhone ? 22 : 26,
          fontWeight: FontWeight.bold,
        ).animate().fadeIn(delay: 150.ms).slideY(begin: 0.2, end: 0, curve: Curves.easeOut),
        const SizedBox(height: 6),
        Text(
          'Timeless Elegance',
          style: GoogleFonts.cinzel(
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
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(25),
        border: Border.all(
          color: LuxuryColors.metallicGold.withOpacity(0.35),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: LuxuryColors.metallicGold.withOpacity(0.15),
            blurRadius: 24,
            spreadRadius: 0,
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 6, sigmaY: 6),
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  LuxuryColors.softChampagne.withOpacity(0.12),
                  LuxuryColors.metallicGold.withOpacity(0.08),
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
              Text(
                'ورود به پنل مدیریت',
                style: TextStyle(
                  fontSize: isSmallPhone ? 15 : 17,
                  fontWeight: FontWeight.w600,
                  color: LuxuryColors.softChampagne.withOpacity(0.95),
                ),
              ).animate().fadeIn(delay: 300.ms).slideY(begin: 0.1, end: 0, curve: Curves.easeOut),
              SizedBox(height: isSmallPhone ? 20 : 28),
              CustomLuxuryTextField(
                controller: _emailController,
                labelText: 'ایمیل یا نام کاربری',
                hintText: 'example@email.com',
                prefixIcon: Icons.email_outlined,
                validator: (v) => (v == null || v.trim().isEmpty) ? 'وارد کنید' : null,
              ).animate().fadeIn(delay: 400.ms).slideY(begin: 0.12, end: 0, curve: Curves.easeOut),
              const SizedBox(height: 16),
              CustomLuxuryTextField(
                controller: _passwordController,
                labelText: 'رمز عبور',
                hintText: '••••••••',
                prefixIcon: Icons.lock_outline,
                obscureText: _obscurePassword,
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
                    style: TextStyle(
                      fontSize: 13,
                      color: LuxuryColors.metallicGold.withOpacity(0.85),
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
                builder: (_, auth, __) => LuxuryButton(
                  label: 'ورود',
                  onPressed: _submit,
                  isLoading: auth.isLoading,
                ),
              ).animate().fadeIn(delay: 550.ms).slideY(begin: 0.12, end: 0, curve: Curves.easeOut),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: Container(
                      height: 1,
                      color: LuxuryColors.metallicGold.withOpacity(0.3),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Text(
                      'یا',
                      style: TextStyle(
                        color: LuxuryColors.softChampagne.withOpacity(0.7),
                        fontSize: 13,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Container(
                      height: 1,
                      color: LuxuryColors.metallicGold.withOpacity(0.3),
                    ),
                  ),
                ],
              ).animate().fadeIn(delay: 600.ms),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _SocialButton(
                    icon: Icons.g_mobiledata_rounded,
                    onTap: () {},
                  ),
                  const SizedBox(width: 16),
                  _SocialButton(
                    icon: Icons.apple,
                    onTap: () {},
                  ),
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
