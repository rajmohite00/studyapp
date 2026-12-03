import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../providers/auth_provider.dart';
import '../providers/test_provider.dart';
import '../widgets/animations.dart';
import '../app_theme.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authStateProvider).user;
    final statsAsync = ref.watch(testStatsProvider);
    final isDark = context.isDark;

    if (user == null) {
      return Scaffold(
        backgroundColor: context.bg,
        body: const Center(child: CircularProgressIndicator(color: AppColors.primary)),
      );
    }

    final initials = user.name.split(' ')
        .map((w) => w.isEmpty ? '' : w[0].toUpperCase()).take(2).join();

    return Scaffold(
      backgroundColor: context.bg,
      appBar: AppBar(
        backgroundColor: context.surfaceBg,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        centerTitle: true,
        title: Text('Profile', style: GoogleFonts.outfit(
            fontSize: 18, fontWeight: FontWeight.w700, color: context.textPri)),
        bottom: PreferredSize(preferredSize: const Size.fromHeight(1),
            child: Divider(height: 1, color: context.divColor)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 24, 16, 40),
        child: Column(children: [
          // ── Avatar & name ────────────────────────────
          FadeSlideIn(
            duration: const Duration(milliseconds: 250),
            child: Column(children: [
              Stack(children: [
                Container(
                  width: 90, height: 90,
                  decoration: BoxDecoration(
                    gradient: AppColors.heroGradient,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primary.withValues(alpha: isDark ? 0.4 : 0.25),
                        blurRadius: 16,
                        offset: const Offset(0, 6),
                      )
                    ],
                  ),
                  child: Center(child: Text(initials, style: GoogleFonts.outfit(
                      fontSize: 30, fontWeight: FontWeight.w800, color: Colors.white))),
                ),
                Positioned(
                  bottom: 0, right: 0,
                  child: GestureDetector(
                    onTap: () => context.push('/profile-setup'),
                    child: Container(
                      width: 28, height: 28,
                      decoration: BoxDecoration(
                        color: context.cardBg,
                        shape: BoxShape.circle,
                        border: Border.all(color: context.surfaceBg, width: 2),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: isDark ? 0.35 : 0.10),
                            blurRadius: 6,
                            offset: const Offset(0, 2),
                          )
                        ],
                      ),
                      child: Icon(Icons.edit_rounded,
                          size: 14, color: isDark ? const Color(0xFF9B8DF7) : AppColors.primary),
                    ),
                  ),
                ),
              ]),
              const SizedBox(height: 14),
              Text(user.name, style: GoogleFonts.outfit(
                  fontSize: 20, fontWeight: FontWeight.w800, color: context.textPri)),
              const SizedBox(height: 4),
              Text(user.email, style: GoogleFonts.outfit(
                  fontSize: 13, color: context.textSec)),
              const SizedBox(height: 12),
              // Tags
              Wrap(spacing: 8, alignment: WrapAlignment.center, children: [
                if (user.profile.grade.isNotEmpty)
                  _Tag(label: user.profile.grade, filled: false),
                if (user.profile.targetExam.isNotEmpty)
                  _Tag(label: user.profile.targetExam, filled: true),
              ]),
            ]),
          ),
          const SizedBox(height: 24),

          // ── Stats ─────────────────────────────────────
          statsAsync.when(
            loading: () => const SizedBox(),
            error: (_, __) => const SizedBox(),
            data: (stats) => FadeSlideIn(
              delay: const Duration(milliseconds: 60),
              duration: const Duration(milliseconds: 250),
              child: Container(
                decoration: BoxDecoration(
                  color: context.cardBg,
                  borderRadius: BorderRadius.circular(18),
                  border: isDark ? Border.all(color: context.borderCol) : null,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: isDark ? 0.35 : 0.04),
                      blurRadius: 10,
                      offset: const Offset(0, 3),
                    )
                  ],
                ),
                child: Row(children: [
                  Expanded(child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 20),
                    child: Column(children: [
                      Text('${stats.totalTests * 2}h',
                          style: GoogleFonts.outfit(fontSize: 22,
                              fontWeight: FontWeight.w800, color: isDark ? const Color(0xFF9B8DF7) : AppColors.primary)),
                      Text('Hours Studied', style: GoogleFonts.outfit(
                          fontSize: 12, color: context.textSec)),
                    ]),
                  )),
                  Container(width: 1, height: 44, color: context.divColor),
                  Expanded(child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 20),
                    child: Column(children: [
                      Text('${stats.totalTests}', style: GoogleFonts.outfit(
                          fontSize: 22, fontWeight: FontWeight.w800, color: isDark ? const Color(0xFF9B8DF7) : AppColors.primary)),
                      Text('Tests Taken', style: GoogleFonts.outfit(
                          fontSize: 12, color: context.textSec)),
                    ]),
                  )),
                  Container(width: 1, height: 44, color: context.divColor),
                  Expanded(child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 20),
                    child: Column(children: [
                      Text('${stats.avgScore}%', style: GoogleFonts.outfit(
                          fontSize: 22, fontWeight: FontWeight.w800, color: isDark ? const Color(0xFF9B8DF7) : AppColors.primary)),
                      Text('Avg Score', style: GoogleFonts.outfit(
                          fontSize: 12, color: context.textSec)),
                    ]),
                  )),
                ]),
              ),
            ),
          ),
          const SizedBox(height: 24),

          // ── Menu ──────────────────────────────────────
          FadeSlideIn(
            delay: const Duration(milliseconds: 120),
            duration: const Duration(milliseconds: 250),
            child: _MenuCard(items: [
              _MI(icon: Icons.person_outline_rounded,    label: 'Account',
                  onTap: () => context.push('/profile-setup')),
              _MI(icon: Icons.notifications_outlined,    label: 'Notifications',
                  onTap: () => context.push('/settings')),
              _MI(icon: Icons.settings_outlined,         label: 'Settings',
                  onTap: () => context.push('/settings')),
              _MI(icon: Icons.help_outline_rounded,      label: 'Help & Support',
                  onTap: () => _showInfoDialog(context, 'Help & Support',
                      'Need help with your study plan or tests? Ask the AI Tutor anytime or reach out to support@studycoach.app.')),
              _MI(icon: Icons.security_outlined,         label: 'Privacy Policy',
                  onTap: () => _showInfoDialog(context, 'Privacy Policy',
                      'Your study plans, test history, and chat sessions are stored securely and used only to personalize your learning experience.')),
              _MI(icon: Icons.info_outline_rounded,      label: 'About',
                  onTap: () => _showInfoDialog(context, 'StudyCoach AI v1.0.0',
                      'Your personal AI study coach with smart exam planning, practice tests, and AI tutoring.')),
            ]),
          ),
          const SizedBox(height: 24),

          // ── Logout ────────────────────────────────────
          FadeSlideIn(
            delay: const Duration(milliseconds: 160),
            duration: const Duration(milliseconds: 250),
            child: PressButton(
              scaleDown: 0.97,
              onTap: () => _confirmLogout(context, ref),
              child: Container(
                width: double.infinity, height: 52,
                decoration: BoxDecoration(
                  color: isDark ? const Color(0xFF2C1515) : const Color(0xFFFFF0F0),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                      color: const Color(0xFFEF4444).withValues(alpha: isDark ? 0.45 : 0.30), width: 1.5),
                ),
                child: Center(child: Row(mainAxisSize: MainAxisSize.min, children: [
                  const Icon(Icons.logout_rounded, color: Color(0xFFEF4444), size: 20),
                  const SizedBox(width: 10),
                  Text('Log Out', style: GoogleFonts.outfit(
                      fontSize: 15, fontWeight: FontWeight.w700,
                      color: const Color(0xFFEF4444))),
                ])),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text('StudyCoach AI  v1.0.0', style: GoogleFonts.outfit(
              fontSize: 11, color: context.textLt)),
        ]),
      ),
    );
  }

  void _showInfoDialog(BuildContext context, String title, String message) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: context.cardBg,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(title, style: GoogleFonts.outfit(
            fontWeight: FontWeight.w800, fontSize: 18, color: context.textPri)),
        content: Text(message,
            style: GoogleFonts.outfit(color: context.textSec, fontSize: 14, height: 1.5)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Close', style: GoogleFonts.outfit(
                color: context.isDark ? const Color(0xFF9B8DF7) : AppColors.primary,
                fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );
  }

  void _confirmLogout(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: context.cardBg,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('Log Out?', style: GoogleFonts.outfit(
            fontWeight: FontWeight.w800, fontSize: 18, color: context.textPri)),
        content: Text('You\'ll need to sign in again to access your account.',
            style: GoogleFonts.outfit(color: context.textSec, fontSize: 14)),
        actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        actions: [
          OutlinedButton(
            onPressed: () => Navigator.pop(context),
            style: OutlinedButton.styleFrom(
              side: BorderSide(color: context.divColor),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            ),
            child: Text('Cancel', style: GoogleFonts.outfit(
                color: context.textPri, fontWeight: FontWeight.w600)),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              await ref.read(authStateProvider.notifier).logout();
              if (context.mounted) context.go('/welcome');
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFEF4444),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              elevation: 0,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            ),
            child: Text('Log Out', style: GoogleFonts.outfit(
                color: Colors.white, fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );
  }
}

// ── Supporting widgets ────────────────────────────────────────────────────────
class _Tag extends StatelessWidget {
  final String label;
  final bool filled;
  const _Tag({required this.label, required this.filled});
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: BoxDecoration(
        color: filled ? AppColors.primary : Colors.transparent,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: filled ? AppColors.primary : context.divColor),
      ),
      child: Text(label, style: GoogleFonts.outfit(fontSize: 12,
          fontWeight: FontWeight.w600,
          color: filled ? Colors.white : context.textSec)),
    );
  }
}

class _MenuCard extends StatelessWidget {
  final List<_MI> items;
  const _MenuCard({required this.items});
  @override
  Widget build(BuildContext context) {
    final isDark = context.isDark;
    return Container(
      decoration: BoxDecoration(
        color: context.cardBg,
        borderRadius: BorderRadius.circular(18),
        border: isDark ? Border.all(color: context.borderCol) : null,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.35 : 0.04),
            blurRadius: 10,
            offset: const Offset(0, 3),
          )
        ],
      ),
      child: Column(
        children: items.asMap().entries.map((e) {
          final isLast = e.key == items.length - 1;
          return Column(children: [
            InkWell(
              onTap: e.value.onTap,
              borderRadius: BorderRadius.circular(18),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                child: Row(children: [
                  Container(
                    width: 38, height: 38,
                    decoration: BoxDecoration(
                        color: isDark ? AppColors.primary.withValues(alpha: 0.22) : AppColors.primaryLight,
                        borderRadius: BorderRadius.circular(11)),
                    child: Icon(e.value.icon, size: 18, color: isDark ? const Color(0xFF9B8DF7) : AppColors.primary),
                  ),
                  const SizedBox(width: 14),
                  Expanded(child: Text(e.value.label, style: GoogleFonts.outfit(
                      fontSize: 14, fontWeight: FontWeight.w500, color: context.textPri))),
                  Icon(Icons.chevron_right_rounded, size: 18, color: context.textLt),
                ]),
              ),
            ),
            if (!isLast) Divider(height: 1, indent: 68, color: context.divColor),
          ]);
        }).toList(),
      ),
    );
  }
}

class _MI {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  const _MI({required this.icon, required this.label, required this.onTap});
}
