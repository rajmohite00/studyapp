import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../providers/test_provider.dart';
import '../models/test_model.dart';
import '../app_theme.dart';
import '../widgets/shimmer_box.dart';

class TestAnalyticsScreen extends ConsumerWidget {
  const TestAnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final statsAsync = ref.watch(testStatsProvider);

    return Scaffold(
      backgroundColor: context.bg,
      appBar: AppBar(
        backgroundColor: context.surfaceBg,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new_rounded,
              size: 18, color: context.textPri),
          onPressed: () => context.pop(),
        ),
        title: Text('Analytics',
            style: GoogleFonts.outfit(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: context.textPri)),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Divider(height: 1, color: context.divColor),
        ),
      ),
      body: statsAsync.when(
        loading: () => const SingleChildScrollView(
          padding: EdgeInsets.all(16),
          child: Column(children: [
            ShimmerCard(height: 80),
            ShimmerCard(height: 80),
            ShimmerCard(height: 160),
            ShimmerCard(height: 120),
          ]),
        ),
        error: (e, _) => Center(child: Text('Error: $e', style: GoogleFonts.outfit(color: context.textSec))),
        data: (stats) => stats.totalTests == 0
            ? _EmptyAnalytics()
            : _AnalyticsBody(stats: stats),
      ),
    );
  }
}

class _EmptyAnalytics extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Icon(Icons.bar_chart_rounded, size: 56, color: context.textLt),
        const SizedBox(height: 16),
        Text('No analytics yet',
            style: GoogleFonts.outfit(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: context.textSec)),
        const SizedBox(height: 8),
        Text('Complete some tests to see your performance trends.',
            textAlign: TextAlign.center,
            style: GoogleFonts.outfit(fontSize: 13, color: context.textLt)),
      ]),
    );
  }
}

class _AnalyticsBody extends StatelessWidget {
  final TestStats stats;
  const _AnalyticsBody({required this.stats});

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDark;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Top stats ─────────────────────────────────────
          const _SectionHeader(title: 'Overview'),
          const SizedBox(height: 10),
          GridView.count(
            crossAxisCount: 2,
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            childAspectRatio: 1.45,
            children: [
              _OverviewCard(
                  label: 'Total Tests',
                  value: '${stats.totalTests}',
                  icon: Icons.quiz_outlined,
                  color: isDark ? const Color(0xFF9B8DF7) : AppColors.primary),
              _OverviewCard(
                  label: 'Avg Score',
                  value: '${stats.avgScore}%',
                  icon: Icons.bar_chart_rounded,
                  color: AppColors.accentGreen),
              _OverviewCard(
                  label: 'Best Score',
                  value: '${stats.highestScore}%',
                  icon: Icons.emoji_events_outlined,
                  color: AppColors.accentOrange),
              _OverviewCard(
                  label: 'Accuracy',
                  value: '${stats.overallAccuracy}%',
                  icon: Icons.gps_fixed_rounded,
                  color: const Color(0xFF0EA5E9)),
            ],
          ),
          const SizedBox(height: 20),

          // ── Weekly progress bar chart ─────────────────────
          if (stats.weeklyProgress.isNotEmpty) ...[
            const _SectionHeader(title: 'Weekly Progress'),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                  color: context.cardBg,
                  borderRadius: BorderRadius.circular(14),
                  border: isDark ? Border.all(color: context.borderCol) : null,
                  boxShadow: [
                    BoxShadow(
                        color: Colors.black.withValues(alpha: isDark ? 0.3 : 0.04),
                        blurRadius: 6)
                  ]),
              child: _WeeklyChart(data: stats.weeklyProgress),
            ),
            const SizedBox(height: 20),
          ],

          // ── Subject performance ───────────────────────────
          if (stats.subjectStats.isNotEmpty) ...[
            const _SectionHeader(title: 'Subject Performance'),
            const SizedBox(height: 10),
            ...stats.subjectStats.map((s) => _SubjectRow(stat: s)),
            const SizedBox(height: 20),
          ],

          // ── Strong topics ────────────────────────────────
          if (stats.strongTopics.isNotEmpty) ...[
            const _SectionHeader(title: '💪 Strong Topics'),
            const SizedBox(height: 10),
            _TopicCloud(topics: stats.strongTopics, color: AppColors.accentGreen),
            const SizedBox(height: 20),
          ],

          // ── Weak topics ───────────────────────────────────
          if (stats.weakTopics.isNotEmpty) ...[
            const _SectionHeader(title: '⚠️ Topics to Improve'),
            const SizedBox(height: 10),
            _TopicCloud(topics: stats.weakTopics, color: const Color(0xFFEF4444)),
            const SizedBox(height: 20),
          ],

          // ── Score range ───────────────────────────────────
          const _SectionHeader(title: 'Score Range'),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
                color: context.cardBg,
                borderRadius: BorderRadius.circular(14),
                border: isDark ? Border.all(color: context.borderCol) : null,
                boxShadow: [
                  BoxShadow(
                      color: Colors.black.withValues(alpha: isDark ? 0.3 : 0.04),
                      blurRadius: 6)
                ]),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _RangeStat(
                    label: 'Highest',
                    value: '${stats.highestScore}%',
                    color: AppColors.accentGreen),
                Container(
                    width: 1, height: 40, color: context.divColor),
                _RangeStat(
                    label: 'Average',
                    value: '${stats.avgScore}%',
                    color: isDark ? const Color(0xFF9B8DF7) : AppColors.primary),
                Container(
                    width: 1, height: 40, color: context.divColor),
                _RangeStat(
                    label: 'Lowest',
                    value: '${stats.lowestScore}%',
                    color: const Color(0xFFEF4444)),
              ],
            ),
          ),
          const SizedBox(height: 40),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  const _SectionHeader({required this.title});

  @override
  Widget build(BuildContext context) => Text(title,
      style: GoogleFonts.outfit(
          fontSize: 15,
          fontWeight: FontWeight.w700,
          color: context.textPri));
}

class _OverviewCard extends StatelessWidget {
  final String label, value;
  final IconData icon;
  final Color color;
  const _OverviewCard(
      {required this.label,
      required this.value,
      required this.icon,
      required this.color});

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDark;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
          color: context.cardBg,
          borderRadius: BorderRadius.circular(14),
          border: isDark ? Border.all(color: context.borderCol) : null,
          boxShadow: [
            BoxShadow(
                color: Colors.black.withValues(alpha: isDark ? 0.3 : 0.04), blurRadius: 6)
          ]),
      child: Row(children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
              color: color.withValues(alpha: isDark ? 0.2 : 0.1),
              borderRadius: BorderRadius.circular(8)),
          child: Icon(icon, color: color, size: 18),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(value,
                    style: GoogleFonts.outfit(
                        fontSize: 18,
                        fontWeight: FontWeight.w900,
                        color: color)),
              ),
              Text(label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.outfit(
                      fontSize: 10, color: context.textSec)),
            ],
          ),
        ),
      ]),
    );
  }
}

// ── Weekly bar chart ──────────────────────────────────────────────────────────
class _WeeklyChart extends StatelessWidget {
  final List<WeeklyProgress> data;
  const _WeeklyChart({required this.data});

  @override
  Widget build(BuildContext context) {
    final last8 = data.length > 8 ? data.sublist(data.length - 8) : data;
    final maxScore =
        last8.fold<int>(0, (m, w) => w.avgScore > m ? w.avgScore : m);
    final scale = maxScore > 0 ? maxScore.toDouble() : 100.0;
    final isDark = context.isDark;

    return Column(
      children: [
        SizedBox(
          height: 100,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: last8.map((w) {
              final h = w.count > 0 ? (w.avgScore / scale) * 80 : 4.0;
              final clr = w.avgScore >= 70
                  ? AppColors.accentGreen
                  : w.avgScore >= 50
                      ? (isDark ? const Color(0xFF9B8DF7) : AppColors.primary)
                      : const Color(0xFFEF4444);
              return Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    if (w.count > 0)
                      Text('${w.avgScore}',
                          style: GoogleFonts.outfit(
                              fontSize: 8,
                              fontWeight: FontWeight.w700,
                              color: context.textSec)),
                    const SizedBox(height: 2),
                    Container(
                      height: h.clamp(4.0, 80.0),
                      margin: const EdgeInsets.symmetric(horizontal: 2),
                      decoration: BoxDecoration(
                        color: w.count > 0 ? clr : context.surfaceBg,
                        borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(4)),
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: 6),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: last8
              .map((w) => Expanded(
                    child: Text(w.week,
                        textAlign: TextAlign.center,
                        style: GoogleFonts.outfit(
                            fontSize: 9,
                            color: context.textSec)),
                  ))
              .toList(),
        ),
      ],
    );
  }
}

class _SubjectRow extends StatelessWidget {
  final SubjectStat stat;
  const _SubjectRow({required this.stat});

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDark;
    final clr = stat.avgScore >= 70
        ? AppColors.accentGreen
        : stat.avgScore >= 50
            ? (isDark ? const Color(0xFF9B8DF7) : AppColors.primary)
            : const Color(0xFFEF4444);
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
          color: context.cardBg,
          borderRadius: BorderRadius.circular(12),
          border: isDark ? Border.all(color: context.borderCol) : null,
          boxShadow: [
            BoxShadow(
                color: Colors.black.withValues(alpha: isDark ? 0.3 : 0.04), blurRadius: 6)
          ]),
      child: Column(children: [
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Expanded(
            child: Text(stat.subject,
                style: GoogleFonts.outfit(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: context.textPri)),
          ),
          Text('${stat.count} test${stat.count != 1 ? 's' : ''}',
              style: GoogleFonts.outfit(
                  fontSize: 11, color: context.textSec)),
          const SizedBox(width: 12),
          Text('${stat.avgScore}%',
              style: GoogleFonts.outfit(
                  fontWeight: FontWeight.w800, fontSize: 14, color: clr)),
        ]),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: stat.avgScore / 100,
            backgroundColor: clr.withValues(alpha: isDark ? 0.2 : 0.1),
            valueColor: AlwaysStoppedAnimation(clr),
            minHeight: 6,
          ),
        ),
        const SizedBox(height: 2),
        Align(
          alignment: Alignment.centerRight,
          child: Text('Best: ${stat.bestScore}%',
              style: GoogleFonts.outfit(
                  fontSize: 10, color: context.textSec)),
        ),
      ]),
    );
  }
}

class _TopicCloud extends StatelessWidget {
  final List<String> topics;
  final Color color;
  const _TopicCloud({required this.topics, required this.color});

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDark;
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: topics
          .map((t) => Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: isDark ? 0.18 : 0.1),
                  borderRadius: BorderRadius.circular(20),
                  border:
                      Border.all(color: color.withValues(alpha: isDark ? 0.4 : 0.3)),
                ),
                child: Text(t,
                    style: GoogleFonts.outfit(
                        fontSize: 12,
                        color: color,
                        fontWeight: FontWeight.w600)),
              ))
          .toList(),
    );
  }
}

class _RangeStat extends StatelessWidget {
  final String label, value;
  final Color color;
  const _RangeStat(
      {required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) => Column(children: [
        Text(value,
            style: GoogleFonts.outfit(
                fontSize: 22, fontWeight: FontWeight.w900, color: color)),
        Text(label,
            style: GoogleFonts.outfit(
                fontSize: 11, color: context.textSec)),
      ]);
}
