import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../providers/auth_provider.dart';
import '../services/dio_client.dart';
import '../widgets/loading_overlay.dart';
import '../widgets/animations.dart';
import '../app_theme.dart';

class SignupScreen extends ConsumerStatefulWidget {
  const SignupScreen({super.key});
  @override
  ConsumerState<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends ConsumerState<SignupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  bool _obscure = true;
  bool _wakingServer = false;
  Timer? _waitTimer;

  @override
  void initState() {
    super.initState();
    DioClient.warmUpServer();
  }

  @override
  void dispose() {
    _waitTimer?.cancel();
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  Future<void> _signup() async {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    _waitTimer?.cancel();
    setState(() => _wakingServer = false);
    _waitTimer = Timer(const Duration(seconds: 4), () {
      if (mounted && ref.read(authStateProvider).isLoading) {
        setState(() => _wakingServer = true);
      }
    });

    await ref.read(authStateProvider.notifier).register(
          name: _nameCtrl.text.trim(),
          email: _emailCtrl.text.trim(),
          password: _passCtrl.text,
        );
    _waitTimer?.cancel();
    if (!mounted) return;
    if (_wakingServer) setState(() => _wakingServer = false);
    final s = ref.read(authStateProvider);
    if (s.isAuthenticated) context.go('/home');
    if (s.error != null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(s.error!),
        backgroundColor: const Color(0xFFEF4444),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        margin: const EdgeInsets.all(16),
      ));
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(authStateProvider);
    final isDark = context.isDark;

    return LoadingOverlay(
      isLoading: state.isLoading,
      child: Scaffold(
        backgroundColor: context.bg,
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: FadeSlideIn(
              duration: const Duration(milliseconds: 260),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 16),
                    GestureDetector(
                      onTap: () => context.pop(),
                      child: Container(
                        width: 40, height: 40,
                        decoration: BoxDecoration(
                            color: context.cardBg,
                            borderRadius: BorderRadius.circular(10),
                            border: isDark ? Border.all(color: context.borderCol) : null),
                        child: Icon(Icons.arrow_back_rounded,
                            size: 20, color: context.textPri),
                      ),
                    ),
                    const SizedBox(height: 36),

                    Container(
                      width: 52, height: 52,
                      decoration: BoxDecoration(
                          color: AppColors.primary,
                          borderRadius: BorderRadius.circular(14)),
                      child: const Icon(Icons.school_rounded,
                          color: Colors.white, size: 26),
                    ),
                    const SizedBox(height: 20),
                    Text('Create account',
                        style: GoogleFonts.outfit(
                            fontSize: 28,
                            fontWeight: FontWeight.w800,
                            color: context.textPri,
                            letterSpacing: -0.5)),
                    const SizedBox(height: 6),
                    Text('Start your AI-powered study journey',
                        style: GoogleFonts.outfit(
                            fontSize: 14,
                            color: context.textSec,
                            height: 1.4)),
                    const SizedBox(height: 36),

                    _Label('Full name', color: context.textPri),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: _nameCtrl,
                      textCapitalization: TextCapitalization.words,
                      textInputAction: TextInputAction.next,
                      style: GoogleFonts.outfit(fontSize: 14, color: context.textPri),
                      decoration: _inputDeco(context, 'Your full name', Icons.person_outline_rounded),
                      validator: (v) => v == null || v.trim().length < 2
                          ? 'Enter your name'
                          : null,
                    ),
                    const SizedBox(height: 20),

                    _Label('Email address', color: context.textPri),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: _emailCtrl,
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.next,
                      style: GoogleFonts.outfit(fontSize: 14, color: context.textPri),
                      decoration: _inputDeco(context, 'you@example.com', Icons.email_outlined),
                      validator: (v) => v == null || !v.contains('@')
                          ? 'Enter a valid email'
                          : null,
                    ),
                    const SizedBox(height: 20),

                    _Label('Password', color: context.textPri),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: _passCtrl,
                      obscureText: _obscure,
                      textInputAction: TextInputAction.done,
                      onFieldSubmitted: (_) => _signup(),
                      style: GoogleFonts.outfit(fontSize: 14, color: context.textPri),
                      decoration: _inputDeco(context, 'Min 8 characters', Icons.lock_outlined,
                          suffix: IconButton(
                            icon: Icon(
                              _obscure
                                  ? Icons.visibility_off_outlined
                                  : Icons.visibility_outlined,
                              size: 20,
                              color: context.textSec,
                            ),
                            onPressed: () =>
                                setState(() => _obscure = !_obscure),
                          )),
                      validator: (v) => v == null || v.length < 8
                          ? 'At least 8 characters'
                          : null,
                    ),
                    const SizedBox(height: 6),
                    Text(
                        'By signing up, you agree to our Terms & Privacy Policy.',
                        style: GoogleFonts.outfit(
                            fontSize: 11,
                            color: context.textLt)),
                    const SizedBox(height: 28),

                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: PressButton(
                        scaleDown: 0.98,
                        onTap: state.isLoading ? null : _signup,
                        child: Container(
                          decoration: BoxDecoration(
                            color: AppColors.primary,
                            borderRadius: BorderRadius.circular(14),
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.primary.withValues(alpha: isDark ? 0.4 : 0.28),
                                blurRadius: 12,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          alignment: Alignment.center,
                          child: state.isLoading
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                      strokeWidth: 2, color: Colors.white))
                              : Text('Create Account',
                                  style: GoogleFonts.outfit(
                                      fontSize: 16,
                                      color: Colors.white,
                                      fontWeight: FontWeight.w700)),
                        ),
                      ),
                    ),
                    if (_wakingServer && state.isLoading) ...[
                      const SizedBox(height: 10),
                      Center(
                        child: Text(
                          'Waking up server, almost ready...',
                          style: GoogleFonts.outfit(
                            fontSize: 12,
                            color: context.textSec,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                    const SizedBox(height: 32),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text('Already have an account?',
                            style: GoogleFonts.outfit(
                                fontSize: 14,
                                color: context.textSec)),
                        const SizedBox(width: 4),
                        GestureDetector(
                          onTap: () => context.pushReplacement('/login'),
                          child: Text('Log in',
                              style: GoogleFonts.outfit(
                                  fontSize: 14,
                                  color: isDark ? const Color(0xFF9B8DF7) : AppColors.primary,
                                  fontWeight: FontWeight.w700)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  InputDecoration _inputDeco(BuildContext context, String hint, IconData icon, {Widget? suffix}) =>
      InputDecoration(
        hintText: hint,
        hintStyle:
            GoogleFonts.outfit(color: context.textLt, fontSize: 14),
        prefixIcon: Icon(icon, size: 20, color: context.textSec),
        suffixIcon: suffix,
        filled: true,
        fillColor: context.cardBg,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: context.borderCol),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: context.borderCol),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide:
              const BorderSide(color: AppColors.primary, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFEF4444)),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide:
              const BorderSide(color: Color(0xFFEF4444), width: 1.5),
        ),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      );
}

class _Label extends StatelessWidget {
  final String text;
  final Color color;
  const _Label(this.text, {required this.color});
  @override
  Widget build(BuildContext context) => Text(text,
      style: GoogleFonts.outfit(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: color));
}
