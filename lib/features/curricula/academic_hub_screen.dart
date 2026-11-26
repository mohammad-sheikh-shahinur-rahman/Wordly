import '../../shared/widgets/liquid_glass.dart';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../app/theme/app_colors.dart';
import '../../core/database/database_helper.dart';
import '../../core/providers/learning_mode_provider.dart';
import '../../shared/widgets/learning_mode_selector.dart';

class AcademicHubScreen extends ConsumerStatefulWidget {
  const AcademicHubScreen({super.key});

  @override
  ConsumerState<AcademicHubScreen> createState() => _AcademicHubScreenState();
}

class _AcademicHubScreenState extends ConsumerState<AcademicHubScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  bool _isLoading = true;
  Map<String, dynamic> _pathwaysData = {};
  List<dynamic> _examPrepList = [];
  Map<String, bool> _checklistState = {};

  // O/A Level Dashboard Filters
  String _selectedTier = 'oLevel'; // 'oLevel' or 'aLevel'
  int _selectedBoardIdx = 0;
  int _selectedSyllabusIdx = 0;
  String _selectedSession = 'May/June 2026';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _loadData();
  }

  Future<void> _loadData() async {
    final pathways = await DatabaseHelper.instance.loadAcademicPathways();
    final exams = await DatabaseHelper.instance.loadExamPrep();
    final checklist = await DatabaseHelper.instance.getSyllabusChecklist();

    if (mounted) {
      setState(() {
        _pathwaysData = pathways;
        _examPrepList = exams;
        _checklistState = checklist;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final learningMode = ref.watch(learningModeProvider);
    final showBn = learningMode != LearningMode.immersion;

    return GlassScaffold(
      appBar: GlassAppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              learningMode == LearningMode.bengaliGuided
                  ? 'একাডেমিক হাব'
                  : 'Academic Hub',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold, fontSize: 15),
            ),
            Text(
              'O/A Level • Edexcel • IELTS',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.inter(fontSize: 10, color: AppColors.electricBlue),
            ),
          ],
        ),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 8),
            child: SizedBox(
              width: 150,
              child: LearningModeSelector(isCompact: true),
            ),
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          indicatorColor: AppColors.electricBlue,
          labelColor: AppColors.electricBlue,
          unselectedLabelColor: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
          labelStyle: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold, fontSize: 13),
          tabs: [
            Tab(icon: const Icon(Icons.dashboard_customize_rounded), text: showBn ? 'O & A Level ড্যাশবোর্ড' : 'O & A Level Dashboards'),
            Tab(icon: const Icon(Icons.account_balance_rounded), text: showBn ? 'আন্তর্জাতিক কারিকুলাম' : 'International Curricula'),
            Tab(icon: const Icon(Icons.timer_rounded), text: showBn ? 'এক্সাম প্রেপ ও মক টেস্ট' : 'Exam Prep & Mock Tests'),
          ],
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : TabBarView(
              controller: _tabController,
              children: [
                _buildOALevelDashboard(isDark, showBn, learningMode),
                _buildCurriculaPathways(isDark, showBn),
                _buildExamPrepTab(isDark, showBn, learningMode),
              ],
            ),
    );
  }

  Widget _buildOALevelDashboard(bool isDark, bool showBn, LearningMode mode) {
    final oaMap = _pathwaysData['oaLevelDashboards'] as Map<String, dynamic>? ?? {};
    final tierData = oaMap[_selectedTier] as Map<String, dynamic>? ?? {};
    final boards = (tierData['boards'] as List<dynamic>?) ?? [];
    if (boards.isEmpty) return const Center(child: Text('No board data available'));

    final safeBoardIdx = _selectedBoardIdx.clamp(0, boards.length - 1);
    final activeBoard = boards[safeBoardIdx] as Map<String, dynamic>;
    final syllabuses = (activeBoard['syllabuses'] as List<dynamic>?) ?? [];
    final safeSyllabusIdx = _selectedSyllabusIdx.clamp(0, syllabuses.length - 1);
    final activeSyllabus = syllabuses[safeSyllabusIdx] as Map<String, dynamic>;
    final chapters = (activeSyllabus['chapters'] as List<dynamic>?) ?? [];
    final sessions = (activeSyllabus['sessions'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? ['May/June 2026'];

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // O Level vs A Level Switcher
        Row(
          children: [
            Expanded(
              child: ChoiceChip(
                showCheckmark: false,
                label: const Center(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      'O Level & IGCSE',
                      maxLines: 1,
                    ),
                  ),
                ),
                selected: _selectedTier == 'oLevel',
                selectedColor: AppColors.electricBlue,
                labelStyle: TextStyle(
                  color: _selectedTier == 'oLevel' ? Colors.white : null,
                  fontWeight: FontWeight.bold,
                ),
                onSelected: (_) {
                  setState(() {
                    _selectedTier = 'oLevel';
                    _selectedBoardIdx = 0;
                    _selectedSyllabusIdx = 0;
                  });
                },
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: ChoiceChip(
                showCheckmark: false,
                label: const Center(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      'AS & A Level',
                      maxLines: 1,
                    ),
                  ),
                ),
                selected: _selectedTier == 'aLevel',
                selectedColor: AppColors.softViolet,
                labelStyle: TextStyle(
                  color: _selectedTier == 'aLevel' ? Colors.white : null,
                  fontWeight: FontWeight.bold,
                ),
                onSelected: (_) {
                  setState(() {
                    _selectedTier = 'aLevel';
                    _selectedBoardIdx = 0;
                    _selectedSyllabusIdx = 0;
                  });
                },
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),

        // Board, Syllabus & Session Selector Card
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  showBn
                      ? '${tierData['levelTitle']} (${tierData['levelTitleBn']})'
                      : '${tierData['levelTitle']}',
                  style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold, fontSize: 16, color: AppColors.electricBlue),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<int>(
                  value: safeBoardIdx,
                  isExpanded: true,
                  decoration: const InputDecoration(
                    labelText: 'Examination Board',
                    border: OutlineInputBorder(),
                    isDense: true,
                  ),
                  items: List.generate(boards.length, (i) {
                    return DropdownMenuItem(
                      value: i,
                      child: Text(
                        boards[i]['boardName'].toString(),
                        overflow: TextOverflow.ellipsis,
                        maxLines: 1,
                      ),
                    );
                  }),
                  selectedItemBuilder: (context) {
                    return boards.map((b) {
                      return Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          b['boardName'].toString(),
                          overflow: TextOverflow.ellipsis,
                          maxLines: 1,
                          softWrap: false,
                        ),
                      );
                    }).toList();
                  },
                  onChanged: (val) {
                    if (val != null) {
                      setState(() {
                        _selectedBoardIdx = val;
                        _selectedSyllabusIdx = 0;
                      });
                    }
                  },
                ),
                const SizedBox(height: 12),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final isNarrow = constraints.maxWidth < 600;
                    final syllabusDropdown = DropdownButtonFormField<int>(
                      value: safeSyllabusIdx,
                      isExpanded: true,
                      decoration: const InputDecoration(
                        labelText: 'Subject & Syllabus Code',
                        border: OutlineInputBorder(),
                        isDense: true,
                      ),
                      items: List.generate(syllabuses.length, (i) {
                        return DropdownMenuItem(
                          value: i,
                          child: Text(
                            syllabuses[i]['subjectName'].toString(),
                            overflow: TextOverflow.ellipsis,
                            maxLines: 1,
                          ),
                        );
                      }),
                      selectedItemBuilder: (context) {
                        return syllabuses.map((s) {
                          return Align(
                            alignment: Alignment.centerLeft,
                            child: Text(
                              s['subjectName'].toString(),
                              overflow: TextOverflow.ellipsis,
                              maxLines: 1,
                              softWrap: false,
                            ),
                          );
                        }).toList();
                      },
                      onChanged: (val) {
                        if (val != null) setState(() => _selectedSyllabusIdx = val);
                      },
                    );

                    final sessionDropdown = DropdownButtonFormField<String>(
                      value: sessions.contains(_selectedSession) ? _selectedSession : sessions.first,
                      isExpanded: true,
                      decoration: const InputDecoration(
                        labelText: 'Exam Session',
                        border: OutlineInputBorder(),
                        isDense: true,
                      ),
                      items: sessions
                          .map((s) => DropdownMenuItem(
                                value: s,
                                child: Text(s, overflow: TextOverflow.ellipsis, maxLines: 1),
                              ))
                          .toList(),
                      selectedItemBuilder: (context) {
                        return sessions.map((s) {
                          return Align(
                            alignment: Alignment.centerLeft,
                            child: Text(
                              s,
                              overflow: TextOverflow.ellipsis,
                              maxLines: 1,
                              softWrap: false,
                            ),
                          );
                        }).toList();
                      },
                      onChanged: (val) {
                        if (val != null) setState(() => _selectedSession = val);
                      },
                    );

                    if (isNarrow) {
                      return Column(
                        children: [
                          syllabusDropdown,
                          const SizedBox(height: 12),
                          sessionDropdown,
                        ],
                      );
                    }

                    return Row(
                      children: [
                        Expanded(flex: 3, child: syllabusDropdown),
                        const SizedBox(width: 8),
                        Expanded(flex: 2, child: sessionDropdown),
                      ],
                    );
                  },
                ),
                const SizedBox(height: 8),
                Text(
                  'Specification: ${activeSyllabus['syllabusVersion']} • Original Study & Practice Material',
                  style: GoogleFonts.inter(fontSize: 11, color: AppColors.successGreen, fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),

        // Chapters, Syllabus Checklist, Revision Notes & Model Answers
        ...chapters.map((ch) {
          final chapter = ch as Map<String, dynamic>;
          final checklistItems = (chapter['checklistItems'] as List<dynamic>?) ?? [];
          final practiceQ = chapter['practiceQuestion'] as Map<String, dynamic>?;

          return Card(
            margin: const EdgeInsets.only(bottom: 16),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          chapter['title'].toString(),
                          style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold, fontSize: 16),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppColors.electricBlue.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          chapter['weight'].toString(),
                          style: GoogleFonts.inter(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.electricBlue),
                        ),
                      ),
                    ],
                  ),
                  if (showBn && chapter['titleBn'] != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      chapter['titleBn'].toString(),
                      style: GoogleFonts.hindSiliguri(fontSize: 14, color: AppColors.electricBlue, fontWeight: FontWeight.w600),
                    ),
                  ],
                  const Divider(height: 20),
                  Text('Syllabus Checklist & Topic Tracking:', style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold, fontSize: 13)),
                  ...List.generate(checklistItems.length, (idx) {
                    final itemId = '${chapter['id']}_chk_$idx';
                    final isDone = _checklistState[itemId] ?? false;
                    return CheckboxListTile(
                      contentPadding: EdgeInsets.zero,
                      dense: true,
                      value: isDone,
                      activeColor: AppColors.successGreen,
                      title: Text(checklistItems[idx].toString(), style: GoogleFonts.inter(fontSize: 13)),
                      onChanged: (val) async {
                        final nextVal = val ?? false;
                        await DatabaseHelper.instance.toggleSyllabusChecklistItem(itemId, nextVal);
                        setState(() => _checklistState[itemId] = nextVal);
                      },
                    );
                  }),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.electricBlue.withValues(alpha: 0.06),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Revision Notes:', style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold, fontSize: 13, color: AppColors.electricBlue)),
                        const SizedBox(height: 4),
                        Text(chapter['revisionNoteEn'].toString(), style: GoogleFonts.inter(fontSize: 13)),
                        if (showBn && chapter['revisionNoteBn'] != null) ...[
                          const SizedBox(height: 6),
                          Text(chapter['revisionNoteBn'].toString(), style: GoogleFonts.hindSiliguri(fontSize: 13, color: AppColors.successGreen)),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.softViolet.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Model Answer (English) & Construction Guide:', style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold, fontSize: 13, color: AppColors.softViolet)),
                        const SizedBox(height: 4),
                        Text(chapter['modelAnswerEn'].toString(), style: GoogleFonts.inter(fontSize: 13)),
                        if (showBn && chapter['modelAnswerGuidanceBn'] != null) ...[
                          const SizedBox(height: 6),
                          Text(chapter['modelAnswerGuidanceBn'].toString(), style: GoogleFonts.hindSiliguri(fontSize: 13, color: AppColors.electricBlue)),
                        ],
                      ],
                    ),
                  ),
                  if (practiceQ != null) ...[
                    const SizedBox(height: 12),
                    OutlinedButton.icon(
                      icon: const Icon(Icons.quiz_outlined),
                      label: Text(showBn ? 'পাস্ট-পেপার স্টাইল অনুশীলনী সমাধান করুন' : 'Practice Exam-Style Question'),
                      onPressed: () => _showSingleQuestionDialog(context, practiceQ, showBn),
                    ),
                  ],
                ],
              ),
            ),
          );
        }),
      ],
    );
  }

  Widget _buildCurriculaPathways(bool isDark, bool showBn) {
    final pathways = (_pathwaysData['pathways'] as List<dynamic>?) ?? [];
    final meta = _pathwaysData['curriculumMeta'] as Map<String, dynamic>? ?? {};

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          color: AppColors.electricBlue.withValues(alpha: 0.08),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  meta['systemVersion']?.toString() ?? 'Wordly Academic Curriculum',
                  style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold, color: AppColors.electricBlue),
                ),
                const SizedBox(height: 6),
                Text(
                  showBn ? (meta['disclaimerBn']?.toString() ?? '') : (meta['disclaimerEn']?.toString() ?? ''),
                  style: GoogleFonts.hindSiliguri(fontSize: 12),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        ...pathways.map((pw) {
          final p = pw as Map<String, dynamic>;
          final subprograms = (p['subprograms'] as List<dynamic>?) ?? [];
          return Card(
            margin: const EdgeInsets.only(bottom: 16),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    p['category'].toString(),
                    style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.electricBlue),
                  ),
                  Text(
                    p['title'].toString(),
                    style: GoogleFonts.plusJakartaSans(fontSize: 17, fontWeight: FontWeight.bold),
                  ),
                  if (showBn && p['titleBn'] != null)
                    Text(
                      p['titleBn'].toString(),
                      style: GoogleFonts.hindSiliguri(fontSize: 14, color: AppColors.successGreen, fontWeight: FontWeight.w600),
                    ),
                  const Divider(height: 20),
                  ...subprograms.map((sub) {
                    final s = sub as Map<String, dynamic>;
                    final skills = (s['skills'] as List<dynamic>?) ?? [];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(s['name'].toString(), style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold, fontSize: 15)),
                          if (showBn && s['nameBn'] != null)
                            Text(s['nameBn'].toString(), style: GoogleFonts.hindSiliguri(fontSize: 13, color: AppColors.electricBlue)),
                          const SizedBox(height: 4),
                          Text(s['lessonSummaryEn'].toString(), style: GoogleFonts.inter(fontSize: 13)),
                          if (showBn && s['lessonSummaryBn'] != null) ...[
                            const SizedBox(height: 2),
                            Text(s['lessonSummaryBn'].toString(), style: GoogleFonts.hindSiliguri(fontSize: 13)),
                          ],
                          const SizedBox(height: 6),
                          Wrap(
                            spacing: 6,
                            runSpacing: 6,
                            children: skills.map((sk) => Chip(
                              label: Text(sk.toString(), style: const TextStyle(fontSize: 11)),
                              visualDensity: VisualDensity.compact,
                            )).toList(),
                          ),
                        ],
                      ),
                    );
                  }),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }

  Widget _buildExamPrepTab(bool isDark, bool showBn, LearningMode mode) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _examPrepList.length + 1,
      itemBuilder: (context, index) {
        if (index == 0) {
          return Container(
            margin: const EdgeInsets.only(bottom: 16),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: isDark
                    ? [const Color(0xFF1E2640), const Color(0xFF14192A)]
                    : [const Color(0xFFEBF3FF), const Color(0xFFF2F0FF)],
              ),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColors.electricBlue.withValues(alpha: 0.35)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.verified_rounded, color: AppColors.electricBlue, size: 24),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Wordly 1,000+ Mock Test Engine',
                        style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w800, fontSize: 16),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  showBn
                      ? '১,১৫০+ ফুল-লেংথ মক টেস্ট: ও/এ লেভেল, আইইএলটিএস, টোফেল, ব্যাকরণ ও শব্দভাণ্ডার। নেগেটিভ মার্কিং, টাইমার ও পুঙ্খানুপুঙ্খ বাংলা বিশ্লেষণ।'
                      : '1,150+ Planned Unique Mock Tests: Cambridge O/A Level, IELTS, TOEFL, Grammar & Vocabulary with Countdown Timers and AI Diagnostics.',
                  style: GoogleFonts.hindSiliguri(fontSize: 13, height: 1.4),
                ),
                const SizedBox(height: 12),
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.electricBlue,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  ),
                  icon: const Icon(Icons.open_in_new_rounded, size: 18),
                  label: Text(
                    showBn ? '১,০০০+ মক টেস্ট হাবে প্রবেশ করুন' : 'Open 1,000+ Mock Tests Hub',
                    style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold, fontSize: 13),
                  ),
                  onPressed: () => context.push('/mock-tests'),
                ),
              ],
            ),
          );
        }

        final exam = _examPrepList[index - 1] as Map<String, dynamic>;
        final rubric = (exam['rubric'] as List<dynamic>?) ?? [];
        final modelWriting = exam['modelWriting'] as Map<String, dynamic>? ?? {};
        final mockQuestions = (exam['mockQuestions'] as List<dynamic>?) ?? [];

        return Card(
          margin: const EdgeInsets.only(bottom: 16),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        exam['examName'].toString(),
                        style: GoogleFonts.plusJakartaSans(fontSize: 17, fontWeight: FontWeight.bold),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppColors.electricBlue.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        exam['badge'].toString(),
                        style: GoogleFonts.inter(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.electricBlue),
                      ),
                    ),
                  ],
                ),
                if (showBn && exam['examNameBn'] != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    exam['examNameBn'].toString(),
                    style: GoogleFonts.hindSiliguri(fontSize: 14, color: AppColors.electricBlue, fontWeight: FontWeight.w600),
                  ),
                ],
                const SizedBox(height: 8),
                Text(exam['overviewEn'].toString(), style: GoogleFonts.inter(fontSize: 13)),
                if (showBn && exam['overviewBn'] != null) ...[
                  const SizedBox(height: 4),
                  Text(exam['overviewBn'].toString(), style: GoogleFonts.hindSiliguri(fontSize: 13, color: AppColors.successGreen)),
                ],
                const Divider(height: 20),
                Text('Writing & Assessment Rubric:', style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold, fontSize: 13)),
                const SizedBox(height: 6),
                ...rubric.map((r) {
                  final rm = r as Map<String, dynamic>;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Text(
                      '• ${rm['criterion']}: ${rm['descEn']}${showBn ? " (${rm['descBn']})" : ""}',
                      style: GoogleFonts.inter(fontSize: 12),
                    ),
                  );
                }),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.electricBlue.withValues(alpha: 0.06),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Model Answer & Examiner Guidance:', style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold, fontSize: 13, color: AppColors.electricBlue)),
                      const SizedBox(height: 4),
                      Text(modelWriting['promptEn']?.toString() ?? '', style: GoogleFonts.inter(fontSize: 12, fontStyle: FontStyle.italic)),
                      const SizedBox(height: 6),
                      Text(modelWriting['modelAnswerEn']?.toString() ?? '', style: GoogleFonts.inter(fontSize: 13)),
                      if (showBn && modelWriting['guidanceBn'] != null) ...[
                        const SizedBox(height: 6),
                        Text(modelWriting['guidanceBn'].toString(), style: GoogleFonts.hindSiliguri(fontSize: 13, color: AppColors.successGreen)),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    icon: const Icon(Icons.timer_outlined),
                    label: Text(
                      showBn
                          ? 'টাইমড মক টেস্ট শুরু করুন (${mockQuestions.length}টি প্রশ্ন)'
                          : 'Start Timed Mock Test (${mockQuestions.length} Questions)',
                    ),
                    onPressed: () => _startTimedMockModal(context, exam, showBn),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showSingleQuestionDialog(BuildContext context, Map<String, dynamic> qData, bool showBn) {
    int? selectedIdx;
    bool submitted = false;
    final options = (qData['options'] as List<dynamic>?) ?? [];
    final correctIdx = (qData['correctIndex'] as int?) ?? 0;

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return AlertDialog(
              title: Text('Original Exam-Style Practice', style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold, fontSize: 16)),
              content: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(qData['q'].toString(), style: GoogleFonts.inter(fontWeight: FontWeight.w600, fontSize: 14)),
                    if (showBn && qData['qBn'] != null) ...[
                      const SizedBox(height: 4),
                      Text(qData['qBn'].toString(), style: GoogleFonts.hindSiliguri(fontSize: 13, color: AppColors.electricBlue)),
                    ],
                    const SizedBox(height: 12),
                    ...List.generate(options.length, (i) {
                      return RadioListTile<int>(
                        contentPadding: EdgeInsets.zero,
                        dense: true,
                        value: i,
                        groupValue: selectedIdx,
                        title: Text(options[i].toString(), style: GoogleFonts.inter(fontSize: 13)),
                        onChanged: submitted ? null : (val) => setModalState(() => selectedIdx = val),
                      );
                    }),
                    if (submitted) ...[
                      const Divider(),
                      Text(
                        selectedIdx == correctIdx ? '✓ Correct! (+15 XP)' : '✗ Review Explanation:',
                        style: GoogleFonts.plusJakartaSans(
                          fontWeight: FontWeight.bold,
                          color: selectedIdx == correctIdx ? AppColors.successGreen : AppColors.errorRed,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(qData['explanationEn']?.toString() ?? '', style: GoogleFonts.inter(fontSize: 12)),
                      if (showBn && qData['explanationBn'] != null)
                        Text(qData['explanationBn'].toString(), style: GoogleFonts.hindSiliguri(fontSize: 12, color: AppColors.electricBlue)),
                    ],
                  ],
                ),
              ),
              actions: [
                TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close')),
                if (!submitted)
                  ElevatedButton(
                    onPressed: selectedIdx == null
                        ? null
                        : () async {
                            setModalState(() => submitted = true);
                            if (selectedIdx == correctIdx) {
                              await DatabaseHelper.instance.addXp(15);
                            }
                          },
                    child: const Text('Check Answer'),
                  ),
              ],
            );
          },
        );
      },
    );
  }

  void _startTimedMockModal(BuildContext context, Map<String, dynamic> exam, bool showBn) {
    final questions = (exam['mockQuestions'] as List<dynamic>?) ?? [];
    if (questions.isEmpty) return;

    int currentQ = 0;
    Map<int, int> answers = {};
    bool finished = false;
    int remainingSeconds = (exam['durationMinutes'] as int? ?? 15) * 60;
    Timer? timer;

    showGlassBottomSheet(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            timer ??= Timer.periodic(const Duration(seconds: 1), (t) {
              if (!context.mounted || finished) {
                t.cancel();
                return;
              }
              if (remainingSeconds > 0) {
                setModalState(() => remainingSeconds--);
              } else {
                t.cancel();
                setModalState(() => finished = true);
              }
            });

            final mins = (remainingSeconds ~/ 60).toString().padLeft(2, '0');
            final secs = (remainingSeconds % 60).toString().padLeft(2, '0');
            final q = questions[currentQ] as Map<String, dynamic>;
            final opts = (q['options'] as List<dynamic>?) ?? [];

            int score = 0;
            if (finished) {
              for (int i = 0; i < questions.length; i++) {
                final cIdx = (questions[i]['correctIndex'] as int?) ?? 0;
                if (answers[i] == cIdx) score++;
              }
            }

            return Padding(
              padding: const EdgeInsets.all(20),
              child: SizedBox(
                height: MediaQuery.of(context).size.height * 0.82,
                child: finished
                    ? ListView(
                        children: [
                          Text(
                            'Mock Exam Complete: ${exam['examName']}',
                            style: GoogleFonts.plusJakartaSans(fontSize: 20, fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Score: $score / ${questions.length} (${((score / questions.length) * 100).round()}%)',
                            style: GoogleFonts.plusJakartaSans(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.electricBlue),
                          ),
                          const Divider(height: 24),
                          ...List.generate(questions.length, (i) {
                            final item = questions[i] as Map<String, dynamic>;
                            final cIdx = (item['correctIndex'] as int?) ?? 0;
                            final userAns = answers[i];
                            final isCorrect = userAns == cIdx;
                            return Card(
                              margin: const EdgeInsets.only(bottom: 12),
                              child: Padding(
                                padding: const EdgeInsets.all(12),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Q${i + 1} (${item['skill']}): ${isCorrect ? "✓ Correct" : "✗ Needs Revision"}',
                                      style: GoogleFonts.plusJakartaSans(
                                        fontWeight: FontWeight.bold,
                                        color: isCorrect ? AppColors.successGreen : AppColors.errorRed,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(item['explanationEn']?.toString() ?? '', style: GoogleFonts.inter(fontSize: 12)),
                                    if (showBn && item['explanationBn'] != null)
                                      Text(item['explanationBn'].toString(), style: GoogleFonts.hindSiliguri(fontSize: 12, color: AppColors.electricBlue)),
                                  ],
                                ),
                              ),
                            );
                          }),
                          ElevatedButton(
                            onPressed: () => Navigator.pop(context),
                            child: const Text('Return to Exam Prep Hub'),
                          ),
                        ],
                      )
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(
                                  '${exam['examName']} • Q${currentQ + 1}/${questions.length}',
                                  style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold, fontSize: 16),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Chip(
                                avatar: const Icon(Icons.timer, size: 16, color: AppColors.warningOrange),
                                label: Text('$mins:$secs', style: GoogleFonts.inter(fontWeight: FontWeight.bold)),
                              ),
                            ],
                          ),
                          Text(
                            'Skill Focus: ${q['skill']} • Original Practice Item',
                            style: GoogleFonts.inter(fontSize: 12, color: AppColors.electricBlue),
                          ),
                          const Divider(height: 20),
                          Expanded(
                            child: ListView(
                              children: [
                                Text(q['question'].toString(), style: GoogleFonts.inter(fontSize: 15, fontWeight: FontWeight.w600)),
                                if (showBn && q['questionBn'] != null) ...[
                                  const SizedBox(height: 6),
                                  Text(q['questionBn'].toString(), style: GoogleFonts.hindSiliguri(fontSize: 14, color: AppColors.electricBlue)),
                                ],
                                const SizedBox(height: 16),
                                ...List.generate(opts.length, (optIdx) {
                                  return RadioListTile<int>(
                                    value: optIdx,
                                    groupValue: answers[currentQ],
                                    title: Text(opts[optIdx].toString(), style: GoogleFonts.inter(fontSize: 14)),
                                    onChanged: (val) {
                                      if (val != null) setModalState(() => answers[currentQ] = val);
                                    },
                                  );
                                }),
                              ],
                            ),
                          ),
                          Row(
                            children: [
                              if (currentQ > 0) ...[
                                Expanded(
                                  child: OutlinedButton(
                                    onPressed: () => setModalState(() => currentQ--),
                                    child: const Text('Previous'),
                                  ),
                                ),
                                const SizedBox(width: 10),
                              ],
                              Expanded(
                                child: ElevatedButton(
                                  onPressed: () async {
                                    if (currentQ < questions.length - 1) {
                                      setModalState(() => currentQ++);
                                    } else {
                                      timer?.cancel();
                                      int finalScore = 0;
                                      for (int i = 0; i < questions.length; i++) {
                                        if (answers[i] == questions[i]['correctIndex']) finalScore++;
                                      }
                                      await DatabaseHelper.instance.saveQuizResult(
                                        exam['examName'].toString(),
                                        finalScore,
                                        questions.length,
                                        category: exam['id'].toString(),
                                      );
                                      setModalState(() => finished = true);
                                    }
                                  },
                                  child: Text(currentQ < questions.length - 1 ? 'Next Question' : 'Submit Mock Exam'),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
              ),
            );
          },
        );
      },
    ).whenComplete(() => timer?.cancel());
  }
}
