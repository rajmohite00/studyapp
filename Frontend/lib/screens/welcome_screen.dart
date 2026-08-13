import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../widgets/animations.dart';
import '../app_theme.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDark;

    return Scaffold(
      backgroundColor: context.bg,
      body: SafeArea(
        child: Column(
          children: [
            // ── Top logo bar ─────────────────────────────────
            FadeSlideIn(
              duration: const Duration(milliseconds: 250),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
                child: Row(children: [
                  Container(
                    width: 38, height: 38,
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.school_rounded,
                        color: Colors.white, size: 20),
                  ),
                  const SizedBox(width: 10),
                  Text('StudyCoach',
                      style: GoogleFonts.outfit(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: context.textPri)),
                ]),
              ),
            ),

            // ── Hero content ──────────────────────────────────
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 28),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Badge
                    FadeSlideIn(
                      delay: const Duration(milliseconds: 40),
                      duration: const Duration(milliseconds: 250),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withValues(alpha: isDark ? 0.22 : 0.08),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                              color: AppColors.primary
                                  .withValues(alpha: isDark ? 0.4 : 0.2)),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.auto_awesome_rounded,
                                size: 12, color: isDark ? const Color(0xFF9B8DF7) : AppColors.primary),
                            const SizedBox(width: 6),
                            Text('AI-POWERED LEARNING',
                                style: GoogleFonts.outfit(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w700,
                                    color: isDark ? const Color(0xFF9B8DF7) : AppColors.primary,
                                    letterSpacing: 0.8)),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Headline
                    FadeSlideIn(
                      delay: const Duration(milliseconds: 80),
                      duration: const Duration(milliseconds: 250),
                      child: Text('Study\nSmarter.',
                          style: GoogleFonts.outfit(
                              fontSize: 52,
                              fontWeight: FontWeight.w900,
                              color: context.textPri,
                              height: 1.05,
                              letterSpacing: -1.5)),
                    ),
                    const SizedBox(height: 18),

                    // Subtitle
                    FadeSlideIn(
                      delay: const Duration(milliseconds: 120),
                      duration: const Duration(milliseconds: 250),
                      child: Text(
                          'Your personal AI study coach with smart exam planning, practice tests, and AI tutoring.',
                          style: GoogleFonts.outfit(
                              fontSize: 15,
                              color: context.textSec,
                              height: 1.6)),
                    ),
                    const SizedBox(height: 32),

                    // Feature pills
                    FadeSlideIn(
                      delay: const Duration(milliseconds: 160),
                      duration: const Duration(milliseconds: 250),
                      child: Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          _Pill(Icons.auto_awesome_rounded, 'AI Tutor',
                              isDark ? const Color(0xFF9B8DF7) : AppColors.primary),
                          const _Pill(Icons.calendar_today_rounded,
                              'Exam Planner', Color(0xFF059669)),
                          const _Pill(Icons.quiz_rounded, 'Practice Tests',
                              Color(0xFFD97706)),
                          const _Pill(Icons.smart_toy_rounded, 'AI Chat',
                              Color(0xFF0284C7)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // ── Bottom CTAs ────────────────────────────────────
            FadeSlideIn(
              delay: const Duration(milliseconds: 200),
              duration: const Duration(milliseconds: 250),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
                child: Column(children: [
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: PressButton(
                      scaleDown: 0.98,
                      onTap: () => context.push('/signup'),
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
                        child: Text('Get Started',
                            style: GoogleFonts.outfit(
                                fontSize: 16,
                                color: Colors.white,
                                fontWeight: FontWeight.w700)),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text('Already have an account?',
                          style: GoogleFonts.outfit(
                              fontSize: 14,
                              color: context.textSec)),
                      const SizedBox(width: 4),
                      GestureDetector(
                        onTap: () => context.push('/login'),
                        child: Text('Log in',
                            style: GoogleFonts.outfit(
                                fontSize: 14,
                                color: isDark ? const Color(0xFF9B8DF7) : AppColors.primary,
                                fontWeight: FontWeight.w700)),
                      ),
                    ],
                  ),
                ]),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  const _Pill(this.icon, this.label, this.color);

  @override
  Widget build(BuildContext context) => Container(
        padding:
            const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: color.withValues(alpha: context.isDark ? 0.18 : 0.08),
          borderRadius: BorderRadius.circular(20),
          border:
              Border.all(color: color.withValues(alpha: context.isDark ? 0.35 : 0.2)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 13, color: color),
            const SizedBox(width: 5),
            Text(label,
                style: GoogleFonts.outfit(
                    fontSize: 12,
                    color: color,
                    fontWeight: FontWeight.w600)),
          ],
        ),
      );
}
