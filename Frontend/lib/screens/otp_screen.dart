import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/auth_service.dart';
import '../widgets/animations.dart';
import '../app_theme.dart';

class OtpScreen extends StatefulWidget {
  final String email;
  const OtpScreen({super.key, required this.email});

  @override
  State<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends State<OtpScreen> {
  final _formKey = GlobalKey<FormState>();
  final _otpCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  bool _obscure = true;
  bool _loading = false;

  @override
  void dispose() {
    _otpCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (widget.email.trim().isEmpty) {
      _showSnack('Email address is missing. Go back and enter your email.', isError: true);
      return;
    }
    setState(() => _loading = true);
    try {
      await AuthService().resetPassword(
        email: widget.email.trim().toLowerCase(),
        otp: _otpCtrl.text.trim(),
        newPassword: _passCtrl.text,
      );
      if (!mounted) return;
      setState(() => _loading = false);
      _showSnack('Password reset successfully!');
      context.go('/login');
    } catch (e) {
      if (!mounted) return;
      setState(() => _loading = false);
      String msg = 'Invalid or expired OTP. Please try again.';
      if (e is DioException && e.response?.data is Map) {
        final err = (e.response!.data as Map)['error'];
        if (err is Map && err['message'] != null) {
          msg = err['message'].toString();
        }
      }
      _showSnack(msg, isError: true);
    }
  }

  void _showSnack(String msg, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg),
      backgroundColor: isError ? const Color(0xFFEF4444) : const Color(0xFF059669),
      behavior: SnackBarBehavior.floating,
    ));
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDark;

    return Scaffold(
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
                  // Back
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

                  // Icon
                  Container(
                    width: 52, height: 52,
                    decoration: BoxDecoration(
                        color: AppColors.primary,
                        borderRadius: BorderRadius.circular(14)),
                    child: const Icon(Icons.mark_email_read_outlined,
                        color: Colors.white, size: 26),
                  ),
                  const SizedBox(height: 20),
                  Text('Check your email',
                      style: GoogleFonts.outfit(
                          fontSize: 28,
                          fontWeight: FontWeight.w800,
                          color: context.textPri,
                          letterSpacing: -0.5)),
                  const SizedBox(height: 8),
                  Text(
                    'We sent a 6-digit code to\n${widget.email}',
                    style: GoogleFonts.outfit(
                        fontSize: 14,
                        color: context.textSec,
                        height: 1.5),
                  ),
                  const SizedBox(height: 36),

                  // OTP field
                  _Label('6-digit OTP code', color: context.textPri),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _otpCtrl,
                    keyboardType: TextInputType.number,
                    maxLength: 6,
                    textAlign: TextAlign.center,
                    style: GoogleFonts.outfit(
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 8,
                        color: context.textPri),
                    decoration: _inputDeco(context, '• • • • • •', Icons.pin_outlined)
                        .copyWith(counterText: '', prefixIcon: null,
                            contentPadding: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 16)),
                    validator: (v) => v == null || v.length < 6
                        ? 'Enter all 6 digits'
                        : null,
                  ),
                  const SizedBox(height: 20),

                  // New password
                  _Label('New password', color: context.textPri),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _passCtrl,
                    obscureText: _obscure,
                    textInputAction: TextInputAction.done,
                    onFieldSubmitted: (_) => _submit(),
                    style: GoogleFonts.outfit(fontSize: 14, color: context.textPri),
                    decoration: _inputDeco(
                        context,
                        'Min 8 characters', Icons.lock_outlined,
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
                  const SizedBox(height: 32),

                  // Submit
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: PressButton(
                      scaleDown: 0.98,
                      onTap: _loading ? null : _submit,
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
                        child: _loading
                            ? const SizedBox(
                                width: 20, height: 20,
                                child: CircularProgressIndicator(
                                    strokeWidth: 2, color: Colors.white))
                            : Text('Reset Password',
                                style: GoogleFonts.outfit(
                                    fontSize: 16,
                                    color: Colors.white,
                                    fontWeight: FontWeight.w700)),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Center(
                    child: GestureDetector(
                      onTap: () => context.pop(),
                      child: Text('Back to login',
                          style: GoogleFonts.outfit(
                              fontSize: 13,
                              color: isDark ? const Color(0xFF9B8DF7) : AppColors.primary,
                              fontWeight: FontWeight.w700)),
                    ),
                  ),
                  const SizedBox(height: 24),
                ],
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
        hintStyle: GoogleFonts.outfit(color: context.textLt, fontSize: 14),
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
          borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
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
