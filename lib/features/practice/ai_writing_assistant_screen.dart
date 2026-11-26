import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../app/theme/app_colors.dart';
import '../../core/ai/writing_evaluator_engine.dart';
import '../../core/audio/tts_service.dart';
import '../../shared/widgets/liquid_glass.dart';

class AiWritingAssistantScreen extends StatefulWidget {
  const AiWritingAssistantScreen({super.key});

  @override
  State<AiWritingAssistantScreen> createState() => _AiWritingAssistantScreenState();
}

class _AiWritingAssistantScreenState extends State<AiWritingAssistantScreen> with SingleTickerProviderStateMixin {
  WritingType _selectedType = WritingType.essay;
  final TextEditingController _promptController = TextEditingController();
  final TextEditingController _contentController = TextEditingController();
  WritingEvaluationResult? _result;
  bool _isAnalyzing = false;

  final Map<WritingType, List<Map<String, String>>> _presets = {
    WritingType.essay: [
      {
        'title': 'IELTS / O Level Discursive Essay: Technology & Education',
        'prompt': 'Some people believe that artificial intelligence will eventually replace teachers in the classroom. Discuss both views and give your own opinion.',
        'sample': 'In the contemporary era, the integration of artificial intelligence into pedagogical frameworks has ignited contentious debates. Proponents assert that automated learning systems can customize instructional pacing and democratize access to high-quality education. Conversely, skeptics emphasize that AI lacks emotional empathy, critical mentorship, and ethical guidance. Consequently, a hybrid paradigm—where digital tools augment rather than supersede human instructors—represents the most prudent pedagogical future.',
      },
      {
        'title': 'Environmental Responsibility: Individual vs Government Action',
        'prompt': 'Mitigating climate change requires immediate governmental regulation rather than individual consumer lifestyle changes. To what extent do you agree?',
        'sample': 'Climate deterioration constitutes one of the most formidable challenges facing modern civilization. While individual initiatives such as curtailing single-use plastics are commendable, substantial decarbonization requires statutory mandates on carbon emissions, subsidies for renewable infrastructure, and strict industrial regulations. Therefore, governmental intervention remains the primary imperative.',
      },
    ],
    WritingType.summary: [
      {
        'title': 'Cambridge O Level 1123 / IGCSE Summary: Global Digital Nuance',
        'prompt': 'Summarize the advantages and cognitive drawbacks of digital communication based on the reading passage. Write between 150 and 180 words.',
        'sample': 'Communication has transformed from protracted postal letters to instantaneous satellite messages, accelerating global collaboration. However, digital correspondence strips away prosodic cues such as vocal pitch and facial micro-expressions. Consequently, empathetic communication skills remain indispensable to prevent emotional ambiguity in virtual interaction.',
      },
    ],
    WritingType.letter: [
      {
        'title': 'Formal Letter: Academic Library Weekend Hours Request',
        'prompt': 'Write a formal letter to your municipal educational officer requesting extended weekend opening hours for the district library.',
        'sample': 'Dear Municipal Education Officer,\n\nI am writing to respectfully petition for the extension of weekend operating hours at the central district library. For secondary candidates preparing for impending Cambridge examinations, access to tranquil study spaces and reference collections is indispensable. Currently, closing at midday on Saturdays severely curtails revision schedules.\n\nYours sincerely,\n[Candidate Name]',
      },
    ],
    WritingType.report: [
      {
        'title': 'Cambridge Report: School Science Laboratory Upgrades',
        'prompt': 'Write a report for your school governing board investigating the current state of science laboratories and recommending improvements.',
        'sample': 'To: The School Governing Board\nFrom: Head of Student Academic Affairs\nDate: 5 November 2026\nSubject: Assessment and Recommendations for Science Laboratories\n\n1. Executive Summary\nThis report evaluates the current infrastructure of the secondary physics and chemistry laboratories. While recent hardware acquisitions are commendable, safety equipment requires immediate refurbishment.\n\n2. Key Findings\nVentilation systems in the main chemistry lab operate below acceptable standards...\n\n3. Recommendations\nAllocate emergency funds for modern fume extraction hoods.',
      },
    ],
    WritingType.paragraph: [
      {
        'title': 'Paragraph: The Socio-Economic Significance of the Sundarbans',
        'prompt': 'Write a cohesive analytical paragraph on how the Sundarbans protects coastal livelihoods in Bangladesh.',
        'sample': 'The Sundarbans mangrove forest functions as an indispensable ecological shield against violent meteorological phenomena in the Bengal Basin. Its intricate aerial roots diminish storm surge kinetic energy, shielding vulnerable coastal inhabitants while sequestering substantial blue carbon.',
      },
    ],
    WritingType.academicResearch: [
      {
        'title': 'Abstract & Methodology: Renewable Microgrids',
        'prompt': 'Draft an academic research abstract examining decentralized solar microgrids in rural riverine communities.',
        'sample': 'Decentralized renewable microgrids present a feasible solution to rural electrification in deltaic environments. This study investigates the thermodynamic efficiency and financial sustainability of community-managed solar grids, demonstrating a 34% reduction in reliance on diesel generators.',
      },
    ],
  };

  @override
  void initState() {
    super.initState();
    _loadPreset(0);
  }

  void _loadPreset(int index) {
    final list = _presets[_selectedType] ?? [];
    if (list.isNotEmpty && index < list.length) {
      final item = list[index];
      setState(() {
        _promptController.text = item['prompt'] ?? '';
        _contentController.text = item['sample'] ?? '';
        _result = null;
      });
    }
  }

  void _runEvaluation() {
    final text = _contentController.text.trim();
    if (text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter or paste your written text first!')),
      );
      return;
    }

    setState(() => _isAnalyzing = true);

    Future.delayed(const Duration(milliseconds: 400), () {
      final evaluation = WritingEvaluatorEngine.instance.evaluate(
        text: text,
        type: _selectedType,
        promptTitle: _promptController.text,
      );

      if (mounted) {
        setState(() {
          _result = evaluation;
          _isAnalyzing = false;
        });
      }
    });
  }

  @override
  void dispose() {
    _promptController.dispose();
    _contentController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final words = _contentController.text.trim().isEmpty
        ? 0
        : _contentController.text.trim().split(RegExp(r'\s+')).length;

    return GlassScaffold(
      appBar: GlassAppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'AI Writing Assistant & Evaluator',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold, fontSize: 17),
            ),
            Text(
              'Essay • Summary • Letter • Report • IELTS & O/A Level Rubrics',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.inter(fontSize: 10.5, color: AppColors.electricBlue),
            ),
          ],
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. Writing Format Type Selector
            Text(
              'Select Writing Genre / পরীক্ষার বিষয় নির্বাচন করুন:',
              style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold, fontSize: 14),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _buildTypeChip('Essay', WritingType.essay),
                _buildTypeChip('Summary (1123)', WritingType.summary),
                _buildTypeChip('Formal Letter', WritingType.letter),
                _buildTypeChip('Report Writing', WritingType.report),
                _buildTypeChip('Paragraph', WritingType.paragraph),
                _buildTypeChip('Academic Research', WritingType.academicResearch),
              ],
            ),
            const SizedBox(height: 14),

            // 2. Exam Prompt & Preset Selector Card
            GlassCard(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          'Prompt & Task Question',
                          style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold, fontSize: 14, color: AppColors.electricBlue),
                        ),
                      ),
                      TextButton.icon(
                        icon: const Icon(Icons.auto_awesome, size: 16),
                        label: const Text('Load Sample', style: TextStyle(fontSize: 12)),
                        onPressed: () => _loadPreset(0),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  TextField(
                    controller: _promptController,
                    decoration: InputDecoration(
                      hintText: 'Enter assignment prompt or exam topic...',
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      isDense: true,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // 3. Draft Editor with Real-Time Word Count & Cambridge Limit Gauge
            GlassCard(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          'Your Written Text / আপনার খসড়া রচনা:',
                          style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold, fontSize: 14),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: _getWordCountColor(words).withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          '$words Words',
                          style: GoogleFonts.inter(fontWeight: FontWeight.bold, fontSize: 12, color: _getWordCountColor(words)),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _contentController,
                    maxLines: 8,
                    onChanged: (_) => setState(() {}),
                    decoration: InputDecoration(
                      hintText: 'Type or paste your essay, letter, report, or summary draft here...',
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                      contentPadding: const EdgeInsets.all(14),
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.electricBlue,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      icon: _isAnalyzing
                          ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                          : const Icon(Icons.analytics_rounded),
                      label: Text(
                        _isAnalyzing ? 'Analyzing Grammar, Lexis & Coherence...' : 'Evaluate Writing with AI (যাচাই করুন)',
                        style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold, fontSize: 15),
                      ),
                      onPressed: _isAnalyzing ? null : _runEvaluation,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),

            // 4. Evaluation Scorecard & Rubrics Result (If generated)
            if (_result != null) ...[
              _buildEvaluationScorecard(_result!, isDark),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildTypeChip(String label, WritingType type) {
    final isSelected = _selectedType == type;
    return ChoiceChip(
      showCheckmark: false,
      label: Text(label),
      selected: isSelected,
      selectedColor: AppColors.electricBlue,
      labelStyle: TextStyle(
        color: isSelected ? Colors.white : null,
        fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
        fontSize: 12,
      ),
      onSelected: (_) {
        setState(() {
          _selectedType = type;
        });
        _loadPreset(0);
      },
    );
  }

  Color _getWordCountColor(int words) {
    if (_selectedType == WritingType.summary) {
      if (words > 180) return AppColors.errorRed;
      if (words >= 150) return AppColors.successGreen;
      return AppColors.warningOrange;
    }
    if (words >= 250) return AppColors.successGreen;
    if (words >= 150) return AppColors.electricBlue;
    return AppColors.warningOrange;
  }

  Widget _buildEvaluationScorecard(WritingEvaluationResult res, bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Top Master Grade Banner
        GlassCard(
          enableBlur: true,
          tintColor: AppColors.electricBlue,
          child: Row(
            children: [
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(colors: [AppColors.electricBlue, AppColors.softViolet]),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'Band',
                      style: GoogleFonts.inter(color: Colors.white70, fontSize: 10, fontWeight: FontWeight.bold),
                    ),
                    Text(
                      '${res.overallBand}',
                      style: GoogleFonts.plusJakartaSans(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w900),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 8,
                      runSpacing: 4,
                      children: [
                        Text(
                          'Cambridge Grade: ${res.grade}',
                          style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w800, fontSize: 16),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: AppColors.successGreen.withValues(alpha: 0.16),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text('${res.scoreOutOf25}/25 Marks', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11, color: AppColors.successGreen)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Target CEFR: ${res.estimatedCefr} • AWL Lexis: ${res.academicWordCount} words',
                      style: GoogleFonts.inter(fontSize: 12, color: AppColors.electricBlue, fontWeight: FontWeight.w600),
                    ),
                    Text(
                      'Lexical Diversity: ${(res.lexicalDiversity * 100).round()}% TTR • Readability: ${res.readabilityScore}',
                      style: GoogleFonts.inter(fontSize: 11),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // 4-Pillar Grid Score breakdown
        LayoutBuilder(
          builder: (context, constraints) {
            final isSmall = constraints.maxWidth < 360;
            return GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              childAspectRatio: isSmall ? 1.9 : 2.1,
              children: [
                _buildPillarTile('Task Achievement', '${res.taskAchievementScore}/9.0', Icons.task_alt_rounded, AppColors.electricBlue),
                _buildPillarTile('Coherence & Flow', '${res.coherenceCohesionScore}/9.0', Icons.alt_route_rounded, AppColors.softViolet),
                _buildPillarTile('Lexical Resource', '${res.lexicalResourceScore}/9.0', Icons.auto_stories_rounded, AppColors.successGreen),
                _buildPillarTile('Grammar & Accuracy', '${res.grammarAccuracyScore}/9.0', Icons.spellcheck_rounded, AppColors.warningOrange),
              ],
            );
          },
        ),
        const SizedBox(height: 16),

        // Bengali Guidance & Examiner Advice
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.electricBlue.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.electricBlue.withValues(alpha: 0.25)),
          ),
          child: Text(
            res.bengaliGuidance,
            style: GoogleFonts.hindSiliguri(fontSize: 13.5, height: 1.5, fontWeight: FontWeight.w500),
          ),
        ),
        const SizedBox(height: 16),

        // Flagged Issues (Grammar, Register, Word Count)
        if (res.issues.isNotEmpty) ...[
          Text(
            'Identified Weaknesses & Issues (${res.issues.length})',
            style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold, fontSize: 16),
          ),
          const SizedBox(height: 8),
          ...res.issues.map((issue) {
            return Card(
              margin: const EdgeInsets.only(bottom: 10),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.warning_amber_rounded, color: AppColors.warningOrange, size: 20),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            issue.title,
                            style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold, fontSize: 13.5),
                          ),
                        ),
                        Chip(
                          visualDensity: VisualDensity.compact,
                          label: Text(issue.category, style: const TextStyle(fontSize: 10)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(issue.description, style: GoogleFonts.inter(fontSize: 12.5)),
                    const SizedBox(height: 4),
                    Text(
                      'বাংলা সমাধান: ${issue.bengaliHint}',
                      style: GoogleFonts.hindSiliguri(fontSize: 12, color: AppColors.electricBlue, fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
              ),
            );
          }),
          const SizedBox(height: 14),
        ],

        // Lexical Resource Upgrades (C1/C2 Alternatives)
        if (res.vocabularyUpgrades.isNotEmpty) ...[
          Text(
            'Vocabulary Elevation Suggestions (C1/C2 Replacements)',
            style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold, fontSize: 16),
          ),
          const SizedBox(height: 8),
          ...res.vocabularyUpgrades.map((up) {
            return Card(
              margin: const EdgeInsets.only(bottom: 10),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        Text('Original: ', style: GoogleFonts.inter(fontSize: 12, color: Colors.grey)),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(color: AppColors.errorRed.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(6)),
                          child: Text(up.original, style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold, color: AppColors.errorRed, fontSize: 12)),
                        ),
                        const Icon(Icons.arrow_forward_rounded, size: 14),
                        ...up.alternatives.take(3).map((alt) {
                          return ActionChip(
                            visualDensity: VisualDensity.compact,
                            label: Text(alt, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.successGreen)),
                            onPressed: () {
                              Clipboard.setData(ClipboardData(text: alt));
                              ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Copied "$alt" to clipboard!')));
                            },
                          );
                        }),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(up.contextNoteBn, style: GoogleFonts.hindSiliguri(fontSize: 12, color: AppColors.electricBlue)),
                  ],
                ),
              ),
            );
          }),
          const SizedBox(height: 14),
        ],

        // Model Revision Box with TTS Read-Aloud
        Card(
          color: AppColors.softViolet.withValues(alpha: 0.08),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        'Elevated Model Revision (উন্নত সংস্করণ)',
                        style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold, fontSize: 15, color: AppColors.softViolet),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.volume_up_rounded, color: AppColors.softViolet),
                      tooltip: 'Listen to native pronunciation',
                      onPressed: () => TtsService.instance.speak(res.modelRevision),
                    ),
                    IconButton(
                      icon: const Icon(Icons.copy_rounded, color: AppColors.softViolet, size: 20),
                      tooltip: 'Copy revision',
                      onPressed: () {
                        Clipboard.setData(ClipboardData(text: res.modelRevision));
                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Model revision copied!')));
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  res.modelRevision,
                  style: GoogleFonts.inter(fontSize: 13, height: 1.5, fontStyle: FontStyle.italic),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPillarTile(String title, String score, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withValues(alpha: 0.2)),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 22),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(score, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: color)),
                ),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(title, style: const TextStyle(fontSize: 11)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
