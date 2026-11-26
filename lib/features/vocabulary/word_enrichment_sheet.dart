import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../app/theme/app_colors.dart';
import '../../core/services/dictionary_api_service.dart';
import '../../core/services/datamuse_api_service.dart';
import '../../core/services/word_relation_service.dart';
import '../../core/audio/tts_service.dart';

/// Online vocabulary enrichment sheet — pulls extra definitions & real
/// pronunciation audio from the FREE Dictionary API (dictionaryapi.dev) and
/// synonyms / antonyms / related words / spelling suggestions from Datamuse.
/// Everything is additive: closing the sheet never disturbs offline data.
class WordEnrichmentSheet extends StatefulWidget {
  final String word;

  const WordEnrichmentSheet({super.key, required this.word});

  static Future<void> show(BuildContext context, String word) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => WordEnrichmentSheet(word: word),
    );
  }

  @override
  State<WordEnrichmentSheet> createState() => _WordEnrichmentSheetState();
}

class _WordEnrichmentSheetState extends State<WordEnrichmentSheet> {
  late String _word;
  bool _loading = true;
  bool _timedOut = false;
  DictionaryEntry? _entry;
  DatamuseBundle? _bundle;
  final AudioPlayer _audioPlayer = AudioPlayer();

  @override
  void initState() {
    super.initState();
    _word = widget.word;
    _fetchAll();
  }

  @override
  void dispose() {
    _audioPlayer.dispose();
    super.dispose();
  }

  Future<void> _fetchAll() async {
    setState(() {
      _loading = true;
      _timedOut = false;
      _entry = null;
      _bundle = null;
    });

    final results = await Future.wait<Object?>([
      _safeDictionary(),
      _safeDatamuse(),
    ]);

    if (!mounted) return;
    setState(() {
      _entry = results[0] as DictionaryEntry?;
      _bundle = results[1] as DatamuseBundle?;
      _loading = false;
      if (_entry == null && _bundle == null) _timedOut = true;
    });
  }

  Future<DictionaryEntry?> _safeDictionary() async {
    try {
      return await DictionaryApiService.instance.fetchWord(_word);
    } catch (_) {
      return null;
    }
  }

  Future<DatamuseBundle?> _safeDatamuse() async {
    try {
      final b = await WordRelationService.instance.getBundle(_word);
      return (b.synonyms.isEmpty &&
              b.antonyms.isEmpty &&
              b.related.isEmpty &&
              b.spellingSuggestions.isEmpty)
          ? null
          : b;
    } catch (_) {
      return null;
    }
  }

  Future<void> _playAudio() async {
    final url = _entry?.audioUrl ?? '';
    if (url.isEmpty) {
      TtsService.instance.speak(_word); // offline TTS fallback
      return;
    }
    try {
      await _audioPlayer.stop();
      await _audioPlayer.play(UrlSource(url));
    } catch (_) {
      TtsService.instance.speak(_word);
    }
  }

  Future<void> _lookupWord(String word) async {
    // Sheet-local lookup: switch the whole sheet to a new word.
    setState(() => _word = word.trim());
    await _fetchAll();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isDark ? const Color(0xFF161B2E) : Colors.white;

    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.85,
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 10),
          Container(
            width: 42,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey.withValues(alpha: 0.4),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '🌐 Online Word Explorer',
                        style: GoogleFonts.plusJakartaSans(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      Text(
                        'শব্দ: $_word — Free Dictionary + Datamuse',
                        style: GoogleFonts.hindSiliguri(
                          fontSize: 12,
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close_rounded),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          Flexible(
            child: _loading
                ? const Padding(
                    padding: EdgeInsets.all(40),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        CircularProgressIndicator(),
                        SizedBox(height: 12),
                        Text(
                          'Loading online dictionary data...',
                          style: TextStyle(fontSize: 12, color: Colors.grey),
                        ),
                      ],
                    ),
                  )
                : ListView(
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
                    shrinkWrap: true,
                    children: [
                      if (_timedOut)
                        _buildNotice(
                          'অনলাইনে শব্দটি পাওয়া যায়নি — নেটওয়ার্ক না থাকলে অফলাইন কার্ডের ডেটাই যথেষ্ট।',
                          isDark,
                        ),
                      if (_entry != null)
                        ..._buildDictionarySection(_entry!, isDark),
                      if (_bundle != null)
                        ..._buildDatamuseSection(_bundle!, isDark),
                      const SizedBox(height: 10),
                      Text(
                        'APIs: dictionaryapi.dev (free) & api.datamuse.com (key ছাড়া) — এগুলো শুধু অনুশীলনের অতিরিক্ত তথ্য, মূল অফলাইন কনটেন্ট অপরিবর্তিত থাকে।',
                        style: GoogleFonts.hindSiliguri(
                          fontSize: 11,
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildDictionarySection(DictionaryEntry entry, bool isDark) {
    return [
      Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  entry.word,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                    color: AppColors.electricBlue,
                  ),
                ),
                if (entry.phonetic.isNotEmpty)
                  Text(
                    entry.phonetic,
                    style: GoogleFonts.inter(fontSize: 14, color: Colors.grey),
                  ),
              ],
            ),
          ),
          IconButton(
            iconSize: 30,
            icon: const Icon(
              Icons.record_voice_over_rounded,
              color: AppColors.electricBlue,
            ),
            tooltip: 'Real pronunciation audio',
            onPressed: _playAudio,
          ),
        ],
      ),
      const SizedBox(height: 8),
      ...entry.meanings.map((m) => _buildMeaningCard(m, isDark)),
    ];
  }

  Widget _buildMeaningCard(DictionaryMeaning m, bool isDark) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isDark
            ? const Color(0xFF1E2640)
            : Colors.grey.withValues(alpha: 0.07),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            m.partOfSpeech,
            style: GoogleFonts.inter(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: AppColors.softViolet,
              fontStyle: FontStyle.italic,
            ),
          ),
          const SizedBox(height: 6),
          ...m.definitions
              .where((d) => d.definition.isNotEmpty)
              .take(3)
              .map(
                (d) => Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Text(
                    '• ${d.definition}',
                    style: GoogleFonts.inter(fontSize: 13, height: 1.4),
                  ),
                ),
              ),
          if (m.synonyms.isNotEmpty)
            _buildWordChipsRow(
              'Synonyms:',
              m.synonyms,
              AppColors.successGreen,
              isDark,
            ),
          if (m.antonyms.isNotEmpty)
            _buildWordChipsRow(
              'Antonyms:',
              m.antonyms,
              AppColors.warningOrange,
              isDark,
            ),
        ],
      ),
    );
  }

  List<Widget> _buildDatamuseSection(DatamuseBundle b, bool isDark) {
    final widgets = <Widget>[];
    widgets.add(const SizedBox(height: 4));
    widgets.add(
      Text(
        'Synonym Bank & Related Words (IELTS Writing Paraphrase সহায়ক)',
        style: GoogleFonts.plusJakartaSans(
          fontSize: 13,
          fontWeight: FontWeight.bold,
          color: AppColors.electricBlue,
        ),
      ),
    );
    widgets.add(const SizedBox(height: 10));

    if (b.synonyms.isNotEmpty) {
      widgets.add(
        _buildWordChipsFlow(
          'Synonyms',
          b.synonyms,
          AppColors.successGreen,
          isDark,
        ),
      );
    }
    if (b.antonyms.isNotEmpty) {
      widgets.add(
        _buildWordChipsFlow(
          'Antonyms',
          b.antonyms,
          AppColors.warningOrange,
          isDark,
        ),
      );
    }
    if (b.related.isNotEmpty) {
      widgets.add(
        _buildWordChipsFlow(
          'Related / Topic words',
          b.related,
          AppColors.electricBlue,
          isDark,
        ),
      );
    }
    final spellingRes = b.spellingSuggestions;
    if (spellingRes.isNotEmpty &&
        spellingRes.first.word.toLowerCase() != _word.toLowerCase()) {
      widgets.add(
        _buildWordChipsFlow(
          'Did you mean?',
          spellingRes,
          AppColors.softViolet,
          isDark,
        ),
      );
    }
    if (b.synonyms.isEmpty && b.antonyms.isEmpty && b.related.isEmpty) {
      widgets.add(
        _buildNotice('Datamuse-এ এই শব্দের তথ্য পাওয়া যায়নি।', isDark),
      );
    }
    return widgets;
  }

  Widget _buildWordChipsFlow(
    String title,
    List<DatamuseWord> words,
    Color color,
    bool isDark,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: GoogleFonts.inter(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: Colors.grey,
            ),
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: words.take(12).map((dw) {
              return GestureDetector(
                onTap: () => _lookupWord(dw.word),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: color.withValues(alpha: 0.35)),
                  ),
                  child: Text(
                    dw.word,
                    style: GoogleFonts.inter(
                      fontSize: 12,
                      color: color,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildWordChipsRow(
    String title,
    List<String> words,
    Color color,
    bool isDark,
  ) {
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Wrap(
          spacing: 6,
          runSpacing: 6,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(
              title,
              style: GoogleFonts.inter(fontSize: 11, color: Colors.grey),
            ),
            ...words
                .take(8)
                .map(
                  (w) => GestureDetector(
                    onTap: () => _lookupWord(w),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: color.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Text(
                        w,
                        style: GoogleFonts.inter(fontSize: 11, color: color),
                      ),
                    ),
                  ),
                ),
          ],
        ),
      ),
    );
  }

  Widget _buildNotice(String textBn, bool isDark) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.warningOrange.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        textBn,
        style: GoogleFonts.hindSiliguri(fontSize: 12.5, height: 1.4),
      ),
    );
  }
}
