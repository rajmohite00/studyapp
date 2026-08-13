import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../app_theme.dart';
import '../providers/exam_plan_provider.dart';
import '../widgets/animations.dart';

// Provider for subject info — auto-disposes, keyed by subject name
final subjectInfoProvider = FutureProvider.autoDispose.family<Map<String, dynamic>, String>((ref, subject) async {
  final service = ref.read(examPlanServiceProvider);
  return service.getSubjectInfo(subject);
});

class SubjectInfoScreen extends ConsumerWidget {
  final String subject;
  const SubjectInfoScreen({super.key, required this.subject});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final infoAsync = ref.watch(subjectInfoProvider(subject));
    final isDark = context.isDark;

    return Scaffold(
      backgroundColor: context.bg,
      appBar: AppBar(
        backgroundColor: context.surfaceBg,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        title: Text(subject, style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.w800, color: context.textPri)),
        leading: IconButton(
          icon: Icon(Icons.arrow_back_rounded, color: context.textPri),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.refresh_rounded, color: isDark ? const Color(0xFF9B8DF7) : AppColors.primary),
            tooltip: 'Refresh',
            onPressed: () => ref.invalidate(subjectInfoProvider(subject)),
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Divider(height: 1, color: context.divColor),
        ),
      ),
      body: infoAsync.when(
        loading: () => _buildLoading(context, subject),
        error: (e, _) => _buildError(context, ref, e.toString()),
        data: (info) => _buildContent(context, info),
      ),
    );
  }

  Widget _buildLoading(BuildContext context, String subject) => Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(
              width: 56, height: 56,
              child: CircularProgressIndicator(color: AppColors.primary, strokeWidth: 3),
            ),
            const SizedBox(height: 24),
            Text(
              'Generating AI content for\n$subject...',
              textAlign: TextAlign.center,
              style: GoogleFonts.outfit(fontSize: 16, color: context.textSec, fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: 8),
            Text('Powered by Groq 🤖', style: GoogleFonts.outfit(fontSize: 12, color: context.textLt)),
          ],
        ),
      );

  Widget _buildError(BuildContext context, WidgetRef ref, String err) => Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.wifi_off_rounded, size: 56, color: context.textLt),
              const SizedBox(height: 16),
              Text('Failed to load', style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.w700, color: context.textPri)),
              const SizedBox(height: 8),
              Text(err, textAlign: TextAlign.center, style: GoogleFonts.outfit(fontSize: 13, color: context.textSec)),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: () => ref.invalidate(subjectInfoProvider(subject)),
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('Try Again'),
                style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
              ),
            ],
          ),
        ),
      );

  Widget _buildContent(BuildContext context, Map<String, dynamic> info) {
    final topics = (info['topics'] as List?)?.cast<Map>() ?? [];
    final pyqs = (info['pyqs'] as List?)?.cast<Map>() ?? [];

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header pill
          FadeSlideIn(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                gradient: AppColors.heroGradient,
                borderRadius: BorderRadius.circular(30),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('🤖', style: TextStyle(fontSize: 14)),
                  const SizedBox(width: 6),
                  Text('AI-generated • Powered by Groq', style: GoogleFonts.outfit(fontSize: 12, color: Colors.white, fontWeight: FontWeight.w600)),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),

          // ── TOPICS ─────────────────────────────────────────────────────
          _SectionHeader(icon: Icons.menu_book_rounded, title: 'Key Topics', color: context.isDark ? const Color(0xFF9B8DF7) : AppColors.primary),
          const SizedBox(height: 12),
          ...topics.asMap().entries.map((e) => FadeSlideIn(
                delay: Duration(milliseconds: 60 * e.key),
                child: _TopicCard(topic: Map<String, dynamic>.from(e.value)),
              )),

          const SizedBox(height: 28),

          // ── PYQs ───────────────────────────────────────────────────────
          const _SectionHeader(icon: Icons.history_edu_rounded, title: 'Previous Year Questions', color: Color(0xFF7C3AED)),
          const SizedBox(height: 12),
          ...pyqs.asMap().entries.map((e) => FadeSlideIn(
                delay: Duration(milliseconds: 60 * e.key),
                child: _PYQCard(pyq: Map<String, dynamic>.from(e.value), index: e.key + 1),
              )),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final IconData icon;
  final String title;
  final Color color;
  const _SectionHeader({required this.icon, required this.title, required this.color});

  @override
  Widget build(BuildContext context) => Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(color: color.withValues(alpha: context.isDark ? 0.2 : 0.1), borderRadius: BorderRadius.circular(10)),
            child: Icon(icon, color: color, size: 18),
          ),
          const SizedBox(width: 10),
          Text(title, style: GoogleFonts.outfit(fontSize: 16, fontWeight: FontWeight.w800, color: context.textPri)),
        ],
      );
}

class _TopicCard extends StatelessWidget {
  final Map<String, dynamic> topic;
  const _TopicCard({required this.topic});

  @override
  Widget build(BuildContext context) {
    final weightage = topic['weightage'] as String? ?? 'Medium';
    final weightColor = weightage == 'High'
        ? const Color(0xFF059669)
        : weightage == 'Low'
            ? context.textSec
            : const Color(0xFFF59E0B);
    final isDark = context.isDark;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: context.cardBg,
        borderRadius: BorderRadius.circular(14),
        border: isDark ? Border.all(color: context.borderCol) : null,
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: isDark ? 0.3 : 0.04), blurRadius: 12)],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 4,
            height: 50,
            decoration: BoxDecoration(color: weightColor, borderRadius: BorderRadius.circular(4)),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(topic['name'] ?? '', style: GoogleFonts.outfit(fontSize: 14, fontWeight: FontWeight.w700, color: context.textPri)),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(color: weightColor.withValues(alpha: isDark ? 0.2 : 0.1), borderRadius: BorderRadius.circular(8)),
                      child: Text(weightage, style: GoogleFonts.outfit(fontSize: 10, fontWeight: FontWeight.w700, color: weightColor)),
                    ),
                  ],
                ),
                if (topic['description'] != null) ...[
                  const SizedBox(height: 4),
                  Text(topic['description'], style: GoogleFonts.outfit(fontSize: 12, color: context.textSec, height: 1.4)),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PYQCard extends StatelessWidget {
  final Map<String, dynamic> pyq;
  final int index;
  const _PYQCard({required this.pyq, required this.index});

  @override
  Widget build(BuildContext context) {
    final difficulty = pyq['difficulty'] as String? ?? 'Medium';
    final diffColor = difficulty == 'Easy'
        ? const Color(0xFF059669)
        : difficulty == 'Hard'
            ? const Color(0xFFDC2626)
            : const Color(0xFFF59E0B);
    final isDark = context.isDark;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: context.cardBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFF7C3AED).withValues(alpha: isDark ? 0.35 : 0.15)),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: isDark ? 0.3 : 0.04), blurRadius: 12)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 26, height: 26,
                decoration: BoxDecoration(
                  color: const Color(0xFF7C3AED).withValues(alpha: isDark ? 0.22 : 0.1),
                  shape: BoxShape.circle,
                ),
                child: Center(child: Text('$index', style: GoogleFonts.outfit(fontSize: 12, fontWeight: FontWeight.w800, color: isDark ? const Color(0xFFA78BFA) : const Color(0xFF7C3AED)))),
              ),
              const SizedBox(width: 8),
              Text('${pyq['year'] ?? ''}', style: GoogleFonts.outfit(fontSize: 13, fontWeight: FontWeight.w700, color: context.textSec)),
              const Spacer(),
              // Marks badge
              if (pyq['marks'] != null)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: isDark ? 0.2 : 0.08),
                    borderRadius: BorderRadius.circular(6)),
                  child: Text('${pyq['marks']} marks', style: GoogleFonts.outfit(fontSize: 10, fontWeight: FontWeight.w600, color: isDark ? const Color(0xFF9B8DF7) : AppColors.primary)),
                ),
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                decoration: BoxDecoration(color: diffColor.withValues(alpha: isDark ? 0.2 : 0.1), borderRadius: BorderRadius.circular(6)),
                child: Text(difficulty, style: GoogleFonts.outfit(fontSize: 10, fontWeight: FontWeight.w700, color: diffColor)),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(pyq['question'] ?? '', style: GoogleFonts.outfit(fontSize: 13, color: context.textPri, height: 1.5)),
        ],
      ),
    );
  }
}
