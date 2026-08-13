import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../providers/test_provider.dart';
import '../models/test_model.dart';
import '../widgets/shimmer_box.dart';
import '../widgets/animations.dart';
import '../app_theme.dart';

class TestHistoryScreen extends ConsumerStatefulWidget {
  const TestHistoryScreen({super.key});

  @override
  ConsumerState<TestHistoryScreen> createState() =>
      _TestHistoryScreenState();
}

class _TestHistoryScreenState extends ConsumerState<TestHistoryScreen> {
  String _searchQuery = '';
  String? _filterDifficulty;

  @override
  Widget build(BuildContext context) {
    final historyAsync = ref.watch(testHistoryProvider);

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
        title: Text('Test History',
            style: GoogleFonts.outfit(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: context.textPri)),
        actions: [
          IconButton(
            icon: Icon(Icons.bar_chart_rounded,
                color: context.textSec),
            onPressed: () => context.push('/tests/analytics'),
          ),
        ],
        bottom: PreferredSize(preferredSize: const Size.fromHeight(1),
            child: Divider(height: 1, color: context.divColor)),
      ),
      body: Column(
        children: [
          // ── Search + Filter ──────────────────────────────
          Container(
            color: context.surfaceBg,
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            child: Column(children: [
              TextField(
                onChanged: (v) =>
                    setState(() => _searchQuery = v.toLowerCase()),
                style: GoogleFonts.outfit(fontSize: 14, color: context.textPri),
                decoration: InputDecoration(
                  hintText: 'Search by subject...',
                  hintStyle: GoogleFonts.outfit(color: context.textLt, fontSize: 13),
                  prefixIcon: Icon(Icons.search_rounded,
                      color: context.textLt, size: 18),
                  filled: true,
                  fillColor: context.cardBg,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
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
                    borderSide: const BorderSide(color: AppColors.primary),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _FilterChip(
                        label: 'All',
                        selected: _filterDifficulty == null,
                        onTap: () =>
                            setState(() => _filterDifficulty = null)),
                    const SizedBox(width: 6),
                    _FilterChip(
                        label: 'Easy',
                        selected: _filterDifficulty == 'easy',
                        color: AppColors.accentGreen,
                        onTap: () =>
                            setState(() => _filterDifficulty = 'easy')),
                    const SizedBox(width: 6),
                    _FilterChip(
                        label: 'Medium',
                        selected: _filterDifficulty == 'medium',
                        color: AppColors.accentOrange,
                        onTap: () =>
                            setState(() => _filterDifficulty = 'medium')),
                    const SizedBox(width: 6),
                    _FilterChip(
                        label: 'Hard',
                        selected: _filterDifficulty == 'hard',
                        color: const Color(0xFFEF4444),
                        onTap: () =>
                            setState(() => _filterDifficulty = 'hard')),
                    const SizedBox(width: 6),
                    _FilterChip(
                        label: 'Mixed',
                        selected: _filterDifficulty == 'mixed',
                        onTap: () =>
                            setState(() => _filterDifficulty = 'mixed')),
                  ],
                ),
              ),
            ]),
          ),
          Divider(height: 1, color: context.divColor),

          // ── List ─────────────────────────────────────────
          Expanded(
            child: historyAsync.when(
              loading: () => ListView(
                padding: const EdgeInsets.all(16),
                children: const [
                  ShimmerCard(height: 72),
                  ShimmerCard(height: 72),
                  ShimmerCard(height: 72),
                  ShimmerCard(height: 72),
                  ShimmerCard(height: 72),
                ],
              ),
              error: (e, _) => Center(
                  child: Text('Error: $e',
                      style: GoogleFonts.outfit(
                          color: context.textSec))),
              data: (tests) {
                var filtered = tests.where((t) {
                  final matchSearch = _searchQuery.isEmpty ||
                      t.subject.toLowerCase().contains(_searchQuery);
                  final matchDiff = _filterDifficulty == null ||
                      t.difficulty == _filterDifficulty;
                  return matchSearch && matchDiff;
                }).toList();

                if (filtered.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.history_rounded,
                            size: 48, color: context.textLt),
                        const SizedBox(height: 12),
                        Text('No tests found',
                            style: GoogleFonts.outfit(
                                color: context.textSec,
                                fontSize: 15,
                                fontWeight: FontWeight.w600)),
                      ],
                    ),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: filtered.length,
                  itemBuilder: (ctx, i) => FadeSlideIn(
                    delay: Duration(milliseconds: (30 * i).clamp(0, 180)),
                    duration: const Duration(milliseconds: 220),
                    child: _HistoryItem(
                      test: filtered[i],
                      onTap: () =>
                          context.push('/tests/report/${filtered[i].id}'),
                      onDelete: () async {
                        await ref
                            .read(testServiceProvider)
                            .deleteTest(filtered[i].id);
                        ref.invalidate(testHistoryProvider);
                      },
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final Color? color;
  final VoidCallback onTap;
  const _FilterChip(
      {required this.label,
      required this.selected,
      this.color,
      required this.onTap});

  @override
  Widget build(BuildContext context) {
    final c = color ?? AppColors.primary;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: selected ? c : context.cardBg,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
              color: selected ? c : context.borderCol),
        ),
        child: Text(label,
            style: GoogleFonts.outfit(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: selected ? Colors.white : context.textSec)),
      ),
    );
  }
}

class _HistoryItem extends StatelessWidget {
  final TestModel test;
  final VoidCallback onTap;
  final VoidCallback onDelete;
  const _HistoryItem(
      {required this.test,
      required this.onTap,
      required this.onDelete});

  @override
  Widget build(BuildContext context) {
    final clr = test.percentage >= 70
        ? AppColors.accentGreen
        : test.percentage >= 50
            ? AppColors.accentOrange
            : const Color(0xFFEF4444);
    final isDark = context.isDark;

    return Dismissible(
      key: Key(test.id),
      direction: DismissDirection.endToStart,
      background: Container(
        margin: const EdgeInsets.only(bottom: 10),
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        decoration: BoxDecoration(
            color: const Color(0xFFEF4444),
            borderRadius: BorderRadius.circular(14)),
        child:
            const Icon(Icons.delete_outline_rounded, color: Colors.white),
      ),
      confirmDismiss: (_) async {
        return await showDialog<bool>(
              context: context,
              builder: (_) => AlertDialog(
                backgroundColor: context.cardBg,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14)),
                title: Text('Delete Test?',
                    style: GoogleFonts.outfit(fontWeight: FontWeight.w700, color: context.textPri)),
                content: Text(
                    'This will permanently delete this test record.',
                    style: GoogleFonts.outfit(color: context.textSec)),
                actions: [
                  TextButton(
                      onPressed: () => Navigator.pop(context, false),
                      child: Text('Cancel', style: GoogleFonts.outfit(color: context.textPri))),
                  ElevatedButton(
                      style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFEF4444),
                          minimumSize: Size.zero,
                          padding: const EdgeInsets.symmetric(
                              horizontal: 18, vertical: 8)),
                      onPressed: () => Navigator.pop(context, true),
                      child: Text('Delete', style: GoogleFonts.outfit(color: Colors.white))),
                ],
              ),
            ) ??
            false;
      },
      onDismissed: (_) => onDelete(),
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: context.cardBg,
            borderRadius: BorderRadius.circular(14),
            border: isDark ? Border.all(color: context.borderCol) : null,
            boxShadow: [
              BoxShadow(
                  color: Colors.black.withValues(alpha: isDark ? 0.3 : 0.04),
                  blurRadius: 6,
                  offset: const Offset(0, 2))
            ],
          ),
          child: Row(children: [
            Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                color: clr.withValues(alpha: isDark ? 0.2 : 0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Center(
                child: Text(test.grade,
                    style: GoogleFonts.outfit(
                        fontWeight: FontWeight.w900,
                        fontSize: 18,
                        color: clr)),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(test.subject,
                      style: GoogleFonts.outfit(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: context.textPri)),
                  const SizedBox(height: 2),
                  Text(
                    '${_capitalize(test.difficulty)} · ${test.questionCount} Qs · ${_fmtDate(test.submittedAt)}',
                    style: GoogleFonts.outfit(
                        fontSize: 11, color: context.textSec),
                  ),
                  const SizedBox(height: 4),
                  Row(children: [
                    Text('${test.correct}/${test.totalQuestions}',
                        style: GoogleFonts.outfit(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: clr)),
                    const SizedBox(width: 8),
                    Container(
                        width: 1,
                        height: 10,
                        color: context.divColor),
                    const SizedBox(width: 8),
                    Text(test.passed ? 'Passed' : 'Failed',
                        style: GoogleFonts.outfit(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: test.passed
                                ? AppColors.accentGreen
                                : const Color(0xFFEF4444))),
                  ]),
                ],
              ),
            ),
            Text('${test.percentage}%',
                style: GoogleFonts.outfit(
                    fontWeight: FontWeight.w800,
                    fontSize: 16,
                    color: clr)),
          ]),
        ),
      ),
    );
  }

  String _capitalize(String s) =>
      s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);

  String _fmtDate(DateTime? d) {
    if (d == null) return '';
    const m = ['Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'];
    return '${d.day} ${m[d.month - 1]} ${d.year}';
  }
}
