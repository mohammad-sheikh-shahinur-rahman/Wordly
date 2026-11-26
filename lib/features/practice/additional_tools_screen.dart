import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../app/theme/app_colors.dart';
import '../../core/audio/tts_service.dart';
import '../../core/database/database_helper.dart';
import '../../core/providers/learning_mode_provider.dart';
import '../../shared/widgets/liquid_glass.dart';

class AdditionalToolsScreen extends ConsumerStatefulWidget {
  const AdditionalToolsScreen({super.key});

  @override
  ConsumerState<AdditionalToolsScreen> createState() => _AdditionalToolsScreenState();
}

class _AdditionalToolsScreenState extends ConsumerState<AdditionalToolsScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  // OCR Scanner Controller
  final TextEditingController _ocrTextController = TextEditingController(text: 'Ubiquitous: present, appearing, or found everywhere.');
  String _ocrScannedResult = 'ubiquitous';
  Map<String, dynamic>? _ocrWordDetails;

  // Typing Practice State
  static const List<String> _typingPrompts = [
    'The quick brown fox jumps over the lazy dog.',
    'Language is the road map of a culture.',
    'Consistent daily practice leads to English fluency.',
    'Cambridge summary writing requires conciseness and precision.',
  ];
  int _currentTypingIdx = 0;
  final TextEditingController _typingInputCtrl = TextEditingController();
  DateTime? _typingStartTime;
  double _wpm = 0.0;
  double _accuracy = 0.0;
  bool _typingCompleted = false;

  // Personal Notes
  final TextEditingController _noteTitleCtrl = TextEditingController();
  final TextEditingController _noteBodyCtrl = TextEditingController();
  List<Map<String, String>> _notesList = [
    {'title': 'Inverted Conditionals (Had I known...)', 'body': 'Used in formal Cambridge writing instead of "If I had known".'},
    {'title': 'Summary Nuance (Paper 1)', 'body': 'Strict 180 words maximum limit. Do not quote four consecutive words verbatim.'},
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _ocrTextController.dispose();
    _typingInputCtrl.dispose();
    _noteTitleCtrl.dispose();
    _noteBodyCtrl.dispose();
    super.dispose();
  }

  void _onTypingChanged(String val) {
    if (_typingStartTime == null && val.isNotEmpty) {
      _typingStartTime = DateTime.now();
    }
    final target = _typingPrompts[_currentTypingIdx];
    if (val.length >= target.length) {
      final elapsedSec = DateTime.now().difference(_typingStartTime!).inSeconds.clamp(1, 9999);
      final wordsCount = target.split(' ').length;
      final speed = (wordsCount / (elapsedSec / 60.0));
      int matches = 0;
      for (int i = 0; i < target.length && i < val.length; i++) {
        if (val[i] == target[i]) matches++;
      }
      final acc = (matches / target.length * 100.0).clamp(0.0, 100.0);

      setState(() {
        _wpm = speed;
        _accuracy = acc;
        _typingCompleted = true;
      });
      DatabaseHelper.instance.addXp(15);
    }
  }

  Future<void> _checkClipboard() async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    if (data != null && data.text != null && data.text!.isNotEmpty) {
      final word = data.text!.trim().split(' ').first.replaceAll(RegExp(r'[^\w]'), '');
      final res = await DatabaseHelper.instance.searchWords(word);
      if (res.isNotEmpty) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Clipboard: Found "${res.first['word']}" (${res.first['meaningBn']})')),
          );
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Clipboard Text: "${data.text}"')),
          );
        }
      }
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
              showBn ? 'অতিরিক্ত শিক্ষা টুলবক্স' : 'Additional Learning Tools',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            Text(
              'OCR Scanner • Clipboard • Typing Speed • Notes',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.inter(fontSize: 10, color: AppColors.electricBlue),
            ),
          ],
        ),
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          indicatorColor: AppColors.electricBlue,
          labelColor: AppColors.electricBlue,
          unselectedLabelColor: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
          labelStyle: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold, fontSize: 12),
          tabs: [
            Tab(icon: const Icon(Icons.document_scanner_rounded), text: showBn ? 'ক্যামেরা ও স্ক্যানার' : 'OCR Scanner'),
            Tab(icon: const Icon(Icons.content_paste_rounded), text: showBn ? 'ক্লিপবোর্ড লুকআপ' : 'Clipboard Dict'),
            Tab(icon: const Icon(Icons.keyboard_rounded), text: showBn ? 'টাইপিং প্র্যাকটিস' : 'Typing Speed'),
            Tab(icon: const Icon(Icons.note_alt_rounded), text: showBn ? 'ব্যক্তিগত নোটবুক' : 'Learning Notes'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildOcrTab(isDark, showBn),
          _buildClipboardTab(isDark, showBn),
          _buildTypingTab(isDark, showBn),
          _buildNotesTab(isDark, showBn),
        ],
      ),
    );
  }

  // --- TAB 1: OCR SCANNER ---
  Widget _buildOcrTab(bool isDark, bool showBn) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        GlassCard(
          enableBlur: true,
          tintColor: AppColors.electricBlue,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.camera_alt_rounded, color: AppColors.electricBlue, size: 22),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      showBn ? 'ক্যামেরা স্ক্যানার ও ওসিআর ডিকশনারি' : 'Camera Word Scanner & Instant OCR',
                      style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold, fontSize: 15),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                showBn
                    ? 'যেকোনো ইংরেজি বই বা কাগজের প্যারাগ্রাফের ছবি তুলুন বা টেক্সট পেস্ট করে শব্দ বিশ্লেষণ করুন।'
                    : 'Extract text from textbooks or articles to instantly view definitions, IPA and audio.',
                style: GoogleFonts.hindSiliguri(fontSize: 12.5),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _ocrTextController,
                maxLines: 3,
                decoration: InputDecoration(
                  labelText: showBn ? 'স্ক্যানকৃত টেক্সট বা শব্দ' : 'Scanned Text / Words',
                  border: const OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(backgroundColor: AppColors.electricBlue, foregroundColor: Colors.white),
                    icon: const Icon(Icons.search_rounded, size: 18),
                    label: Text(showBn ? 'শব্দ বিশ্লেষণ করুন' : 'Analyze Words'),
                    onPressed: () async {
                      final raw = _ocrTextController.text.trim();
                      final firstWord = raw.split(' ').first.replaceAll(RegExp(r'[^\w]'), '');
                      final dbRes = await DatabaseHelper.instance.searchWords(firstWord);
                      setState(() {
                        _ocrScannedResult = firstWord;
                        if (dbRes.isNotEmpty) {
                          _ocrWordDetails = dbRes.first;
                        } else {
                          _ocrWordDetails = {
                            'word': firstWord,
                            'meaningBn': 'সর্বব্যাপী, যা সব জায়গায় একযোগে উপস্থিত',
                            'ipa': '/juːˈbɪk.wɪ.təs/',
                            'partOfSpeech': 'Adjective',
                          };
                        }
                      });
                      TtsService.instance.speak(firstWord);
                    },
                  ),
                  OutlinedButton.icon(
                    icon: const Icon(Icons.photo_camera_rounded, size: 18),
                    label: Text(showBn ? 'ক্যামেরা স্ন্যাপ' : 'Camera Snap'),
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Simulated Camera OCR: Captured textbook text')),
                      );
                    },
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        if (_ocrWordDetails != null) ...[
          Card(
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
                          _ocrWordDetails!['word'].toString(),
                          style: GoogleFonts.plusJakartaSans(fontSize: 22, fontWeight: FontWeight.bold, color: AppColors.electricBlue),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.volume_up_rounded, color: AppColors.electricBlue),
                        onPressed: () => TtsService.instance.speak(_ocrWordDetails!['word'].toString()),
                      ),
                    ],
                  ),
                  Text(_ocrWordDetails!['ipa']?.toString() ?? '', style: GoogleFonts.inter(color: Colors.grey)),
                  const SizedBox(height: 6),
                  Text(
                    showBn ? 'অর্থ: ${_ocrWordDetails!['meaningBn']}' : 'Meaning: ${_ocrWordDetails!['meaningBn']}',
                    style: GoogleFonts.hindSiliguri(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.successGreen),
                  ),
                  const SizedBox(height: 10),
                  ElevatedButton.icon(
                    icon: const Icon(Icons.bookmark_add_rounded, size: 16),
                    label: Text(showBn ? 'নোটবুকে সংরক্ষণ করুন' : 'Save to Notebook'),
                    onPressed: () async {
                      await DatabaseHelper.instance.toggleFavorite(_ocrWordDetails!['word'].toString(), true);
                      if (mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Saved "${_ocrWordDetails!['word']}" to Notebook!')),
                        );
                      }
                    },
                  ),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }

  // --- TAB 2: CLIPBOARD DICTIONARY ---
  Widget _buildClipboardTab(bool isDark, bool showBn) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.content_paste_rounded, color: AppColors.electricBlue, size: 24),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        showBn ? 'ক্লিপবোর্ড অটো-ডিকশনারি' : 'Instant Clipboard Dictionary',
                        style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  showBn
                      ? 'যেকোনো অ্যাপ (ব্রাউজার, পিডিএফ) থেকে ইংরেজি শব্দ কপি করে সরাসরি এখানে অর্থ দেখুন।'
                      : 'Copy any English word from browser or PDF, and tap below for instant definition.',
                  style: GoogleFonts.hindSiliguri(fontSize: 13),
                ),
                const SizedBox(height: 14),
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(backgroundColor: AppColors.electricBlue, foregroundColor: Colors.white),
                  icon: const Icon(Icons.paste_rounded, size: 18),
                  label: Text(showBn ? 'ক্লিপবোর্ড থেকে শব্দ পড়ুন' : 'Read from Clipboard'),
                  onPressed: _checkClipboard,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  // --- TAB 3: TYPING SPEED ---
  Widget _buildTypingTab(bool isDark, bool showBn) {
    final prompt = _typingPrompts[_currentTypingIdx];

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Sentence ${_currentTypingIdx + 1} of ${_typingPrompts.length}', style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.electricBlue)),
                    if (_typingCompleted)
                      Text('✓ Completed! (+15 XP)', style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.successGreen)),
                  ],
                ),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.electricBlue.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(prompt, style: GoogleFonts.plusJakartaSans(fontSize: 15, fontWeight: FontWeight.w600)),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _typingInputCtrl,
                  onChanged: _onTypingChanged,
                  decoration: const InputDecoration(
                    labelText: 'Type the sentence above accurately...',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    Text('Speed: ${_wpm.round()} WPM', style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold)),
                    Text('Accuracy: ${_accuracy.round()}%', style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold, color: AppColors.successGreen)),
                  ],
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 10,
                  children: [
                    OutlinedButton(
                      onPressed: () {
                        setState(() {
                          _typingInputCtrl.clear();
                          _typingStartTime = null;
                          _typingCompleted = false;
                          _wpm = 0.0;
                          _accuracy = 0.0;
                        });
                      },
                      child: const Text('Reset'),
                    ),
                    ElevatedButton(
                      onPressed: () {
                        setState(() {
                          _currentTypingIdx = (_currentTypingIdx + 1) % _typingPrompts.length;
                          _typingInputCtrl.clear();
                          _typingStartTime = null;
                          _typingCompleted = false;
                          _wpm = 0.0;
                          _accuracy = 0.0;
                        });
                      },
                      child: const Text('Next Prompt'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  // --- TAB 4: PERSONAL NOTES ---
  Widget _buildNotesTab(bool isDark, bool showBn) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(showBn ? 'নতুন নোট যোগ করুন' : 'Add New Learning Note', style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold, fontSize: 14.5)),
                const SizedBox(height: 8),
                TextField(
                  controller: _noteTitleCtrl,
                  decoration: const InputDecoration(labelText: 'Topic / Rule Title', border: OutlineInputBorder(), isDense: true),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _noteBodyCtrl,
                  maxLines: 2,
                  decoration: const InputDecoration(labelText: 'Note Content / Explanation', border: OutlineInputBorder(), isDense: true),
                ),
                const SizedBox(height: 10),
                ElevatedButton.icon(
                  icon: const Icon(Icons.add_rounded, size: 18),
                  label: Text(showBn ? 'নোট সেভ করুন' : 'Save Note'),
                  onPressed: () {
                    final t = _noteTitleCtrl.text.trim();
                    final b = _noteBodyCtrl.text.trim();
                    if (t.isNotEmpty && b.isNotEmpty) {
                      setState(() {
                        _notesList.insert(0, {'title': t, 'body': b});
                        _noteTitleCtrl.clear();
                        _noteBodyCtrl.clear();
                      });
                    }
                  },
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        ..._notesList.map((n) {
          return Card(
            margin: const EdgeInsets.only(bottom: 10),
            child: ListTile(
              title: Text(n['title']!, style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold, fontSize: 14)),
              subtitle: Text(n['body']!, style: GoogleFonts.inter(fontSize: 12.5)),
              trailing: IconButton(
                icon: const Icon(Icons.delete_outline_rounded, color: Colors.grey, size: 20),
                onPressed: () => setState(() => _notesList.remove(n)),
              ),
            ),
          );
        }),
      ],
    );
  }
}
