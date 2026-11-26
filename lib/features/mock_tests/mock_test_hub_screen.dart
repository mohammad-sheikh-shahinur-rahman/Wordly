import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../app/theme/app_colors.dart';
import '../../core/database/database_helper.dart';
import '../../core/mock_test/mock_test_engine.dart';
import '../../core/models/mock_test_models.dart';
import '../../core/services/content_pack_service.dart';
import '../../shared/widgets/liquid_glass.dart';
import 'mock_test_exam_screen.dart';
import 'mock_test_result_screen.dart';

class MockTestHubScreen extends StatefulWidget {
  const MockTestHubScreen({super.key});

  @override
  State<MockTestHubScreen> createState() => _MockTestHubScreenState();
}

class _MockTestHubScreenState extends State<MockTestHubScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  bool _isLoading = true;
  List<MockTestMetadata> _allTests = [];
  Map<String, dynamic> _stats = {};
  Map<String, MockTestAttempt?> _latestAttempts = {};
  List<String> _weakTopics = [];
  bool _isGeneratingChallenge = false;
  MockTestAttempt? _latestDiagnostic;
  bool _isGeneratingWeekly = false;
  bool _isRunningDiagnostic = false;

  String _selectedCategory = 'all';
  String _selectedBoard = 'all';
  String _selectedExamType = 'all';

  final List<Map<String, String>> _categories = [
    {
      'id': 'all',
      'titleEn': 'All Tests',
      'titleBn': 'সকল পরীক্ষা',
      'target': '1,150+',
    },
    {
      'id': 'grammar',
      'titleEn': 'Grammar',
      'titleBn': 'ইংরেজি ব্যাকরণ',
      'target': '150+',
    },
    {
      'id': 'vocabulary',
      'titleEn': 'Vocabulary',
      'titleBn': 'শব্দভাণ্ডার',
      'target': '100+',
    },
    {
      'id': 'o_level_igcse',
      'titleEn': 'O Level & IGCSE',
      'titleBn': 'ও লেভেল ও আইজিসিএসই',
      'target': '150+',
    },
    {
      'id': 'a_level',
      'titleEn': 'AS & A Level',
      'titleBn': 'এ লেভেল',
      'target': '100+',
    },
    {
      'id': 'ielts',
      'titleEn': 'IELTS',
      'titleBn': 'আইইএলটিএস',
      'target': '150+',
    },
    {
      'id': 'toefl_pte_det',
      'titleEn': 'TOEFL & PTE',
      'titleBn': 'টোফেল ও পিটিই',
      'target': '100+',
    },
    {
      'id': 'reading_writing',
      'titleEn': 'Reading & Writing',
      'titleBn': 'রিডিং ও রাইটিং',
      'target': '100+',
    },
    {
      'id': 'listening_speaking',
      'titleEn': 'Listening & Speaking',
      'titleBn': 'লিসেনিং ও স্পিকিং',
      'target': '100+',
    },
    {
      'id': 'general_academic',
      'titleEn': 'University Admission',
      'titleBn': 'ভর্তি ও সাধারণ',
      'target': '100+',
    },
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _loadData();
  }

  Future<void> _loadData() async {
    try {
      final tests = await DatabaseHelper.instance.getMockTests(
        category: _selectedCategory,
        boardId: _selectedBoard,
        examType: _selectedExamType,
      );
      final stats = await DatabaseHelper.instance.getMockTestCatalogStats();

      final attemptsMap = <String, MockTestAttempt?>{};
      for (final t in tests) {
        final att = await DatabaseHelper.instance.getLatestAttempt(t.id);
        attemptsMap[t.id] = att;
      }

      // Weak-topic frequency from the 5 most recent attempts (Daily Challenge source)
      final recentAttempts = await DatabaseHelper.instance.getMockTestAttempts(
        limit: 30,
      );
      final topicFreq = <String, int>{};
      int fetched = 0;
      for (final a in recentAttempts) {
        fetched++;
        if (fetched <= 5) {
          for (final t in a.weakTopics) {
            if (t.trim().isEmpty) continue;
            topicFreq[t] = (topicFreq[t] ?? 0) + 1;
          }
        }
      }
      final sortedTopics = topicFreq.entries.toList()
        ..sort((a, b) => b.value.compareTo(a.value));

      // Latest diagnostic attempt (for Level Check card), if any
      MockTestAttempt? diagAttempt;
      try {
        for (final a in recentAttempts) {
          if (a.testId.startsWith('dyn_diag_')) {
            diagAttempt = a;
            break;
          }
        }
      } catch (_) {}

      if (mounted) {
        setState(() {
          _allTests = tests;
          _stats = stats;
          _latestAttempts = attemptsMap;
          _weakTopics = sortedTopics.take(5).map((e) => e.key).toList();
          _latestDiagnostic = diagAttempt;
          _isLoading = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _allTests = [];
          _stats = {
            'plannedTarget': 1150,
            'publishedTests': 0,
            'totalAttempts': 0,
          };
          _isLoading = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return GlassScaffold(
      appBar: GlassAppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '1,000+ Mock Test System',
              style: GoogleFonts.plusJakartaSans(
                fontWeight: FontWeight.w800,
                fontSize: 17,
              ),
            ),
            Text(
              '১,১৫০+ পরিকল্পিত মানসম্মত ও যাচাইকৃত পরীক্ষা',
              style: GoogleFonts.hindSiliguri(
                fontSize: 12,
                color: AppColors.electricBlue,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            tooltip: 'Reload Catalog',
            onPressed: () {
              setState(() => _isLoading = true);
              _loadData();
            },
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: AppColors.electricBlue,
          labelColor: AppColors.electricBlue,
          unselectedLabelColor: isDark
              ? AppColors.darkTextSecondary
              : AppColors.lightTextSecondary,
          labelStyle: GoogleFonts.plusJakartaSans(
            fontWeight: FontWeight.bold,
            fontSize: 13,
          ),
          tabs: const [
            Tab(
              icon: Icon(Icons.school_rounded, size: 20),
              text: 'Tests Catalog',
            ),
            Tab(
              icon: Icon(Icons.analytics_rounded, size: 20),
              text: 'Attempts History',
            ),
            Tab(
              icon: Icon(Icons.bookmark_rounded, size: 20),
              text: 'Saved Questions',
            ),
          ],
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : TabBarView(
              controller: _tabController,
              children: [
                _buildCatalogTab(isDark),
                _buildAttemptsHistoryTab(isDark),
                _buildSavedQuestionsTab(isDark),
              ],
            ),
    );
  }

  Widget _buildCatalogTab(bool isDark) {
    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      children: [
        // 1. Target Delivery Banner
        _buildTargetRoadmapBanner(isDark),
        const SizedBox(height: 14),

        // 2. Daily Challenge Card (weak-topic driven)
        _buildDailyChallengeCard(isDark),
        const SizedBox(height: 14),

        // 3. Weekly Challenge Card (day-of-week schedule)
        _buildWeeklyChallengeCard(isDark),
        const SizedBox(height: 14),

        // 4. Level Check (Diagnostic) Card
        _buildLevelCheckCard(isDark),
        const SizedBox(height: 14),

        // 5. Dynamic CBT Generator Action Card
        _buildDynamicGeneratorActionCard(isDark),
        const SizedBox(height: 14),

        _buildDownloadPacksCard(isDark),
        const SizedBox(height: 14),

        // 6. Category Filter Chips
        _buildCategoryFilterRow(isDark),
        const SizedBox(height: 12),

        // 7. Board & Exam Type Filter Row
        _buildSecondaryFilters(isDark),
        const SizedBox(height: 14),

        // 8. Test Cards
        if (_allTests.isEmpty)
          Center(
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: Column(
                children: [
                  const Icon(
                    Icons.assignment_outlined,
                    size: 48,
                    color: Colors.grey,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'No tests found for selected criteria.',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Try resetting the board or category filters.',
                    style: GoogleFonts.inter(fontSize: 13, color: Colors.grey),
                  ),
                ],
              ),
            ),
          )
        else
          ..._allTests.map((t) => _buildTestCard(t, isDark)),
      ],
    );
  }

  Widget _buildDownloadPacksCard(bool isDark) {
    return Card(
      elevation: 0,
      color: isDark ? const Color(0xFF17274E) : const Color(0xFFEAF4FF),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: const CircleAvatar(
          child: Icon(Icons.download_for_offline_rounded),
        ),
        title: Text(
          'Offline Content Packs',
          style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(
          'Install versioned grammar, vocabulary and exam packs (offline)',
          style: GoogleFonts.inter(fontSize: 12),
        ),
        trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 16),
        onTap: () => _showContentPacksSheet(isDark),
      ),
    );
  }

  Future<void> _showContentPacksSheet(bool isDark) async {
    final entryContext = context;
    const packs = [
      ContentPackMetadata(
        packId: 'grammar_a1_pack_01',
        title: 'A1 Grammar Pack 1',
        level: 'A1',
        version: 1,
        sizeBytes: 0,
        questionCount: 8,
      ),
      ContentPackMetadata(
        packId: 'vocabulary_a2_pack_01',
        title: 'A2 Vocabulary Pack 1',
        level: 'A2',
        version: 1,
        sizeBytes: 0,
        questionCount: 8,
      ),
      ContentPackMetadata(
        packId: 'foundation_expansion_01',
        title: 'Foundation Practice Pack 1',
        level: 'A1–B2',
        version: 1,
        sizeBytes: 0,
        questionCount: 1000,
      ),
    ];
    // Packs whose content already ships inside the app bundle as a published
    // mock test — shown as "Included" instead of requiring installation.
    const includedTestIds = <String, String>{
      'foundation_expansion_01': 'mock_foundation_expansion_01',
    };
    final service = ContentPackService();
    // Bundled pack detection (assets/content/packs/<packId>.json) enables
    // fully offline installation without a server URL.
    final bundled = <String, bool>{};
    for (final p in packs) {
      bundled[p.packId] = await service.hasBundle(p.packId);
    }
    await showModalBottomSheet<void>(
      context: entryContext,
      isScrollControlled: true,
      builder: (sheetContext) => SafeArea(
        child: StatefulBuilder(
          builder: (context, setSheetState) => Padding(
            padding: const EdgeInsets.fromLTRB(16, 20, 16, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Offline Content Packs',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Packs marked “Install” ship inside the app — no internet needed. Others need a production download URL.',
                  style: GoogleFonts.inter(fontSize: 12, color: Colors.grey),
                ),
                const SizedBox(height: 12),
                ...packs.map(
                  (pack) => FutureBuilder<ContentPackState>(
                    future: service.getState(pack),
                    builder: (context, snapshot) {
                      final state = snapshot.data;
                      final downloaded =
                          state?.status == ContentPackStatus.downloaded;
                      final included = includedTestIds.containsKey(pack.packId);
                      return ListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(pack.title),
                        subtitle: Text(
                          '${pack.level} • ${pack.questionCount} questions${included ? ' • app-এ included' : ''}',
                        ),
                        trailing: downloaded
                            ? const Icon(
                                Icons.check_circle,
                                color: Colors.green,
                              )
                            : included
                                ? const Icon(
                                    Icons.verified_rounded,
                                    color: Colors.green,
                                  )
                                : TextButton(
                                onPressed: (bundled[pack.packId] ?? false)
                                    ? () async {
                                        final messenger = ScaffoldMessenger.of(
                                          sheetContext,
                                        );
                                        setSheetState(() {});
                                        try {
                                          final packJson = await service
                                              .installBundle(pack);
                                          final installed = await DatabaseHelper
                                              .instance
                                              .installContentPack(packJson);
                                          if (mounted) {
                                            messenger.showSnackBar(
                                              SnackBar(
                                                content: Text(
                                                  '${installed.titleEn} ইনস্টল হয়েছে — Mock Test লিস্টে পাওয়া যাবে।',
                                                ),
                                              ),
                                            );
                                          }
                                        } catch (_) {
                                          if (mounted) {
                                            messenger.showSnackBar(
                                              const SnackBar(
                                                content: Text(
                                                  'প্যাক ইনস্টল করা যায়নি — আবার চেষ্টা করুন।',
                                                ),
                                              ),
                                            );
                                          }
                                        }
                                        setSheetState(() {});
                                      }
                                    : (pack.downloadUrl == null
                                          ? () => ScaffoldMessenger.of(
                                                this.context,
                                              ).showSnackBar(
                                                const SnackBar(
                                                  content: Text(
                                                    'Download URL is not configured yet.',
                                                  ),
                                                ),
                                              )
                                          : () async {
                                              setSheetState(() {});
                                              await service.download(pack);
                                              setSheetState(() {});
                                            }),
                                child: Text(
                                  (bundled[pack.packId] ?? false)
                                      ? 'Install'
                                      : (pack.downloadUrl == null
                                            ? 'Unavailable'
                                            : 'Download'),
                                ),
                              ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    service.dispose();
  }

  static const List<Map<String, String>> _weeklyPlan = [
    {
      'day': 'Mon',
      'dayBn': 'সোম',
      'cat': 'vocabulary',
      'label': 'Vocabulary',
      'labelBn': 'শব্দভাণ্ডার',
    },
    {
      'day': 'Tue',
      'dayBn': 'মঙ্গল',
      'cat': 'grammar',
      'label': 'Grammar',
      'labelBn': 'ব্যাকরণ',
    },
    {
      'day': 'Wed',
      'dayBn': 'বুধ',
      'cat': 'reading_writing',
      'label': 'Reading & Writing',
      'labelBn': 'রিডিং-রাইটিং',
    },
    {
      'day': 'Thu',
      'dayBn': 'বৃহস্পতি',
      'cat': 'listening_speaking',
      'label': 'Listening & Speaking',
      'labelBn': 'লিসেনিং-সিপিকিং',
    },
    {
      'day': 'Fri',
      'dayBn': 'শুক্র',
      'cat': 'listening_speaking',
      'label': 'Speaking Focus',
      'labelBn': 'স্পিকিং',
    },
    {
      'day': 'Sat',
      'dayBn': 'শনি',
      'cat': 'all',
      'label': 'Mixed Test',
      'labelBn': 'মিশ্র টেস্ট',
    },
    {
      'day': 'Sun',
      'dayBn': 'রবি',
      'cat': 'all',
      'label': 'Weekly Assessment',
      'labelBn': 'সাপ্তাহিক মূল্যায়ন',
    },
  ];

  String _estimatedLevel(double percentage) {
    if (percentage >= 90) return 'C1';
    if (percentage >= 75) return 'B2';
    if (percentage >= 60) return 'B1';
    if (percentage >= 40) return 'A2';
    return 'A1';
  }

  Widget _buildWeeklyChallengeCard(bool isDark) {
    final todayIndex = DateTime.now().weekday - 1; // 0 = Monday
    final today = _weeklyPlan[todayIndex];
    final isBigDay = today['cat'] == 'all';
    final accent = const Color(0xFF8B5CF6);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF231F3A) : const Color(0xFFF5F2FF),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: accent.withValues(alpha: 0.45)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.14),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.calendar_month_rounded,
                  color: accent,
                  size: 22,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '🗓️ Weekly Challenge',
                      style: GoogleFonts.plusJakartaSans(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                        color: accent,
                      ),
                    ),
                    Text(
                      'সপ্তাহের প্রতিদিন আলাদা দক্ষতার অনুশীলন',
                      style: GoogleFonts.hindSiliguri(
                        fontSize: 12,
                        color: Colors.grey,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: List.generate(_weeklyPlan.length, (i) {
              final d = _weeklyPlan[i];
              final isToday = i == todayIndex;
              return Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                decoration: BoxDecoration(
                  color: isToday
                      ? accent.withValues(alpha: 0.2)
                      : Colors.grey.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(10),
                  border: isToday
                      ? Border.all(color: accent)
                      : Border.all(color: Colors.grey.withValues(alpha: 0.2)),
                ),
                child: Text(
                  '${d['dayBn']} • ${d['labelBn']}',
                  style: GoogleFonts.hindSiliguri(
                    fontSize: 10.5,
                    fontWeight: isToday ? FontWeight.bold : FontWeight.w500,
                    color: isToday
                        ? accent
                        : (isDark ? Colors.grey : Colors.black87),
                  ),
                ),
              );
            }),
          ),
          const SizedBox(height: 10),
          Text(
            'আজ: ${today['dayBn']} — ${today['labelBn']}',
            style: GoogleFonts.hindSiliguri(
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            isBigDay ? '৮টি প্রশ্ন • ২৫ মিনিট • সাপ্তাহিক মূল্যায়ন' : '৫টি প্রশ্ন • ১৫ মিনিট',
            style: GoogleFonts.hindSiliguri(fontSize: 12, color: Colors.grey),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: accent,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
              icon: _isGeneratingWeekly
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.flag_circle_rounded, size: 18),
              label: Text(
                'Start ${today['label']} (আজকের চ্যালেঞ্জ)',
                style: GoogleFonts.plusJakartaSans(
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                ),
              ),
              onPressed: _isGeneratingWeekly ? null : _startWeeklyChallenge,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _startWeeklyChallenge() async {
    if (_isGeneratingWeekly) return;
    setState(() => _isGeneratingWeekly = true);
    try {
      final today = _weeklyPlan[DateTime.now().weekday - 1];
      final isBigDay = today['cat'] == 'all';
      final challenge = await DatabaseHelper.instance.generateDynamicMockTest(
        category: today['cat']!,
        titleEn: 'Weekly Challenge: ${today['label']}',
        titleBn: 'সাপ্তাহিক চ্যালেঞ্জ: ${today['labelBn']}',
        questionCount: isBigDay ? 8 : 5,
        durationMinutes: isBigDay ? 25 : 15,
      );
      if (!mounted) return;
      await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => MockTestExamScreen(testMetadata: challenge),
        ),
      );
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'সাপ্তাহিক চ্যালেঞ্জ তৈরি করা যায়নি — আবার চেষ্টা করুন।',
            ),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isGeneratingWeekly = false);
        _loadData();
      }
    }
  }

  Widget _buildLevelCheckCard(bool isDark) {
    final diag = _latestDiagnostic;
    final accent = const Color(0xFF0EA5E9);
    final isRunning = _isRunningDiagnostic;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF13222E) : const Color(0xFFECFAFF),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: accent.withValues(alpha: 0.45)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.14),
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.speed_rounded, color: accent, size: 22),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '🎯 Level Check (ডায়াগনস্টিক)',
                      style: GoogleFonts.plusJakartaSans(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                        color: accent,
                      ),
                    ),
                    Text(
                      '২৫ প্রশ্নে আপনার English লেভেল নির্ণয়',
                      style: GoogleFonts.hindSiliguri(
                        fontSize: 12,
                        color: Colors.grey,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          if (diag != null) ...[
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: accent.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Estimated Level (নির্ণীত লেভেল)',
                        style: GoogleFonts.hindSiliguri(
                          fontSize: 10.5,
                          color: Colors.grey,
                        ),
                      ),
                      Text(
                        _estimatedLevel(diag.percentage),
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: accent,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Last score: ${diag.percentage.toStringAsFixed(0)}% • ${diag.completedAt.toIso8601String().substring(0, 10)}',
                        style: GoogleFonts.inter(
                          fontSize: 12,
                          color: Colors.grey,
                        ),
                      ),
                      if (diag.weakTopics.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(
                          'দুর্বল দিক: ${diag.weakTopics.take(2).join(', ')}',
                          style: GoogleFonts.hindSiliguri(
                            fontSize: 12,
                            color: AppColors.warningOrange,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                      Text(
                        'Recommended path: A${_weekRecLevel(diag.percentage)} Grammar + Daily Vocabulary',
                        style: GoogleFonts.hindSiliguri(fontSize: 12),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ] else
            Text(
              'এখনো diagnostic দেননি। একবার পরীক্ষা দিলে app আপনার Grammar, Vocabulary, Reading ও Listening অনুযায়ী লেভেল ও পড়ার path নির্ধারণ করবে।',
              style: GoogleFonts.hindSiliguri(fontSize: 13, height: 1.35),
            ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: accent,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
              icon: isRunning
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.quiz_rounded, size: 18),
              label: Text(
                diag == null
                    ? 'Take Level Check (লেভেল পরীক্ষা শুরু)'
                    : 'Retake to Re-check Level',
                style: GoogleFonts.plusJakartaSans(
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                ),
              ),
              onPressed: isRunning ? null : _startDiagnostic,
            ),
          ),
        ],
      ),
    );
  }

  int _weekRecLevel(double percentage) {
    if (percentage >= 75) return 2;
    if (percentage >= 45) return 1;
    return 1;
  }

  Future<void> _startDiagnostic() async {
    if (_isRunningDiagnostic) return;
    setState(() => _isRunningDiagnostic = true);
    try {
      final diagnostic = await DatabaseHelper.instance
          .generateDiagnosticMockTest();
      if (!mounted) return;
      await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => MockTestExamScreen(testMetadata: diagnostic),
        ),
      );
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'ডায়াগনস্টিক টেস্ট তৈরি করা যায়নি — আবার চেষ্টা করুন।',
            ),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isRunningDiagnostic = false);
        _loadData();
      }
    }
  }

  Widget _buildDailyChallengeCard(bool isDark) {
    final hasWeakTopics = _weakTopics.isNotEmpty;
    final accentColor = hasWeakTopics ? const Color(0xFFF59E0B) : Colors.grey;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF2A2118) : const Color(0xFFFFF8EC),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: accentColor.withValues(alpha: 0.45)),
        boxShadow: [
          BoxShadow(
            color: accentColor.withValues(alpha: 0.08),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: accentColor.withValues(alpha: 0.14),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.local_fire_department_rounded,
                  color: Color(0xFFF59E0B),
                  size: 22,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '🔥 Daily Challenge (দৈনিক চ্যালেঞ্জ)',
                      style: GoogleFonts.plusJakartaSans(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                        color: const Color(0xFFD97706),
                      ),
                    ),
                    Text(
                      'দুর্বল টপিক বিশ্লেষণ থেকে তৈরি প্র্যাকটিস',
                      style: GoogleFonts.hindSiliguri(
                        fontSize: 12,
                        color: Colors.grey,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (hasWeakTopics) ...[
            Text(
              'সাম্প্রতিক পরীক্ষায় নিচের টপিকগুলোতে দুর্বলতা ধরা পড়েছে — আজকের চ্যালেঞ্জ এই টপিকগুলো ঘিরে তৈরি হবে:',
              style: GoogleFonts.hindSiliguri(fontSize: 13, height: 1.35),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: _weakTopics.map((topic) {
                return Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: accentColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    topic,
                    style: GoogleFonts.inter(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFFB45309),
                    ),
                  ),
                );
              }).toList(),
            ),
          ] else
            Text(
              'এখনো কোনো পরীক্ষার ফলাফল নেই। একটি মক টেস্ট সম্পন্ন করলে সিস্টেম আপনার দুর্বল টপিক বিশ্লেষণ করে প্রতিদিনের চ্যালেঞ্জ তৈরি করবে।',
              style: GoogleFonts.hindSiliguri(fontSize: 13, height: 1.35),
            ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: hasWeakTopics
                    ? const Color(0xFFF59E0B)
                    : Colors.grey.shade400,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
              icon: _isGeneratingChallenge
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.flag_rounded, size: 18),
              label: Text(
                hasWeakTopics
                    ? 'Start Today Challenge (চ্যালেঞ্জ শুরু)'
                    : 'Complete a test first (আগে পরীক্ষা দিন)',
                style: GoogleFonts.plusJakartaSans(
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                ),
              ),
              onPressed: hasWeakTopics && !_isGeneratingChallenge
                  ? _startDailyChallenge
                  : null,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _startDailyChallenge() async {
    if (_weakTopics.isEmpty || _isGeneratingChallenge) return;
    setState(() => _isGeneratingChallenge = true);
    try {
      final challenge = await DatabaseHelper.instance.generateWeakTopicMockTest(
        weakTopics: _weakTopics,
        questionCount: 5,
        durationMinutes: 10,
      );
      if (!mounted) return;
      await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => MockTestExamScreen(testMetadata: challenge),
        ),
      );
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('চ্যালেঞ্জ তৈরি করা যায়নি — আবার চেষ্টা করুন।'),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isGeneratingChallenge = false);
        _loadData();
      }
    }
  }

  Widget _buildDynamicGeneratorActionCard(bool isDark) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E2640) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppColors.electricBlue.withValues(alpha: 0.4),
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.electricBlue.withValues(alpha: 0.08),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.electricBlue.withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.bolt_rounded,
                  color: AppColors.electricBlue,
                  size: 22,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '⚡ Generate Custom Practice Test',
                      style: GoogleFonts.plusJakartaSans(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                        color: AppColors.electricBlue,
                      ),
                    ),
                    Text(
                      'সীমাহীন কাস্টম মক টেস্ট তৈরি করুন',
                      style: GoogleFonts.hindSiliguri(
                        fontSize: 12,
                        color: Colors.grey,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'সিলেবাস, সময়, প্রশ্নের সংখ্যা এবং নেগেটিভ মার্কিং নির্বাচন করে তাৎক্ষণিকভাবে আনলিমিটেড ইউনিক মক টেস্ট জেনারেট করুন।',
            style: GoogleFonts.hindSiliguri(fontSize: 13, height: 1.35),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.electricBlue,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
              icon: const Icon(Icons.tune_rounded, size: 18),
              label: Text(
                'Configure & Launch CBT Test (শুরু করুন)',
                style: GoogleFonts.plusJakartaSans(
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                ),
              ),
              onPressed: () => _showDynamicGeneratorSheet(context, isDark),
            ),
          ),
        ],
      ),
    );
  }

  void _showDynamicGeneratorSheet(BuildContext context, bool isDark) {
    String genCategory = 'all';
    int genQCount = 5;
    int genDuration = 15;
    double genNegMarking = 0.0;

    final catOptions = [
      {'id': 'all', 'label': 'All Categories (মিশ্র মূল্যায়ন)'},
      {'id': 'grammar', 'label': 'Grammar (ব্যাকরণ)'},
      {'id': 'vocabulary', 'label': 'Vocabulary (শব্দভাণ্ডার)'},
      {'id': 'o_level_igcse', 'label': 'O Level & IGCSE'},
      {'id': 'a_level', 'label': 'AS & A Level'},
      {'id': 'ielts', 'label': 'IELTS (Academic & GT)'},
      {'id': 'toefl_pte_det', 'label': 'TOEFL, PTE & DET'},
      {'id': 'general_academic', 'label': 'University Admission (-0.25)'},
    ];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                left: 20,
                right: 20,
                top: 20,
                bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '⚡ Custom CBT Mock Test Generator',
                          style: GoogleFonts.plusJakartaSans(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                            color: AppColors.electricBlue,
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.close_rounded),
                          onPressed: () => Navigator.pop(ctx),
                        ),
                      ],
                    ),
                    Text(
                      'ওয়ার্ডলি প্রশ্নব্যাংক থেকে তাৎক্ষণিক আনলিমিটেড মক টেস্ট তৈরি করুন',
                      style: GoogleFonts.hindSiliguri(
                        fontSize: 12.5,
                        color: Colors.grey,
                      ),
                    ),
                    const Divider(height: 24),

                    // 1. Category selection
                    Text(
                      '1. Select Target Category (বিষয় নির্বাচন):',
                      style: GoogleFonts.plusJakartaSans(
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: catOptions.map((c) {
                        final isSel = genCategory == c['id'];
                        return ChoiceChip(
                          label: Text(c['label']!),
                          selected: isSel,
                          selectedColor: AppColors.electricBlue,
                          labelStyle: TextStyle(
                            color: isSel ? Colors.white : null,
                            fontSize: 12,
                            fontWeight: isSel
                                ? FontWeight.bold
                                : FontWeight.normal,
                          ),
                          onSelected: (_) =>
                              setModalState(() => genCategory = c['id']!),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 16),

                    // 2. Question count
                    Text(
                      '2. Number of Questions (প্রশ্নের সংখ্যা):',
                      style: GoogleFonts.plusJakartaSans(
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      children: [5, 10, 15, 20].map((q) {
                        final isSel = genQCount == q;
                        return ChoiceChip(
                          label: Text('$q Questions'),
                          selected: isSel,
                          selectedColor: AppColors.electricBlue,
                          labelStyle: TextStyle(
                            color: isSel ? Colors.white : null,
                            fontSize: 12,
                            fontWeight: isSel
                                ? FontWeight.bold
                                : FontWeight.normal,
                          ),
                          onSelected: (_) => setModalState(() => genQCount = q),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 16),

                    // 3. Duration
                    Text(
                      '3. Countdown Timer (সময়সীমা):',
                      style: GoogleFonts.plusJakartaSans(
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      children: [10, 15, 20, 30, 45].map((m) {
                        final isSel = genDuration == m;
                        return ChoiceChip(
                          label: Text('$m Minutes'),
                          selected: isSel,
                          selectedColor: AppColors.electricBlue,
                          labelStyle: TextStyle(
                            color: isSel ? Colors.white : null,
                            fontSize: 12,
                            fontWeight: isSel
                                ? FontWeight.bold
                                : FontWeight.normal,
                          ),
                          onSelected: (_) =>
                              setModalState(() => genDuration = m),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 16),

                    // 4. Negative Marking
                    Text(
                      '4. Negative Marking (নেগেটিভ মার্কিং):',
                      style: GoogleFonts.plusJakartaSans(
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      children:
                          [
                            {'val': 0.0, 'label': 'None (0.0)'},
                            {'val': 0.25, 'label': 'Admission (-0.25)'},
                            {'val': 0.50, 'label': 'Strict (-0.50)'},
                          ].map((item) {
                            final val = item['val'] as double;
                            final isSel = genNegMarking == val;
                            return ChoiceChip(
                              label: Text(item['label'] as String),
                              selected: isSel,
                              selectedColor: val > 0
                                  ? AppColors.errorRed
                                  : AppColors.electricBlue,
                              labelStyle: TextStyle(
                                color: isSel ? Colors.white : null,
                                fontSize: 12,
                                fontWeight: isSel
                                    ? FontWeight.bold
                                    : FontWeight.normal,
                              ),
                              onSelected: (_) =>
                                  setModalState(() => genNegMarking = val),
                            );
                          }).toList(),
                    ),
                    const SizedBox(height: 22),

                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.electricBlue,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                        icon: const Icon(Icons.play_circle_fill_rounded),
                        label: Text(
                          '🚀 Generate & Start Exam (পরীক্ষা শুরু করুন)',
                          style: GoogleFonts.plusJakartaSans(
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                        onPressed: () async {
                          Navigator.pop(ctx);
                          final catLabel = catOptions.firstWhere(
                            (c) => c['id'] == genCategory,
                          )['label']!;
                          final generatedTest = await DatabaseHelper.instance
                              .generateDynamicMockTest(
                                category: genCategory,
                                titleEn:
                                    'Dynamic $genQCount-Question CBT Practice Exam ($genCategory)',
                                titleBn:
                                    'কাস্টম $genQCount-প্রশ্নের ডায়নামিক মক টেস্ট ($catLabel)',
                                questionCount: genQCount,
                                durationMinutes: genDuration,
                                negativeMarkingFactor: genNegMarking,
                              );

                          if (context.mounted) {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => MockTestExamScreen(
                                  testMetadata: generatedTest,
                                ),
                              ),
                            ).then((_) => _loadData());
                          }
                        },
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildTargetRoadmapBanner(bool isDark) {
    final published = _stats['publishedTests'] ?? _allTests.length;
    final totalPlanned = _stats['plannedTarget'] ?? 1150;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: isDark
              ? [const Color(0xFF1E2640), const Color(0xFF14192A)]
              : [const Color(0xFFEBF3FF), const Color(0xFFF2F0FF)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: AppColors.electricBlue.withValues(alpha: 0.3),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.electricBlue.withValues(alpha: 0.15),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.verified_rounded,
                  color: AppColors.electricBlue,
                  size: 22,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Wordly Mock Test System (Target: 1,150+)',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      'Practice • Evaluate • Improve • Succeed',
                      style: GoogleFonts.inter(
                        fontSize: 12,
                        color: AppColors.electricBlue,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            'প্রতিটি পরীক্ষায় রয়েছে আন্তর্জাতিক সিলেবাসের পূর্ণাঙ্গ প্রশ্ন, নেগেটিভ মার্কিং (প্রযোজ্য ক্ষেত্রে), কাউন্টডাউন টাইমার, বিস্তারিত ইংরেজি ও বাংলা ব্যাখ্যা এবং এআই দুর্বলতা বিশ্লেষণ।',
            style: GoogleFonts.hindSiliguri(fontSize: 13, height: 1.4),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _buildMetricTile(
                  'পরিকল্পিত লক্ষ্য',
                  '$totalPlanned+ Tests',
                  AppColors.electricBlue,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildMetricTile(
                  'বর্তমান প্রস্তুত',
                  '$published Live Packs',
                  AppColors.successGreen,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildMetricTile(
                  'প্রশ্নব্যাংক আর্কিটেকচার',
                  'Dynamic OTA',
                  AppColors.softViolet,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMetricTile(String label, String value, Color accent) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: accent.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: accent.withValues(alpha: 0.25)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: GoogleFonts.hindSiliguri(fontSize: 11, color: Colors.grey),
          ),
          Text(
            value,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 13,
              fontWeight: FontWeight.bold,
              color: accent,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryFilterRow(bool isDark) {
    return SizedBox(
      height: 42,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: _categories.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, idx) {
          final cat = _categories[idx];
          final isSelected = _selectedCategory == cat['id'];
          return ChoiceChip(
            showCheckmark: false,
            label: Text('${cat['titleEn']} (${cat['target']})'),
            selected: isSelected,
            labelStyle: GoogleFonts.plusJakartaSans(
              fontSize: 12,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
              color: isSelected
                  ? Colors.white
                  : (isDark ? Colors.white70 : Colors.black87),
            ),
            selectedColor: AppColors.electricBlue,
            backgroundColor: isDark ? const Color(0xFF1E2640) : Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            onSelected: (val) {
              setState(() {
                _selectedCategory = cat['id']!;
                _isLoading = true;
              });
              _loadData();
            },
          );
        },
      ),
    );
  }

  Widget _buildSecondaryFilters(bool isDark) {
    final boards = MockTestRegistry.instance.getAllBoards();

    return Row(
      children: [
        // Board Dropdown
        Expanded(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF1E2640) : Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.grey.withValues(alpha: 0.2)),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: _selectedBoard,
                isExpanded: true,
                icon: const Icon(Icons.arrow_drop_down, size: 20),
                items: [
                  const DropdownMenuItem(
                    value: 'all',
                    child: Text(
                      'All Boards (সকল বোর্ড)',
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  ...boards.map(
                    (b) => DropdownMenuItem(
                      value: b.id,
                      child: Text(b.code, overflow: TextOverflow.ellipsis),
                    ),
                  ),
                ],
                onChanged: (val) {
                  if (val != null) {
                    setState(() {
                      _selectedBoard = val;
                      _isLoading = true;
                    });
                    _loadData();
                  }
                },
              ),
            ),
          ),
        ),
        const SizedBox(width: 10),

        // Exam Type Dropdown
        Expanded(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF1E2640) : Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.grey.withValues(alpha: 0.2)),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: _selectedExamType,
                isExpanded: true,
                icon: const Icon(Icons.arrow_drop_down, size: 20),
                items: const [
                  DropdownMenuItem(
                    value: 'all',
                    child: Text(
                      'All Types (সব ধরন)',
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  DropdownMenuItem(
                    value: 'fullLength',
                    child: Text(
                      'Full-Length Mock',
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  DropdownMenuItem(
                    value: 'topicWise',
                    child: Text(
                      'Topic-Wise Test',
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  DropdownMenuItem(
                    value: 'timed',
                    child: Text(
                      'Timed Challenge',
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  DropdownMenuItem(
                    value: 'practice',
                    child: Text(
                      'Practice Mode',
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  DropdownMenuItem(
                    value: 'dailyPractice',
                    child: Text(
                      'Daily Practice',
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  DropdownMenuItem(
                    value: 'diagnostic',
                    child: Text(
                      'Diagnostic Test',
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  DropdownMenuItem(
                    value: 'finalAssessment',
                    child: Text(
                      'Final Assessment',
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
                onChanged: (val) {
                  if (val != null) {
                    setState(() {
                      _selectedExamType = val;
                      _isLoading = true;
                    });
                    _loadData();
                  }
                },
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTestCard(MockTestMetadata test, bool isDark) {
    final board = MockTestRegistry.instance.getBoard(test.boardId);
    final lastAttempt = _latestAttempts[test.id];

    return Card(
      margin: const EdgeInsets.only(bottom: 14),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top badges
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.electricBlue.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    board.code,
                    style: GoogleFonts.inter(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: AppColors.electricBlue,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: test.negativeMarkingFactor > 0
                        ? Colors.redAccent.withValues(alpha: 0.12)
                        : Colors.green.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    test.negativeMarkingFactor > 0
                        ? 'Negative: -${test.negativeMarkingFactor}'
                        : 'No Negative Mark',
                    style: GoogleFonts.inter(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: test.negativeMarkingFactor > 0
                          ? Colors.redAccent
                          : Colors.green,
                    ),
                  ),
                ),
                const Spacer(),
                const Icon(Icons.timer_outlined, size: 14, color: Colors.grey),
                const SizedBox(width: 4),
                Text(
                  '${test.durationMinutes} min',
                  style: GoogleFonts.inter(fontSize: 12, color: Colors.grey),
                ),
              ],
            ),
            const SizedBox(height: 10),

            // Title
            Text(
              test.titleEn,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 15,
                fontWeight: FontWeight.w800,
              ),
            ),
            if (test.titleBn.isNotEmpty) ...[
              const SizedBox(height: 2),
              Text(
                test.titleBn,
                style: GoogleFonts.hindSiliguri(
                  fontSize: 13,
                  color: AppColors.electricBlue,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
            const SizedBox(height: 8),

            // Description
            Text(
              test.descriptionEn,
              style: GoogleFonts.inter(
                fontSize: 12,
                color: isDark ? Colors.white70 : Colors.black87,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 12),

            // Marks and questions
            Row(
              children: [
                _buildChipInfo(
                  Icons.help_outline_rounded,
                  '${test.questionCount} Questions',
                ),
                const SizedBox(width: 12),
                _buildChipInfo(
                  Icons.grade_outlined,
                  '${test.totalMarks} Marks (Pass: ${test.passMarks})',
                ),
              ],
            ),
            const Divider(height: 20),

            // Bottom action row
            Row(
              children: [
                if (lastAttempt != null)
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Previous Best:',
                          style: GoogleFonts.inter(
                            fontSize: 11,
                            color: Colors.grey,
                          ),
                        ),
                        Text(
                          '${lastAttempt.percentage}% • ${lastAttempt.gradeOrBand}',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: AppColors.successGreen,
                          ),
                        ),
                      ],
                    ),
                  ),
                const Spacer(),
                if (lastAttempt != null) ...[
                  OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                    ),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => MockTestResultScreen(
                            attempt: lastAttempt,
                            testMetadata: test,
                          ),
                        ),
                      );
                    },
                    child: const Text('Review', style: TextStyle(fontSize: 13)),
                  ),
                  const SizedBox(width: 8),
                ],
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.electricBlue,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 10,
                    ),
                  ),
                  icon: const Icon(Icons.play_arrow_rounded, size: 18),
                  label: Text(
                    lastAttempt != null ? 'Retake Exam' : 'Start Exam',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => MockTestExamScreen(testMetadata: test),
                      ),
                    ).then((_) => _loadData());
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildChipInfo(IconData icon, String text) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 13, color: Colors.grey),
        const SizedBox(width: 4),
        Text(
          text,
          style: GoogleFonts.inter(
            fontSize: 12,
            color: Colors.grey,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Future<List<MockTestAttempt>> _getSafeAttempts() async {
    try {
      return await DatabaseHelper.instance.getMockTestAttempts();
    } catch (_) {
      return [];
    }
  }

  Future<Set<String>> _getSafeBookmarks() async {
    try {
      return await DatabaseHelper.instance.getBookmarkedQuestionIds();
    } catch (_) {
      return {};
    }
  }

  Widget _buildAttemptsHistoryTab(bool isDark) {
    return FutureBuilder<List<MockTestAttempt>>(
      future: _getSafeAttempts(),
      builder: (context, snapshot) {
        if (!snapshot.hasData)
          return const Center(child: CircularProgressIndicator());
        final attempts = snapshot.data ?? [];
        if (attempts.isEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.history_rounded,
                    size: 48,
                    color: Colors.grey,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'No Exam Attempts Yet',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Complete any mock test to view detailed performance metrics and history comparisons here.',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.inter(fontSize: 13, color: Colors.grey),
                  ),
                ],
              ),
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: attempts.length,
          itemBuilder: (context, idx) {
            final att = attempts[idx];
            return Card(
              margin: const EdgeInsets.only(bottom: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: ListTile(
                title: Text(
                  att.testTitle,
                  style: GoogleFonts.plusJakartaSans(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
                subtitle: Text(
                  '${att.percentage}% (${att.obtainedMarks}/${att.totalMarks} Marks) • ${att.gradeOrBand}\nDate: ${att.completedAt.toLocal().toString().split('.').first}',
                  style: GoogleFonts.inter(fontSize: 12),
                ),
                trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 16),
                onTap: () {
                  final meta = _allTests.firstWhere(
                    (t) => t.id == att.testId,
                    orElse: () => MockTestMetadata(
                      id: att.testId,
                      boardId: att.boardId,
                      category: att.category,
                      subCategory: 'General',
                      titleEn: att.testTitle,
                      titleBn: '',
                      descriptionEn: '',
                      descriptionBn: '',
                      examType: 'fullLength',
                      durationMinutes: 30,
                      totalMarks: att.totalMarks,
                      passMarks: 15,
                      questionCount:
                          att.correctCount +
                          att.incorrectCount +
                          att.unattemptedCount,
                    ),
                  );
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => MockTestResultScreen(
                        attempt: att,
                        testMetadata: meta,
                      ),
                    ),
                  );
                },
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildSavedQuestionsTab(bool isDark) {
    return FutureBuilder<Set<String>>(
      future: _getSafeBookmarks(),
      builder: (context, snapshot) {
        if (!snapshot.hasData)
          return const Center(child: CircularProgressIndicator());
        final bookmarks = snapshot.data ?? {};
        if (bookmarks.isEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.bookmark_border_rounded,
                    size: 48,
                    color: Colors.grey,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'No Bookmarked Questions',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'While taking an exam, tap the bookmark icon to save difficult questions for quick revision.',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.inter(fontSize: 13, color: Colors.grey),
                  ),
                ],
              ),
            ),
          );
        }

        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(
              '${bookmarks.length} Bookmarked Questions for Rapid Revision',
              style: GoogleFonts.plusJakartaSans(
                fontWeight: FontWeight.bold,
                fontSize: 15,
              ),
            ),
            const SizedBox(height: 12),
            ...bookmarks.map(
              (qId) => Card(
                margin: const EdgeInsets.only(bottom: 10),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                child: ListTile(
                  leading: const Icon(
                    Icons.bookmark_rounded,
                    color: AppColors.electricBlue,
                  ),
                  title: Text(
                    'Question ID: $qId',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  subtitle: const Text(
                    'Saved from Mock Examination',
                    style: TextStyle(fontSize: 12),
                  ),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete_outline_rounded, size: 20),
                    onPressed: () async {
                      await DatabaseHelper.instance.toggleQuestionBookmark(
                        qId,
                        'mock',
                      );
                      setState(() {});
                    },
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
