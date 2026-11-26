import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../app/theme/app_colors.dart';
import '../../core/audio/tts_service.dart';
import '../../core/database/database_helper.dart';
import '../../shared/widgets/liquid_glass.dart';
import 'gutendex_book_library_screen.dart';

class DigitalLibraryScreen extends StatefulWidget {
  const DigitalLibraryScreen({super.key});

  @override
  State<DigitalLibraryScreen> createState() => _DigitalLibraryScreenState();
}

class _DigitalLibraryScreenState extends State<DigitalLibraryScreen> {
  int _selectedCategoryIndex = 0;
  int _selectedArticleIndex = 0;
  bool _isLoading = true;
  List<dynamic> _passages = [];

  final List<String> _categories = [
    'All Library',
    'Cambridge O/A Level',
    'Science & Nature',
    'Literature & Classics',
    'Global News & Opinion',
  ];

  // Quick dictionary cache for instant tap-to-define lookup
  final Map<String, Map<String, String>> _quickDictionary = {
    'communication': {
      'ipa': '/kəˌmjuː.nɪˈkeɪ.ʃən/',
      'pos': 'noun',
      'meaningBn': 'যোগাযোগ, ভাববিনিময়',
      'def':
          'The imparting or exchanging of information by speaking, writing, or using another medium.',
    },
    'revolutionary': {
      'ipa': '/ˌrev.əˈluː.ʃən.ər.i/',
      'pos': 'adjective',
      'meaningBn': 'বৈপ্লবিক, যুগান্তকারী',
      'def': 'Involving or causing a complete or dramatic change.',
    },
    'instantaneous': {
      'ipa': '/ˌɪn.stənˈteɪ.ni.əs/',
      'pos': 'adjective',
      'meaningBn': 'তাৎক্ষণিক, মুহূর্তের মধ্যে ঘটা',
      'def': 'Occurring, done, or occurring in an instant without delay.',
    },
    'asynchronous': {
      'ipa': '/eɪˈsɪŋ.krə.nəs/',
      'pos': 'adjective',
      'meaningBn': 'অসমকালিক, ভিন্ন সময়ে ঘটিত',
      'def':
          'Not occurring at the same time, allowing communication at flexible intervals.',
    },
    'collaborate': {
      'ipa': '/kəˈlæb.ə.reɪt/',
      'pos': 'verb',
      'meaningBn': 'একত্রে কাজ করা, যৌথ উদ্যোগ নেওয়া',
      'def': 'Work jointly on an activity or project.',
    },
    'prosodic': {
      'ipa': '/prəˈsɒd.ɪk/',
      'pos': 'adjective',
      'meaningBn': 'ছন্দ ও স্বরভঙ্গি সম্পর্কিত',
      'def': 'Relating to the rhythm, stress, and intonation of speech.',
    },
    'nuance': {
      'ipa': '/ˈnjuː.ɑːns/',
      'pos': 'noun',
      'meaningBn': 'আবেগ বা অর্থের সূক্ষ্ম পার্থক্য',
      'def':
          'A subtle difference in or shade of meaning, expression, or sound.',
    },
    'indispensable': {
      'ipa': '/ˌɪn.dɪˈspen.sə.bəl/',
      'pos': 'adjective',
      'meaningBn': 'অপরিহার্য, যার কোনো বিকল্প নেই',
      'def': 'Absolutely necessary; essential and incapable of being omitted.',
    },
    'mangrove': {
      'ipa': '/ˈmæŋ.ɡrəʊv/',
      'pos': 'noun',
      'meaningBn': 'উপকূলীয় লবণাক্ত জলের বনভূমি',
      'def': 'A tree or shrub that grows in coastal saline or brackish water.',
    },
    'estuaries': {
      'ipa': '/ˈes.tʃu.ər.iz/',
      'pos': 'noun (plural)',
      'meaningBn': 'নদীমোহনা, যেখানে নদী ও সমুদ্র মেলে',
      'def':
          'The tidal mouth of a large river, where the tide meets the stream.',
    },
    'dissipate': {
      'ipa': '/ˈdɪs.ɪ.peɪt/',
      'pos': 'verb',
      'meaningBn': 'ধীরে ধীরে ছড়িয়ে দেওয়া বা দুর্বল করা',
      'def': 'Disperse, scatter, or diminish kinetic energy.',
    },
    'inundation': {
      'ipa': '/ˌɪn.ʌnˈdeɪ.ʃən/',
      'pos': 'noun',
      'meaningBn': 'প্লাবন, জলোচ্ছ্বাসে ডুবে যাওয়া',
      'def': 'An overwhelming abundance of water; a catastrophic flood.',
    },
    'anaerobic': {
      'ipa': '/ˌæn.eəˈrəʊ.bɪk/',
      'pos': 'adjective',
      'meaningBn': 'অক্সিজেনবিহীন পরিবেশ',
      'def': 'Relating to or requiring an absence of free oxygen.',
    },
    'sequester': {
      'ipa': '/sɪˈkwes.tər/',
      'pos': 'verb',
      'meaningBn': 'শোষণ করে আটকে রাখা',
      'def': 'Isolate, hide away, or trap carbon dioxide in biomass.',
    },
    'imperative': {
      'ipa': '/ɪmˈper.ə.tɪv/',
      'pos': 'noun/adj',
      'meaningBn': 'জরুরি বাধ্যবাধকতা বা অত্যাবশ্যক বিষয়',
      'def': 'Of vital importance; crucial.',
    },
  };

  @override
  void initState() {
    super.initState();
    _loadLibraryPassages();
  }

  Future<void> _loadLibraryPassages() async {
    final passages = await DatabaseHelper.instance.loadPassages();
    if (mounted) {
      setState(() {
        _passages = passages;
        _isLoading = false;
      });
    }
  }

  void _onWordTapped(String rawWord) {
    final cleanWord = rawWord.toLowerCase().replaceAll(RegExp(r'[^\w]'), '');
    if (cleanWord.isEmpty) return;

    final entry =
        _quickDictionary[cleanWord] ??
        {
          'ipa': '/$cleanWord/',
          'pos': 'word',
          'meaningBn': 'অর্থ জানতে ডিকশনারিতে অনুসন্ধান করুন',
          'def': 'Selected academic or literary vocabulary in context.',
        };

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Theme.of(context).brightness == Brightness.dark
                ? AppColors.midnightNavy.withValues(alpha: 0.95)
                : Colors.white.withValues(alpha: 0.98),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
            border: Border.all(
              color: AppColors.electricBlue.withValues(alpha: 0.3),
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          cleanWord[0].toUpperCase() + cleanWord.substring(1),
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                            color: AppColors.electricBlue,
                          ),
                        ),
                        Text(
                          '${entry['ipa']} • ${entry['pos']}',
                          style: GoogleFonts.inter(
                            fontSize: 13,
                            color: Colors.grey,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    iconSize: 32,
                    icon: const Icon(
                      Icons.volume_up_rounded,
                      color: AppColors.electricBlue,
                    ),
                    onPressed: () => TtsService.instance.speak(cleanWord),
                  ),
                ],
              ),
              const Divider(height: 20),
              Text(
                'বাংলা অর্থ:',
                style: GoogleFonts.hindSiliguri(
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                  color: AppColors.successGreen,
                ),
              ),
              Text(
                entry['meaningBn'] ?? '',
                style: GoogleFonts.hindSiliguri(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'English Definition:',
                style: GoogleFonts.plusJakartaSans(
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                  color: AppColors.softViolet,
                ),
              ),
              Text(
                entry['def'] ?? '',
                style: GoogleFonts.inter(fontSize: 13, height: 1.4),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  icon: const Icon(Icons.bookmark_add_rounded),
                  label: const Text(
                    'Add to My Personal Lexicon (নোটবুকে সংরক্ষণ)',
                  ),
                  onPressed: () {
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          'Added "$cleanWord" to Personal Vocabulary Notebook!',
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    if (_isLoading) {
      return const GlassScaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    final currentPassage = _passages.isNotEmpty
        ? _passages[_selectedArticleIndex % _passages.length]
              as Map<String, dynamic>
        : null;
    final content =
        currentPassage?['content']?.toString() ?? 'No content available';
    final rawTokens = content.split(' ');

    return GlassScaffold(
      appBar: GlassAppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'ডিজিটাল লাইব্রেরি',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.plusJakartaSans(
                fontWeight: FontWeight.bold,
                fontSize: 17,
              ),
            ),
            Text(
              'শব্দে ট্যাপ করুন • অর্থ দেখুন ও পড়ার অনুশীলন করুন',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.inter(
                fontSize: 10.5,
                color: AppColors.electricBlue,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Copyright-Free Books',
            icon: const Icon(Icons.menu_book_rounded),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const GutendexBookLibraryScreen(),
              ),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            color: AppColors.midnightNavy,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Image.asset(
                      'assets/brand/wordly-symbol-white.png',
                      width: 42,
                      height: 42,
                      fit: BoxFit.contain,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'কপিরাইট-মুক্ত ইংরেজি বই',
                          style: GoogleFonts.plusJakartaSans(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          'পাবলিক-ডোমেইন ইংরেজি বই অফলাইনে পড়ুন',
                          style: GoogleFonts.hindSiliguri(
                            color: Colors.white70,
                            fontSize: 12,
                          ),
                        ),
                        const SizedBox(height: 10),
                        FilledButton.icon(
                          onPressed: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const GutendexBookLibraryScreen(),
                            ),
                          ),
                          icon: const Icon(Icons.menu_book_rounded, size: 18),
                          label: const Text('বই খুঁজুন ও পড়ুন'),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          // 1. Library Shelf Category Selector
          SizedBox(
            height: 38,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: _categories.length,
              itemBuilder: (context, idx) {
                final isSelected = _selectedCategoryIndex == idx;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    showCheckmark: false,
                    label: Text(
                      _categories[idx],
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: isSelected
                            ? FontWeight.bold
                            : FontWeight.w500,
                      ),
                    ),
                    selected: isSelected,
                    selectedColor: AppColors.electricBlue,
                    labelStyle: TextStyle(
                      color: isSelected ? Colors.white : null,
                    ),
                    onSelected: (_) =>
                        setState(() => _selectedCategoryIndex = idx),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 12),

          // 2. Article Selection Carousel / Chips
          if (_passages.length > 1) ...[
            Text(
              'Featured Reading Materials:',
              style: GoogleFonts.plusJakartaSans(
                fontWeight: FontWeight.bold,
                fontSize: 13.5,
              ),
            ),
            const SizedBox(height: 6),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: List.generate(_passages.length, (i) {
                  final p = _passages[i] as Map<String, dynamic>;
                  final isSelected = _selectedArticleIndex == i;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ActionChip(
                      backgroundColor: isSelected
                          ? AppColors.electricBlue.withValues(alpha: 0.2)
                          : null,
                      side: isSelected
                          ? const BorderSide(
                              color: AppColors.electricBlue,
                              width: 1.5,
                            )
                          : null,
                      avatar: Icon(
                        Icons.menu_book_rounded,
                        size: 16,
                        color: isSelected
                            ? AppColors.electricBlue
                            : Colors.grey,
                      ),
                      label: Text(
                        p['title']?.toString() ?? 'Passage $i',
                        style: GoogleFonts.plusJakartaSans(
                          fontWeight: isSelected
                              ? FontWeight.bold
                              : FontWeight.normal,
                          fontSize: 12,
                        ),
                      ),
                      onPressed: () =>
                          setState(() => _selectedArticleIndex = i),
                    ),
                  );
                }),
              ),
            ),
            const SizedBox(height: 14),
          ],

          // 3. Current Reading Article Card with Interactive Tap-to-Define Words
          if (currentPassage != null)
            Card(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
              ),
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.electricBlue.withValues(
                                alpha: 0.12,
                              ),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              '${currentPassage['level']} • ${currentPassage['academicTrack'] ?? 'Academic'}',
                              style: GoogleFonts.inter(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: AppColors.electricBlue,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        IconButton(
                          icon: const Icon(
                            Icons.volume_up_rounded,
                            color: AppColors.electricBlue,
                          ),
                          tooltip: 'Listen to Native Audio',
                          onPressed: () => TtsService.instance.speak(content),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      currentPassage['title'].toString(),
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    if (currentPassage['titleBn'] != null)
                      Text(
                        currentPassage['titleBn'].toString(),
                        style: GoogleFonts.hindSiliguri(
                          fontSize: 14,
                          color: AppColors.electricBlue,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    const Divider(height: 22),

                    // Reader Helper Banner
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      margin: const EdgeInsets.only(bottom: 14),
                      decoration: BoxDecoration(
                        color: AppColors.successGreen.withValues(alpha: 0.10),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.touch_app_rounded,
                            color: AppColors.successGreen,
                            size: 18,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'যেকোনো শব্দে ট্যাপ করে উচ্চারণ, বাংলা অর্থ ও ব্যাখ্যা দেখুন।',
                              style: GoogleFonts.hindSiliguri(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                                color: AppColors.successGreen,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Interactive Words Flow
                    Wrap(
                      spacing: 4,
                      runSpacing: 4,
                      children: rawTokens.map((rawWord) {
                        final clean = rawWord
                            .replaceAll(RegExp(r'[^\w]'), '')
                            .toLowerCase();
                        final isHighlighted = _quickDictionary.containsKey(
                          clean,
                        );

                        return GestureDetector(
                          onTap: () => _onWordTapped(rawWord),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 2,
                              vertical: 2,
                            ),
                            decoration: isHighlighted
                                ? BoxDecoration(
                                    color: AppColors.electricBlue.withValues(
                                      alpha: 0.12,
                                    ),
                                    borderRadius: BorderRadius.circular(4),
                                    border: Border(
                                      bottom: BorderSide(
                                        color: AppColors.electricBlue,
                                        width: 1.5,
                                      ),
                                    ),
                                  )
                                : null,
                            child: Text(
                              '$rawWord ',
                              style: GoogleFonts.inter(
                                fontSize: 15,
                                height: 1.6,
                                fontWeight: isHighlighted
                                    ? FontWeight.w700
                                    : FontWeight.w400,
                                color: isHighlighted
                                    ? AppColors.electricBlue
                                    : null,
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),

                    const Divider(height: 24),
                    if (currentPassage['summaryBn'] != null) ...[
                      Text(
                        'বাংলা সারসংক্ষেপ:',
                        style: GoogleFonts.hindSiliguri(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: AppColors.successGreen,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        currentPassage['summaryBn'].toString(),
                        style: GoogleFonts.hindSiliguri(fontSize: 13.5),
                      ),
                    ],
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
