import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/glass_container.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailCtrl = TextEditingController();
  bool _isLoading = false;
  bool _sent = false;

  @override
  void dispose() {
    _emailCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);
    // Simulate local reset flow
    await Future.delayed(const Duration(seconds: 1));
    if (mounted) setState(() { _isLoading = false; _sent = true; });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppColors.navyGradient),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 16),
                IconButton(
                  icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white),
                  onPressed: () => context.pop(),
                ),
                const SizedBox(height: 16),
                const Text('Reset Password',
                    style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800, color: Colors.white))
                    .animate().fadeIn().slideX(begin: -0.2, end: 0),
                const SizedBox(height: 8),
                const Text('Enter your email to receive reset instructions',
                    style: TextStyle(color: AppColors.textSecondaryDark, fontSize: 14))
                    .animate(delay: 100.ms).fadeIn(),
                const SizedBox(height: 32),
                if (!_sent)
                  GlassContainer(
                    borderRadius: 24,
                    padding: const EdgeInsets.all(24),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        children: [
                          TextFormField(
                            controller: _emailCtrl,
                            keyboardType: TextInputType.emailAddress,
                            style: const TextStyle(color: Colors.white),
                            decoration: InputDecoration(
                              hintText: 'you@company.com',
                              hintStyle: const TextStyle(color: AppColors.textTertiaryDark),
                              filled: true,
                              fillColor: Colors.white.withOpacity(0.05),
                              prefixIcon: const Icon(Icons.email_outlined, color: AppColors.textTertiaryDark, size: 18),
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12),
                                  borderSide: BorderSide(color: Colors.white.withOpacity(0.12))),
                              enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12),
                                  borderSide: BorderSide(color: Colors.white.withOpacity(0.12))),
                              focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12),
                                  borderSide: const BorderSide(color: AppColors.accentBlue, width: 1.5)),
                              errorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12),
                                  borderSide: const BorderSide(color: AppColors.coral)),
                              errorStyle: const TextStyle(color: AppColors.coral, fontSize: 12),
                              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                            ),
                            validator: Validators.email,
                          ),
                          const SizedBox(height: 20),
                          SizedBox(
                            width: double.infinity,
                            height: 52,
                            child: ElevatedButton(
                              onPressed: _isLoading ? null : _submit,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.accentBlue,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                              ),
                              child: _isLoading
                                  ? const SizedBox(width: 20, height: 20,
                                      child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                                  : const Text('Send Reset Link',
                                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.white)),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ).animate(delay: 200.ms).fadeIn().slideY(begin: 0.2, end: 0)
                else
                  GlassContainer(
                    borderRadius: 24,
                    padding: const EdgeInsets.all(32),
                    child: Column(
                      children: [
                        Container(
                          width: 64, height: 64,
                          decoration: BoxDecoration(
                            color: AppColors.mintGreen.withOpacity(0.2),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.check_circle_rounded, color: AppColors.mintGreen, size: 36),
                        ).animate().scale(curve: Curves.elasticOut, duration: 600.ms),
                        const SizedBox(height: 16),
                        const Text('Check your email!',
                            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: Colors.white)),
                        const SizedBox(height: 8),
                        const Text('We\'ve sent password reset instructions to your email.',
                            style: TextStyle(color: AppColors.textSecondaryDark), textAlign: TextAlign.center),
                        const SizedBox(height: 24),
                        TextButton(
                          onPressed: () => context.go('/login'),
                          child: const Text('Back to Sign In',
                              style: TextStyle(color: AppColors.accentBlue, fontWeight: FontWeight.w600)),
                        ),
                      ],
                    ),
                  ).animate(delay: 100.ms).fadeIn().scale(begin: const Offset(0.9, 0.9), end: const Offset(1, 1)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
