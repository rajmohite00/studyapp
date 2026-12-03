import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../providers/auth_provider.dart';
import '../services/auth_service.dart';
import '../services/dio_client.dart';
import '../services/storage_service.dart';
import '../widgets/loading_overlay.dart';
import '../widgets/animations.dart';
import '../app_theme.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});
  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  bool _obscure = true;
  bool _wakingServer = false;
  Timer? _waitTimer;

  @override
  void initState() {
    super.initState();
    DioClient.warmUpServer();
    final savedEmail = StorageService.getLastEmail();
    if (savedEmail != null && savedEmail.isNotEmpty) {
      _emailCtrl.text = savedEmail;
    }
  }

  @override
  void dispose() {
    _waitTimer?.cancel();
    _emailCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    _waitTimer?.cancel();
    setState(() => _wakingServer = false);
    _waitTimer = Timer(const Duration(seconds: 4), () {
      if (mounted && ref.read(authStateProvider).isLoading) {
        setState(() => _wakingServer = true);
      }
    });

    await ref.read(authStateProvider.notifier).login(
          email: _emailCtrl.text.trim(),
          password: _passCtrl.text,
        );
    _waitTimer?.cancel();
    if (!mounted) return;
    if (_wakingServer) setState(() => _wakingServer = false);
    final s = ref.read(authStateProvider);
    if (s.isAuthenticated) context.go('/home');
    if (s.error != null) _showError(s.error!);
  }

  Future<void> _forgotPassword() async {
    final email = _emailCtrl.text.trim().toLowerCase();
    if (email.isEmpty || !email.contains('@')) {
      _showError('Enter your email address first to reset your password.');
      return;
    }
    FocusScope.of(context).unfocus();
    try {
      await AuthService().forgotPassword(email);
      if (!mounted) return;
      context.push('/otp', extra: email);
    } catch (_) {
      if (!mounted) return;
      _showError('Could not send reset code. Please check your connection.');
    }
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg,
            style: GoogleFonts.outfit(fontSize: 13, fontWeight: FontWeight.w500)),
        backgroundColor: const Color(0xFFEF4444),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 20),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(authStateProvider);
    final size = MediaQuery.of(context).size;
    final isDark = context.isDark;

    return LoadingOverlay(
      isLoading: state.isLoading,
      child: Scaffold(
        backgroundColor: context.bg,
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 28),
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: size.height - MediaQuery.of(context).padding.top - MediaQuery.of(context).padding.bottom),
              child: IntrinsicHeight(
                child: FadeSlideIn(
                  duration: const Duration(milliseconds: 260),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 48),

                        // ── Brand logo ───────────────────────────
                        Center(
                          child: Container(
                            width: 68,
                            height: 68,
                            decoration: BoxDecoration(
                              color: isDark ? AppColors.primary.withValues(alpha: 0.22) : AppColors.primaryLight,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Icon(Icons.school_rounded,
                                color: isDark ? const Color(0xFF9B8DF7) : AppColors.primary, size: 32),
                          ),
                        ),
                        const SizedBox(height: 20),

                        // ── Heading ──────────────────────────────
                        Center(
                          child: Text('Welcome back',
                              style: GoogleFonts.outfit(
                                  fontSize: 28,
                                  fontWeight: FontWeight.w800,
                                  color: context.textPri,
                                  letterSpacing: -0.5)),
                        ),
                        const SizedBox(height: 6),
                        Center(
                          child: Text('Sign in to your account',
                              style: GoogleFonts.outfit(
                                  fontSize: 15,
                                  color: context.textSec)),
                        ),
                        const SizedBox(height: 40),

                        // ── Email ────────────────────────────────
                        _FieldLabel('Email address', color: context.textPri),
                        const SizedBox(height: 8),
                        TextFormField(
                          controller: _emailCtrl,
                          keyboardType: TextInputType.emailAddress,
                          textInputAction: TextInputAction.next,
                          style: GoogleFonts.outfit(fontSize: 15, color: context.textPri),
                          decoration: _inputDeco(
                              context: context,
                              hint: 'you@university.edu',
                              icon: Icons.email_outlined),
                          validator: (v) => (v == null || !v.contains('@'))
                              ? 'Enter a valid email'
                              : null,
                        ),
                        const SizedBox(height: 20),

                        // ── Password ─────────────────────────────
                        _FieldLabel('Password', color: context.textPri),
                        const SizedBox(height: 8),
                        TextFormField(
                          controller: _passCtrl,
                          obscureText: _obscure,
                          textInputAction: TextInputAction.done,
                          onFieldSubmitted: (_) => _submit(),
                          style: GoogleFonts.outfit(fontSize: 15, color: context.textPri),
                          decoration: _inputDeco(
                            context: context,
                            hint: '••••••••',
                            icon: Icons.lock_outline_rounded,
                            suffix: IconButton(
                              icon: Icon(
                                _obscure
                                    ? Icons.visibility_outlined
                                    : Icons.visibility_off_outlined,
                                color: context.textLt,
                                size: 20,
                              ),
                              onPressed: () => setState(() => _obscure = !_obscure),
                            ),
                          ),
                          validator: (v) => (v == null || v.length < 6)
                              ? 'Minimum 6 characters'
                              : null,
                        ),
                        const SizedBox(height: 12),

                        // ── Forgot password ───────────────────────
                        Align(
                          alignment: Alignment.centerRight,
                          child: GestureDetector(
                            onTap: _forgotPassword,
                            child: Text('Forgot Password?',
                                style: GoogleFonts.outfit(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: isDark ? const Color(0xFF9B8DF7) : AppColors.primary)),
                          ),
                        ),
                        const SizedBox(height: 28),

                        // ── Sign in button ────────────────────────
                        _GradientButton(
                          label: 'Sign In',
                          isLoading: state.isLoading,
                          onTap: state.isLoading ? null : _submit,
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
                        const SizedBox(height: 24),

                        // ── Divider ───────────────────────────────
                        Row(children: [
                          Expanded(child: Divider(color: context.divColor)),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            child: Text('OR',
                                style: GoogleFonts.outfit(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: context.textLt,
                                    letterSpacing: 1)),
                          ),
                          Expanded(child: Divider(color: context.divColor)),
                        ]),
                        const SizedBox(height: 20),

                        // ── Google button ─────────────────────────
                        _GoogleButton(),
                        const Spacer(),

                        // ── Bottom link ───────────────────────────
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 24),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text("Don't have an account?",
                                  style: GoogleFonts.outfit(
                                      fontSize: 14,
                                      color: context.textSec)),
                              const SizedBox(width: 4),
                              GestureDetector(
                                onTap: () => context.push('/signup'),
                                child: Text('Sign up',
                                    style: GoogleFonts.outfit(
                                        fontSize: 14,
                                        color: isDark ? const Color(0xFF9B8DF7) : AppColors.primary,
                                        fontWeight: FontWeight.w700)),
                              ),
                            ],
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

  InputDecoration _inputDeco({
    required BuildContext context,
    required String hint,
    required IconData icon,
    Widget? suffix,
  }) =>
      InputDecoration(
        hintText: hint,
        hintStyle: GoogleFonts.outfit(
            color: context.textLt, fontSize: 14),
        prefixIcon: Icon(icon, size: 20, color: context.textSec),
        suffixIcon: suffix != null
            ? Padding(
                padding: const EdgeInsets.only(right: 4),
                child: suffix,
              )
            : null,
        filled: true,
        fillColor: context.cardBg,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide(color: context.borderCol)),
        enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide(color: context.borderCol)),
        focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide:
                const BorderSide(color: AppColors.primary, width: 1.5)),
        errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: Color(0xFFEF4444))),
        focusedErrorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide:
                const BorderSide(color: Color(0xFFEF4444), width: 1.5)),
      );
}

// ── Supporting widgets ──────────────────────────────────────────────────────

class _FieldLabel extends StatelessWidget {
  final String text;
  final Color color;
  const _FieldLabel(this.text, {required this.color});
  @override
  Widget build(BuildContext context) => Text(text,
      style: GoogleFonts.outfit(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: color));
}

class _GradientButton extends StatelessWidget {
  final String label;
  final bool isLoading;
  final VoidCallback? onTap;
  const _GradientButton({required this.label, this.isLoading = false, this.onTap});

  @override
  Widget build(BuildContext context) {
    return PressButton(
      scaleDown: 0.98,
      onTap: onTap,
      child: Container(
        width: double.infinity,
        height: 54,
        decoration: BoxDecoration(
          gradient: onTap != null
              ? AppColors.heroGradient
              : const LinearGradient(
                  colors: [Color(0xFFCCCCCC), Color(0xFFCCCCCC)]),
          borderRadius: BorderRadius.circular(16),
          boxShadow: onTap != null
              ? [
                  BoxShadow(
                      color: AppColors.primary.withValues(alpha: context.isDark ? 0.4 : 0.30),
                      blurRadius: 16,
                      offset: const Offset(0, 6))
                ]
              : [],
        ),
        child: Center(
          child: isLoading
              ? const SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(
                      strokeWidth: 2.5, color: Colors.white))
              : Text(label,
                  style: GoogleFonts.outfit(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: Colors.white)),
        ),
      ),
    );
  }
}

class _GoogleButton extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final isDark = context.isDark;
    return PressButton(
      scaleDown: 0.98,
      onTap: () {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Google Sign-In is coming soon. Please sign in with email & password.',
              style: GoogleFonts.outfit(fontSize: 13, fontWeight: FontWeight.w500),
            ),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            margin: const EdgeInsets.fromLTRB(16, 0, 16, 20),
          ),
        );
      },
      child: Container(
        width: double.infinity,
        height: 54,
        decoration: BoxDecoration(
          color: context.cardBg,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: context.borderCol, width: 1.5),
          boxShadow: [
            BoxShadow(
                color: Colors.black.withValues(alpha: isDark ? 0.3 : 0.04),
                blurRadius: 8,
                offset: const Offset(0, 2))
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 20,
              height: 20,
              alignment: Alignment.center,
              child: Text('G',
                  style: GoogleFonts.outfit(
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                      color: const Color(0xFF4285F4))),
            ),
            const SizedBox(width: 12),
            Text('Continue with Google',
                style: GoogleFonts.outfit(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: context.textPri)),
          ],
        ),
      ),
    );
  }
}
