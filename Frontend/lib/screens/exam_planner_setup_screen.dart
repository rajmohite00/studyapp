import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../app_theme.dart';
import '../providers/exam_plan_provider.dart';
import '../widgets/loading_overlay.dart';

// Common subjects list
const _kSubjects = [
  'Mathematics', 'Physics', 'Chemistry', 'Biology',
  'Computer Science', 'Economics', 'History', 'Geography',
  'English', 'Data Structures', 'Algorithms', 'Database Management',
  'Operating Systems', 'Organic Chemistry', 'Mechanics', 'Thermodynamics',
  'Calculus', 'Linear Algebra', 'Probability', 'Genetics',
];

class ExamPlannerSetupScreen extends ConsumerStatefulWidget {
  const ExamPlannerSetupScreen({super.key});
  @override
  ConsumerState<ExamPlannerSetupScreen> createState() => _SetupState();
}

class _SetupState extends ConsumerState<ExamPlannerSetupScreen> {
  final Set<String> _selected = {};
  final _customCtrl = TextEditingController();
  DateTime? _examDate;
  double _dailyHours = 4;
  int _step = 0; // 0 = subjects, 1 = date+hours
  bool _loading = false;

  @override
  void dispose() {
    _customCtrl.dispose();
    super.dispose();
  }

  void _addCustom() {
    final val = _customCtrl.text.trim();
    if (val.isEmpty) return;
    setState(() {
      _selected.add(val);
      _customCtrl.clear();
    });
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now().add(const Duration(days: 7)),
      firstDate: DateTime.now().add(const Duration(days: 1)),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      builder: (ctx, child) => Theme(
        data: Theme.of(ctx).copyWith(
          colorScheme: const ColorScheme.light(primary: AppColors.primary),
        ),
        child: child!,
      ),
    );
    if (picked != null) setState(() => _examDate = picked);
  }

  Future<void> _create() async {
    if (_selected.isEmpty || _examDate == null) return;
    setState(() => _loading = true);
    final err = await ref.read(examPlanNotifierProvider.notifier).createPlan(
      subjects: _selected.toList(),
      examDate: _examDate!,
      dailyStudyHours: _dailyHours,
    );
    setState(() => _loading = false);
    if (!mounted) return;
    if (err == null) {
      context.go('/exam-planner');
    } else {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('Error: $err'),
        backgroundColor: const Color(0xFFEF4444),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ));
    }
  }

  @override
  Widget build(BuildContext context) {
    return LoadingOverlay(
      isLoading: _loading,
      child: Scaffold(
        backgroundColor: context.bg,
      appBar: AppBar(
        title: Text(_step == 0 ? 'Select Subjects' : 'Exam Details',
            style: GoogleFonts.outfit(fontWeight: FontWeight.w700, color: context.textPri)),
        backgroundColor: context.surfaceBg,
        elevation: 0,
        shadowColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        leading: _step == 1
            ? IconButton(icon: Icon(Icons.arrow_back_rounded, color: context.textPri), onPressed: () => setState(() => _step = 0))
            : null,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Divider(height: 1, color: context.divColor),
        ),
      ),
      body: Column(
        children: [
          // Step indicator
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
            child: Row(children: [
              _StepDot(active: _step == 0, done: _step > 0, label: '1'),
              Expanded(child: Container(height: 2, color: _step > 0 ? AppColors.primary : context.divColor)),
              _StepDot(active: _step == 1, done: false, label: '2'),
            ]),
          ),
          Expanded(
            child: _step == 0 ? _SubjectStep(
              selected: _selected,
              customCtrl: _customCtrl,
              onToggle: (s) => setState(() => _selected.contains(s) ? _selected.remove(s) : _selected.add(s)),
              onAddCustom: _addCustom,
            ) : _DateStep(
              examDate: _examDate,
              dailyHours: _dailyHours,
              onPickDate: _pickDate,
              onHoursChanged: (v) => setState(() => _dailyHours = v),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _loading ? null : () {
                  if (_step == 0) {
                    if (_selected.isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                        content: const Text('Please select at least one subject.'),
                        behavior: SnackBarBehavior.floating,
                        backgroundColor: const Color(0xFFEF4444),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ));
                      return;
                    }
                    setState(() => _step = 1);
                  } else {
                    if (_examDate == null) {
                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                        content: const Text('Please pick your exam date.'),
                        behavior: SnackBarBehavior.floating,
                        backgroundColor: const Color(0xFFEF4444),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ));
                      return;
                    }
                    _create();
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  minimumSize: const Size(double.infinity, 56),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
                child: _loading
                    ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white))
                    : Text(_step == 0 ? 'Next  →' : 'Generate AI Plan ✨',
                        style: GoogleFonts.outfit(fontSize: 16, fontWeight: FontWeight.w700, color: Colors.white)),
              ),
            ),
          ),
        ],
      ),
    ));
  }
}

class _StepDot extends StatelessWidget {
  final bool active, done;
  final String label;
  const _StepDot({required this.active, required this.done, required this.label});

  @override
  Widget build(BuildContext context) {
    final color = (active || done) ? AppColors.primary : context.divColor;
    return Container(
      width: 32, height: 32,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      alignment: Alignment.center,
      child: done
          ? const Icon(Icons.check, color: Colors.white, size: 16)
          : Text(label, style: TextStyle(color: (active || done) ? Colors.white : context.textSec, fontWeight: FontWeight.bold)),
    );
  }
}

// ── Step 1: Subject Selection ────────────────────────────────────────────────
class _SubjectStep extends StatelessWidget {
  final Set<String> selected;
  final TextEditingController customCtrl;
  final void Function(String) onToggle;
  final VoidCallback onAddCustom;

  const _SubjectStep({
    required this.selected,
    required this.customCtrl,
    required this.onToggle,
    required this.onAddCustom,
  });

  @override
  Widget build(BuildContext context) {
    final allSubjects = {..._kSubjects, ...selected}.toList();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Choose your exam subjects', style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.bold, color: context.textPri)),
          const SizedBox(height: 4),
          Text('${selected.length} selected', style: GoogleFonts.outfit(color: context.textSec, fontSize: 13)),
          const SizedBox(height: 16),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: allSubjects.map((s) {
              final isSel = selected.contains(s);
              return GestureDetector(
                onTap: () => onToggle(s),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  decoration: BoxDecoration(
                    color: isSel ? AppColors.primary : context.cardBg,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: isSel ? AppColors.primary : context.borderCol),
                  ),
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    if (isSel) const Icon(Icons.check, size: 14, color: Colors.white),
                    if (isSel) const SizedBox(width: 4),
                    Text(s, style: GoogleFonts.outfit(
                      fontSize: 13, fontWeight: FontWeight.w500,
                      color: isSel ? Colors.white : context.textPri,
                    )),
                  ]),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 24),
          Text('Add custom subject', style: GoogleFonts.outfit(fontWeight: FontWeight.w600, color: context.textPri)),
          const SizedBox(height: 8),
          Row(children: [
            Expanded(
              child: TextField(
                controller: customCtrl,
                style: GoogleFonts.outfit(fontSize: 14, color: context.textPri),
                decoration: InputDecoration(
                  hintText: 'e.g. Fluid Mechanics',
                  hintStyle: GoogleFonts.outfit(color: context.textLt, fontSize: 13),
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
                ),
                onSubmitted: (_) => onAddCustom(),
              ),
            ),
            const SizedBox(width: 10),
            ElevatedButton(
              onPressed: onAddCustom,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                minimumSize: const Size(56, 56),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              ),
              child: const Icon(Icons.add, color: Colors.white),
            ),
          ]),
        ],
      ),
    );
  }
}

// ── Step 2: Exam Date + Daily Hours ──────────────────────────────────────────
class _DateStep extends StatelessWidget {
  final DateTime? examDate;
  final double dailyHours;
  final VoidCallback onPickDate;
  final void Function(double) onHoursChanged;

  const _DateStep({
    required this.examDate,
    required this.dailyHours,
    required this.onPickDate,
    required this.onHoursChanged,
  });

  @override
  Widget build(BuildContext context) {
    final daysLeft = examDate?.difference(DateTime.now()).inDays;
    final isDark = context.isDark;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Set your exam date', style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.bold, color: context.textPri)),
          const SizedBox(height: 20),
          GestureDetector(
            onTap: onPickDate,
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: context.cardBg,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: examDate != null ? AppColors.primary : context.borderCol, width: examDate != null ? 2 : 1),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: isDark ? 0.3 : 0.04),
                    blurRadius: 6,
                  )
                ],
              ),
              child: Row(children: [
                Icon(Icons.calendar_today_rounded,
                    color: examDate != null ? (isDark ? const Color(0xFF9B8DF7) : AppColors.primary) : context.textSec),
                const SizedBox(width: 16),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(
                    examDate != null ? _fmtDate(examDate!) : 'Tap to pick date',
                    style: GoogleFonts.outfit(
                      fontSize: 16, fontWeight: FontWeight.w600,
                      color: examDate != null ? context.textPri : context.textSec,
                    ),
                  ),
                  if (daysLeft != null) ...[
                    const SizedBox(height: 4),
                    Text('$daysLeft days remaining', style: GoogleFonts.outfit(color: isDark ? const Color(0xFF9B8DF7) : AppColors.primary, fontSize: 13, fontWeight: FontWeight.w500)),
                  ],
                ])),
                Icon(Icons.chevron_right, color: context.textSec),
              ]),
            ),
          ),
          const SizedBox(height: 32),
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Text('Daily study hours', style: GoogleFonts.outfit(fontSize: 16, fontWeight: FontWeight.bold, color: context.textPri)),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              decoration: BoxDecoration(
                color: isDark ? AppColors.primary.withValues(alpha: 0.22) : AppColors.primary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text('${dailyHours.toInt()}h/day', style: GoogleFonts.outfit(color: isDark ? const Color(0xFF9B8DF7) : AppColors.primary, fontWeight: FontWeight.bold)),
            ),
          ]),
          const SizedBox(height: 8),
          SliderTheme(
            data: SliderThemeData(
              activeTrackColor: AppColors.primary,
              inactiveTrackColor: AppColors.primary.withValues(alpha: isDark ? 0.25 : 0.12),
              thumbColor: AppColors.primary,
              overlayColor: AppColors.primary.withValues(alpha: 0.1),
              trackHeight: 4,
            ),
            child: Slider(
              value: dailyHours,
              min: 1, max: 10, divisions: 9,
              label: '${dailyHours.toInt()} hours',
              onChanged: onHoursChanged,
            ),
          ),
          const SizedBox(height: 8),
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Text('1h (Light)', style: GoogleFonts.outfit(fontSize: 11, color: context.textSec)),
            Text('5h (Moderate)', style: GoogleFonts.outfit(fontSize: 11, color: context.textSec)),
            Text('10h (Intense)', style: GoogleFonts.outfit(fontSize: 11, color: context.textSec)),
          ]),
          if (examDate != null) ...[
            const SizedBox(height: 32),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: isDark ? AppColors.primary.withValues(alpha: 0.18) : AppColors.primary.withValues(alpha: 0.05),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.primary.withValues(alpha: isDark ? 0.35 : 0.2)),
              ),
              child: Column(children: [
                Row(children: [
                  Icon(Icons.auto_awesome, color: isDark ? const Color(0xFF9B8DF7) : AppColors.primary, size: 18),
                  const SizedBox(width: 8),
                  Text('Plan Summary', style: GoogleFonts.outfit(fontWeight: FontWeight.bold, color: isDark ? const Color(0xFF9B8DF7) : AppColors.primary)),
                ]),
                const SizedBox(height: 12),
                _SummaryRow(label: 'Exam in', value: '$daysLeft days'),
                _SummaryRow(label: 'Daily study', value: '${dailyHours.toInt()} hours'),
                _SummaryRow(label: 'Total study hours', value: '${(daysLeft! * dailyHours).toInt()} hours'),
                _SummaryRow(label: 'Revision days', value: '~${(daysLeft * 0.15).ceil()} days'),
              ]),
            ),
          ],
        ],
      ),
    );
  }

  String _fmtDate(DateTime d) {
    const months = ['Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'];
    const weekdays = ['Mon','Tue','Wed','Thu','Fri','Sat','Sun'];
    return '${weekdays[d.weekday - 1]}, ${d.day} ${months[d.month - 1]} ${d.year}';
  }
}

class _SummaryRow extends StatelessWidget {
  final String label, value;
  const _SummaryRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
      Text(label, style: GoogleFonts.outfit(color: context.textSec, fontSize: 13)),
      Text(value, style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 13, color: context.textPri)),
    ]),
  );
}
