import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../app/theme/app_colors.dart';
import '../../core/audio/tts_service.dart';
import '../../core/database/database_helper.dart';
import '../../core/providers/learning_mode_provider.dart';
import '../../shared/widgets/learning_mode_selector.dart';
import '../../shared/widgets/liquid_glass.dart';

class ZeroToHeroHubScreen extends ConsumerStatefulWidget {
  const ZeroToHeroHubScreen({super.key});

  @override
  ConsumerState<ZeroToHeroHubScreen> createState() => _ZeroToHeroHubScreenState();
}

class _ZeroToHeroHubScreenState extends ConsumerState<ZeroToHeroHubScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  int _selectedLetterIndex = 0;

  // Complete Alphabet A-Z with Bangla Phonetics, Audio Words & Emojis
  static const List<Map<String, dynamic>> _alphabetData = [
    {'letter': 'A', 'lower': 'a', 'bn': 'অ্যা / এ / আ', 'word': 'Apple', 'wordBn': 'আপেল', 'ipa': '/ˈæp.əl/', 'emoji': '🍎', 'example': 'An apple a day.'},
    {'letter': 'B', 'lower': 'b', 'bn': 'বি / ব', 'word': 'Book', 'wordBn': 'বই', 'ipa': '/bʊk/', 'emoji': '📚', 'example': 'I read a book.'},
    {'letter': 'C', 'lower': 'c', 'bn': 'সি / ক / স', 'word': 'Cat', 'wordBn': 'বিড়াল', 'ipa': '/kæt/', 'emoji': '🐱', 'example': 'The cat is sleeping.'},
    {'letter': 'D', 'lower': 'd', 'bn': 'ডি / ড', 'word': 'Door', 'wordBn': 'দরজা', 'ipa': '/dɔːr/', 'emoji': '🚪', 'example': 'Open the door.'},
    {'letter': 'E', 'lower': 'e', 'bn': 'ই / এ', 'word': 'Elephant', 'wordBn': 'হাতি', 'ipa': '/ˈel.ɪ.fənt/', 'emoji': '🐘', 'example': 'An elephant is big.'},
    {'letter': 'F', 'lower': 'f', 'bn': 'এফ / ফ', 'word': 'Flower', 'wordBn': 'ফুল', 'ipa': '/flaʊər/', 'emoji': '🌸', 'example': 'The flower is red.'},
    {'letter': 'G', 'lower': 'g', 'bn': 'জি / গ / জ', 'word': 'Garden', 'wordBn': 'বাগান', 'ipa': '/ˈɡɑːr.dən/', 'emoji': '🏡', 'example': 'Walk in the garden.'},
    {'letter': 'H', 'lower': 'h', 'bn': 'এইচ / হ', 'word': 'House', 'wordBn': 'বাড়ি', 'ipa': '/haʊs/', 'emoji': '🏠', 'example': 'This is my house.'},
    {'letter': 'I', 'lower': 'i', 'bn': 'আই / ই / আই', 'word': 'Island', 'wordBn': 'দ্বীপ', 'ipa': '/ˈaɪ.lənd/', 'emoji': '🏝️', 'example': 'A peaceful island.'},
    {'letter': 'J', 'lower': 'j', 'bn': 'জে / জ', 'word': 'Journey', 'wordBn': 'ভ্রমণ', 'ipa': '/ˈdʒɜː.ni/', 'emoji': '🚀', 'example': 'Enjoy your journey.'},
    {'letter': 'K', 'lower': 'k', 'bn': 'কে / ক', 'word': 'Knowledge', 'wordBn': 'জ্ঞান', 'ipa': '/ˈnɒl.ɪdʒ/', 'emoji': '💡', 'example': 'Knowledge is power.'},
    {'letter': 'L', 'lower': 'l', 'bn': 'এল / ল', 'word': 'Light', 'wordBn': 'আলো', 'ipa': '/laɪt/', 'emoji': '☀️', 'example': 'Turn on the light.'},
    {'letter': 'M', 'lower': 'm', 'bn': 'এম / ম', 'word': 'Morning', 'wordBn': 'সকাল', 'ipa': '/ˈmɔː.nɪŋ/', 'emoji': '🌅', 'example': 'Good morning, friend.'},
    {'letter': 'N', 'lower': 'n', 'bn': 'এন / ন', 'word': 'Nature', 'wordBn': 'প্রকৃতি', 'ipa': '/ˈneɪ.tʃər/', 'emoji': '🌿', 'example': 'Love green nature.'},
    {'letter': 'O', 'lower': 'o', 'bn': 'ও / অ / আউ', 'word': 'Ocean', 'wordBn': 'মহাসাগর', 'ipa': '/ˈəʊ.ʃən/', 'emoji': '🌊', 'example': 'The vast ocean.'},
    {'letter': 'P', 'lower': 'p', 'bn': 'পি / প', 'word': 'Peace', 'wordBn': 'শান্তি', 'ipa': '/piːs/', 'emoji': '🕊️', 'example': 'Live in peace.'},
    {'letter': 'Q', 'lower': 'q', 'bn': 'কিউ / ক্ব', 'word': 'Quiet', 'wordBn': 'শান্ত / নীরব', 'ipa': '/ˈkwaɪ.ət/', 'emoji': '🤫', 'example': 'Please be quiet.'},
    {'letter': 'R', 'lower': 'r', 'bn': 'আর / র', 'word': 'River', 'wordBn': 'নদী', 'ipa': '/ˈrɪv.ər/', 'emoji': '🏞️', 'example': 'The river flows fast.'},
    {'letter': 'S', 'lower': 's', 'bn': 'এস / স / শ', 'word': 'Sun', 'wordBn': 'সূর্য', 'ipa': '/sʌn/', 'emoji': '☀️', 'example': 'The sun is bright.'},
    {'letter': 'T', 'lower': 't', 'bn': 'টি / ট', 'word': 'Tree', 'wordBn': 'গাছ', 'ipa': '/triː/', 'emoji': '🌳', 'example': 'A tall green tree.'},
    {'letter': 'U', 'lower': 'u', 'bn': 'ইউ / আ / উ', 'word': 'Umbrella', 'wordBn': 'ছাতা', 'ipa': '/ʌmˈbrel.ə/', 'emoji': '☂️', 'example': 'Take an umbrella.'},
    {'letter': 'V', 'lower': 'v', 'bn': 'ভি / ভ', 'word': 'Victory', 'wordBn': 'বিজয়', 'ipa': '/ˈvɪk.tər.i/', 'emoji': '🏆', 'example': 'Celebrate victory.'},
    {'letter': 'W', 'lower': 'w', 'bn': 'ডাব্লিউ / ও / ওয়া', 'word': 'Water', 'wordBn': 'পানি / জল', 'ipa': '/ˈwɔː.tər/', 'emoji': '💧', 'example': 'Drink clean water.'},
    {'letter': 'X', 'lower': 'x', 'bn': 'এক্স / ক্স', 'word': 'Xylophone', 'wordBn': 'জাইলোফোন (বাদ্যযন্ত্র)', 'ipa': '/ˈzaɪ.lə.fəʊn/', 'emoji': '🎵', 'example': 'Play the xylophone.'},
    {'letter': 'Y', 'lower': 'y', 'bn': 'ওয়াই / ই / য়', 'word': 'Youth', 'wordBn': 'যৌবন / তরুণ', 'ipa': '/juːθ/', 'emoji': '🌱', 'example': 'Youth is inspiring.'},
    {'letter': 'Z', 'lower': 'z', 'bn': 'জেড / জ়', 'word': 'Zeal', 'wordBn': 'উদ্যম / প্রবল আগ্রহ', 'ipa': '/ziːl/', 'emoji': '⚡', 'example': 'Work with zeal.'},
  ];

  // Phonics Foundations Data
  static const List<Map<String, dynamic>> _phonicsCategories = [
    {
      'title': 'Vowels & Short vs Long Sounds (স্বরধ্বনি)',
      'titleBn': 'ইংরেজি স্বরবর্ণ: A, E, I, O, U-এর সংক্ষিপ্ত ও দীর্ঘ উচ্চারণ',
      'items': [
        {'rule': 'Short A /æ/', 'words': 'Cat, Bat, Hat, Map', 'bn': 'অ্যা ধ্বনি: ক্যাট, ব্যাট, হ্যাট'},
        {'rule': 'Long A /eɪ/', 'words': 'Name, Cake, Rain, Day', 'bn': 'এই ধ্বনি: নেইম, কেইক, রেইন'},
        {'rule': 'Short E /e/', 'words': 'Bed, Pen, Red, Ten', 'bn': 'এ ধ্বনি: বেড, পেন, রেড'},
        {'rule': 'Long E /iː/', 'words': 'Tree, See, Green, Feed', 'bn': 'দীর্ঘ ঈ ধ্বনি: ট্রি, সি, গ্রিন'},
        {'rule': 'Short I /ɪ/', 'words': 'Sit, Fit, Pin, Fish', 'bn': 'সংক্ষিপ্ত ই ধ্বনি: সিট, ফিট, পিন'},
        {'rule': 'Long I /aɪ/', 'words': 'Light, Kite, Sky, Time', 'bn': 'আই ধ্বনি: লাইট, কাইট, টাইম'},
        {'rule': 'Short O /ɒ/', 'words': 'Hot, Pot, Box, Dog', 'bn': 'অ ধ্বনি: হট, পট, বক্স'},
        {'rule': 'Long O /əʊ/', 'words': 'Home, Rose, Go, Boat', 'bn': 'ওউ ধ্বনি: হোম, রোজ, বোট'},
        {'rule': 'Short U /ʌ/', 'words': 'Cup, Bus, Sun, Duck', 'bn': 'আ ধ্বনি: কাপ, বাস, সান'},
        {'rule': 'Long U /uː/ or /juː/', 'words': 'Blue, Moon, Cute, Tube', 'bn': 'উ / ইউ ধ্বনি: ব্লু, মুন, কিউট'},
      ]
    },
    {
      'title': 'Consonant Blends & Digraphs (যুক্তব্যঞ্জন)',
      'titleBn': 'দুটি বর্ণ মিলে বিশেষ উচ্চারণ তৈরি করে এমন নিয়ম',
      'items': [
        {'rule': 'CH /tʃ/', 'words': 'Chair, Child, Church, Rich', 'bn': 'চ ধ্বনি: চেয়ার, চাইল্ড, রিচ'},
        {'rule': 'SH /ʃ/', 'words': 'Ship, Shop, Wish, Fish', 'bn': 'শ ধ্বনি: শিপ, শপ, উইশ'},
        {'rule': 'TH (Voiceless) /θ/', 'words': 'Think, Three, Path, Tooth', 'bn': 'থ ধ্বনি: থিংক, থ্রি, পাথ'},
        {'rule': 'TH (Voiced) /ð/', 'words': 'This, That, The, Father', 'bn': 'দ ধ্বনি: দিস, দ্যাট, ফাদার'},
        {'rule': 'PH /f/', 'words': 'Phone, Photo, Phrase', 'bn': 'ফ ধ্বনি: ফোন, ফটো, ফ্রেজ'},
        {'rule': 'WH /w/', 'words': 'What, When, Where, White', 'bn': 'ওয় ধ্বনি: হোয়াট, হোয়েন, হোয়াইট'},
      ]
    },
    {
      'title': 'Silent Letters (অনুচ্চারিত বর্ণ)',
      'titleBn': 'যেসব বর্ণ শব্দে লেখা থাকে কিন্তু উচ্চারণে অনুপস্থিত থাকে',
      'items': [
        {'rule': 'Silent K before N', 'words': 'Know, Knee, Knife, Knight', 'bn': 'কে উচ্চারিত হয় না: নো, নি, নাইফ'},
        {'rule': 'Silent W before R', 'words': 'Write, Wrong, Wrist, Wrap', 'bn': 'ডাব্লিউ উচ্চারিত হয় না: রাইট, রং'},
        {'rule': 'Silent B after M', 'words': 'Climb, Comb, Bomb, Thumb', 'bn': 'বি উচ্চারিত হয় না: ক্লাইম, কোম, থাম'},
        {'rule': 'Silent T in Middle', 'words': 'Listen, Castle, Often, Fasten', 'bn': 'টি অনুচ্চারিত: লিসন, ক্যাসেল, অফন'},
      ]
    },
  ];

  // Starter Sight Words & Everyday Greetings
  static const List<Map<String, String>> _greetingsData = [
    {'en': 'Hello! / Hi!', 'bn': 'হ্যালো! / এই যে!', 'audio': 'Hello! How are you today?'},
    {'en': 'Good morning!', 'bn': 'শুভ সকাল!', 'audio': 'Good morning! Have a wonderful day.'},
    {'en': 'Good afternoon!', 'bn': 'শুভ অপরাহ্ন!', 'audio': 'Good afternoon! Hope your day is going well.'},
    {'en': 'Good evening!', 'bn': 'শুভ সন্ধ্যা!', 'audio': 'Good evening! How was your work today?'},
    {'en': 'How are you?', 'bn': 'আপনি কেমন আছেন? / তুমি কেমন আছো?', 'audio': 'How are you doing today?'},
    {'en': 'I am fine, thank you.', 'bn': 'আমি ভালো আছি, আপনাকে ধন্যবাদ।', 'audio': 'I am doing fine, thank you very much.'},
    {'en': 'Nice to meet you!', 'bn': 'আপনার সাথে দেখা হয়ে ভালো লাগল!', 'audio': 'It is very nice to meet you.'},
    {'en': 'Excuse me, please.', 'bn': 'শুনুন / মাফ করবেন দয়া করে।', 'audio': 'Excuse me, could you please help me?'},
    {'en': 'Thank you so much!', 'bn': 'আপনাকে অনেক অনেক ধন্যবাদ!', 'audio': 'Thank you so much for your kind support.'},
    {'en': 'You are welcome.', 'bn': 'স্বাগতম / কোনো ব্যাপার না।', 'audio': 'You are very welcome anytime.'},
    {'en': 'See you soon! / Goodbye!', 'bn': 'আবার দেখা হবে! / বিদায়!', 'audio': 'Goodbye and see you soon! Take care.'},
  ];

  // 9-Stage Progressive Roadmap (CEFR A0 to C2 Mastery)
  static const List<Map<String, dynamic>> _stagesData = [
    {
      'code': 'A0',
      'title': 'Absolute Beginner (বর্ণমালা ও উচ্চারণ)',
      'cefr': 'Pre-A1',
      'desc': 'English Alphabet A-Z, Phonics rules, Basic sight words, and fundamental everyday greetings.',
      'descBn': 'ইংরেজি বর্ণমালা, সঠিক উচ্চারণ, ১০০টি মৌলিক শব্দ এবং প্রাত্যহিক সম্ভাষণ।',
      'lessonsCount': 12,
      'color': AppColors.electricBlue,
    },
    {
      'code': 'A1',
      'title': 'Beginner (প্রাথমিক বাক্য ও দৈনন্দিন ব্যবহার)',
      'cefr': 'CEFR A1',
      'desc': 'Subject pronouns, Verb "to be", Present simple, basic questions, family and daily items.',
      'descBn': 'আমি/তুমি/সে, প্রেজেন্ট সিম্পল টেন্স, প্রশ্ন তৈরি এবং দৈনন্দিন পরিবারের ও ঘরের জিনিসের নাম।',
      'lessonsCount': 16,
      'color': AppColors.skyCyan,
    },
    {
      'code': 'A2',
      'title': 'Elementary (অতীত ও ভবিষ্যত বর্ণনা)',
      'cefr': 'CEFR A2',
      'desc': 'Past simple, regular/irregular verbs, Future with will/going to, directions and food.',
      'descBn': 'অতীত কালের কথা বলা, ভবিষ্যৎ পরিকল্পনা, দিকনির্দেশনা এবং শপিং ও রেস্টুরেন্টে কথা বলা।',
      'lessonsCount': 18,
      'color': AppColors.successGreen,
    },
    {
      'code': 'B1',
      'title': 'Pre-Intermediate (সাবলীল কথোপকথন)',
      'cefr': 'CEFR B1',
      'desc': 'Present perfect, Modals (can/should/must), Prepositions of time/place, Social interactions.',
      'descBn': 'প্রেজেন্ট পারফেক্ট টেন্স, উচিত/অবশ্যই মডাল ভার্ব এবং ভ্রমণে সাবলীল কথোপকথন।',
      'lessonsCount': 22,
      'color': AppColors.warningOrange,
    },
    {
      'code': 'B1+',
      'title': 'Intermediate (যুক্তবাক্য ও পেশাগত সূচনা)',
      'cefr': 'CEFR B1+',
      'desc': 'Passive voice, Relative clauses, Conjunctions (although/despite), Workplace email basics.',
      'descBn': 'কর্মবাচ্য (প্যাসিভ ভয়েস), যুক্তবাক্য ও অফিশিয়াল ইমেইল লেখার মৌলিক কলাকৌশল।',
      'lessonsCount': 20,
      'color': AppColors.softViolet,
    },
    {
      'code': 'B2',
      'title': 'Upper-Intermediate (শর্তযুক্ত বাক্য ও যুক্তি প্রকাশ)',
      'cefr': 'CEFR B2',
      'desc': 'Conditionals (0, 1st, 2nd, 3rd), Direct & Indirect Speech, Idiomatic phrasing, Essay writing.',
      'descBn': 'কন্ডিশনাল বা শর্তযুক্ত বাক্য, ন্যারেশন, বাগধারা এবং একাডেমিক প্যারাগ্রাফ রচনা।',
      'lessonsCount': 24,
      'color': AppColors.electricBlue,
    },
    {
      'code': 'C1',
      'title': 'Advanced (উচ্চতর একাডেমিক ও কেমব্রিজ/IELTS)',
      'cefr': 'CEFR C1',
      'desc': 'Inversion, Participle clauses, Cambridge O/A Level summary nuances, IELTS Band 7.5+ rhetoric.',
      'descBn': 'ইনভার্শন, কেমব্রিজ ও-লেভেল সামারি নিয়মাবলী এবং আইইএলটিএস ব্যান্ড ৭.৫+ লেক্সিক্যাল রিসোর্স।',
      'lessonsCount': 25,
      'color': AppColors.softViolet,
    },
    {
      'code': 'C2',
      'title': 'Proficient (ভাষাগত উৎকর্ষ ও সাহিত্য সমালোচনা)',
      'cefr': 'CEFR C2',
      'desc': 'Stylistics, Advanced discourse markers, Literary analysis, Nuanced tone and register adaptation.',
      'descBn': 'স্টাইলিস্টিক কমেন্টারি, সাহিত্য সমালোচনা ও ইংরেজি ভাষার নিখুঁত প্রাতিষ্ঠানিক ব্যবহার।',
      'lessonsCount': 20,
      'color': AppColors.skyCyan,
    },
    {
      'code': 'Mastery',
      'title': 'Mastery (পেশাদার নেতৃত্ব ও সাবলীল উপস্থাপনা)',
      'cefr': 'Native Fluency',
      'desc': 'Global executive communication, Public speaking, High-level debate, International publication.',
      'descBn': 'আন্তর্জাতিক সেমিনার প্রেজেন্টেশন, ডিবেট ও বিশ্বমানের প্রফেশনাল যোগাযোগ।',
      'lessonsCount': 18,
      'color': AppColors.successGreen,
    },
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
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
              showBn ? 'জিরো টু হিরো ইংলিশ স্টুডিও' : 'Zero-to-Hero English Studio',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            Text(
              'A0 Alphabet • Phonics • Sight Words • CEFR A1-C2',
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
          labelStyle: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold, fontSize: 12),
          tabs: [
            Tab(icon: const Icon(Icons.spellcheck_rounded), text: showBn ? 'বর্ণমালা A-Z (২৬টি)' : 'Alphabet A-Z'),
            Tab(icon: const Icon(Icons.record_voice_over_rounded), text: showBn ? 'ধ্বনিবিজ্ঞান ও ফনিক্স' : 'Phonics Lab'),
            Tab(icon: const Icon(Icons.waving_hand_rounded), text: showBn ? 'প্রাত্যহিক সম্ভাষণ' : 'Daily Greetings'),
            Tab(icon: const Icon(Icons.trending_up_rounded), text: showBn ? '৯-ধাপের রোডম্যাপ (A0-C2)' : '9-Stage Roadmap'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildAlphabetStudio(isDark, showBn),
          _buildPhonicsLab(isDark, showBn),
          _buildGreetingsTab(isDark, showBn),
          _buildRoadmapTab(isDark, showBn),
        ],
      ),
    );
  }

  // --- TAB 1: INTERACTIVE ALPHABET A-Z STUDIO ---
  Widget _buildAlphabetStudio(bool isDark, bool showBn) {
    final cur = _alphabetData[_selectedLetterIndex];

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Interactive Active Letter Hero Card
        GlassCard(
          enableBlur: true,
          tintColor: AppColors.electricBlue,
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.electricBlue.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      'Letter ${_selectedLetterIndex + 1} of 26',
                      style: GoogleFonts.inter(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.electricBlue),
                    ),
                  ),
                  IconButton.filled(
                    style: IconButton.styleFrom(backgroundColor: AppColors.electricBlue),
                    icon: const Icon(Icons.volume_up_rounded, color: Colors.white, size: 22),
                    tooltip: 'Listen Letter & Word Sound',
                    onPressed: () {
                      TtsService.instance.speak('${cur['letter']}, ${cur['word']}');
                    },
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    '${cur['letter']} ${cur['lower']}',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 56,
                      fontWeight: FontWeight.w900,
                      color: AppColors.electricBlue,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Text(
                    cur['emoji'].toString(),
                    style: const TextStyle(fontSize: 52),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                showBn ? 'বাংলা উচ্চারণ: ${cur['bn']}' : 'Bangla Sound: ${cur['bn']}',
                style: GoogleFonts.hindSiliguri(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.softViolet),
              ),
              const Divider(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    cur['word'].toString(),
                    style: GoogleFonts.plusJakartaSans(fontSize: 22, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    cur['ipa'].toString(),
                    style: GoogleFonts.inter(fontSize: 14, color: Colors.grey),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                showBn ? 'অর্থ: ${cur['wordBn']}' : 'Meaning: ${cur['wordBn']}',
                style: GoogleFonts.hindSiliguri(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.successGreen),
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(
                  color: AppColors.electricBlue.withValues(alpha: 0.06),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  'Example: "${cur['example']}"',
                  style: GoogleFonts.inter(fontSize: 12.5, fontStyle: FontStyle.italic),
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  OutlinedButton.icon(
                    icon: const Icon(Icons.arrow_back_rounded, size: 16),
                    label: const Text('Previous'),
                    onPressed: _selectedLetterIndex > 0
                        ? () => setState(() => _selectedLetterIndex--)
                        : null,
                  ),
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(backgroundColor: AppColors.electricBlue, foregroundColor: Colors.white),
                    icon: const Icon(Icons.arrow_forward_rounded, size: 16),
                    label: const Text('Next Letter'),
                    onPressed: _selectedLetterIndex < _alphabetData.length - 1
                        ? () => setState(() => _selectedLetterIndex++)
                        : null,
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        Text(
          showBn ? 'সবগুলো বর্ণ নির্বাচন করুন (Tap to Learn):' : 'Select Any Letter (A to Z):',
          style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold, fontSize: 14),
        ),
        const SizedBox(height: 8),

        // 26 Letter Grid
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: _alphabetData.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 6,
            crossAxisSpacing: 8,
            mainAxisSpacing: 8,
            childAspectRatio: 1.0,
          ),
          itemBuilder: (context, idx) {
            final item = _alphabetData[idx];
            final isSelected = _selectedLetterIndex == idx;

            return InkWell(
              onTap: () {
                setState(() => _selectedLetterIndex = idx);
                TtsService.instance.speak('${item['letter']} for ${item['word']}');
              },
              borderRadius: BorderRadius.circular(12),
              child: Container(
                decoration: BoxDecoration(
                  color: isSelected ? AppColors.electricBlue : (isDark ? const Color(0xFF1B233D) : Colors.white),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: isSelected ? AppColors.electricBlue : Colors.grey.withValues(alpha: 0.2),
                    width: isSelected ? 2 : 1,
                  ),
                ),
                alignment: Alignment.center,
                child: Text(
                  item['letter'].toString(),
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: isSelected ? Colors.white : (isDark ? Colors.white : AppColors.midnightNavy),
                  ),
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  // --- TAB 2: PHONICS LAB ---
  Widget _buildPhonicsLab(bool isDark, bool showBn) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            gradient: const LinearGradient(colors: [AppColors.electricBlue, AppColors.softViolet]),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                showBn ? 'ইংরেজি ফনিক্স ও সঠিক উচ্চারণের ভিত্তি' : 'English Phonics & Pronunciation Foundations',
                style: GoogleFonts.plusJakartaSans(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
              ),
              const SizedBox(height: 4),
              Text(
                showBn
                    ? 'প্রতিটি নিয়ম শুনুন এবং অনুকরণ করে উচ্চারণ অনুশীলন করুন।'
                    : 'Tap any rule or word to listen to native pronunciation and phonetics.',
                style: GoogleFonts.hindSiliguri(fontSize: 12.5, color: Colors.white.withValues(alpha: 0.9)),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        ..._phonicsCategories.map((cat) {
          final items = cat['items'] as List<Map<String, String>>;

          return Card(
            margin: const EdgeInsets.only(bottom: 14),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    cat['title'].toString(),
                    style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold, fontSize: 15, color: AppColors.electricBlue),
                  ),
                  if (showBn && cat['titleBn'] != null) ...[
                    const SizedBox(height: 2),
                    Text(cat['titleBn'].toString(), style: GoogleFonts.hindSiliguri(fontSize: 12.5, color: Colors.grey.shade600)),
                  ],
                  const Divider(height: 16),
                  ...items.map((it) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          IconButton(
                            visualDensity: VisualDensity.compact,
                            icon: const Icon(Icons.volume_up_rounded, color: AppColors.electricBlue, size: 18),
                            onPressed: () => TtsService.instance.speak('${it['rule']}, ${it['words']}'),
                          ),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(it['rule']!, style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold, fontSize: 13.5)),
                                Text('Examples: ${it['words']}', style: GoogleFonts.inter(fontSize: 12.5, color: AppColors.softViolet, fontWeight: FontWeight.w600)),
                                if (showBn && it['bn'] != null)
                                  Text(it['bn']!, style: GoogleFonts.hindSiliguri(fontSize: 12, color: AppColors.successGreen)),
                              ],
                            ),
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

  // --- TAB 3: DAILY GREETINGS & SIGHT WORDS ---
  Widget _buildGreetingsTab(bool isDark, bool showBn) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _greetingsData.length + 1,
      itemBuilder: (context, idx) {
        if (idx == 0) {
          return Container(
            margin: const EdgeInsets.only(bottom: 14),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.electricBlue.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.electricBlue.withValues(alpha: 0.2)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  showBn ? 'দৈনন্দিন প্রাত্যহিক সম্ভাষণ ও মৌলিক বাক্য' : 'Everyday English Greetings & Starter Sentences',
                  style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold, fontSize: 15, color: AppColors.electricBlue),
                ),
                const SizedBox(height: 4),
                Text(
                  showBn
                      ? 'বাস্তব জীবনে প্রতিদিন ব্যবহৃত সম্ভাষণগুলো শুনুন এবং নিজে মুখে উচ্চারণ করুন।'
                      : 'Listen and practice speaking these high-frequency everyday polite expressions.',
                  style: GoogleFonts.hindSiliguri(fontSize: 12.5),
                ),
              ],
            ),
          );
        }

        final g = _greetingsData[idx - 1];

        return Card(
          margin: const EdgeInsets.only(bottom: 10),
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: AppColors.electricBlue.withValues(alpha: 0.12),
              child: Text('$idx', style: GoogleFonts.inter(fontWeight: FontWeight.bold, color: AppColors.electricBlue)),
            ),
            title: Text(g['en']!, style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold, fontSize: 14.5)),
            subtitle: showBn
                ? Text(g['bn']!, style: GoogleFonts.hindSiliguri(fontSize: 13, color: AppColors.successGreen))
                : null,
            trailing: IconButton(
              icon: const Icon(Icons.volume_up_rounded, color: AppColors.electricBlue),
              onPressed: () => TtsService.instance.speak(g['audio']!),
            ),
          ),
        );
      },
    );
  }

  // --- TAB 4: 9-STAGE PROGRESSIVE ROADMAP (CEFR A0 TO C2) ---
  Widget _buildRoadmapTab(bool isDark, bool showBn) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _stagesData.length + 1,
      itemBuilder: (context, idx) {
        if (idx == 0) {
          return Container(
            margin: const EdgeInsets.only(bottom: 16),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: isDark ? [const Color(0xFF1E2640), const Color(0xFF14192A)] : [const Color(0xFFEBF3FF), const Color(0xFFF2F0FF)]),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.electricBlue.withValues(alpha: 0.3)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  showBn ? 'শূন্য থেকে সাবলীল: ৯-ধাপের সম্পূর্ণ শিক্ষা কারিকুলাম' : 'Zero to Hero: 9-Stage Comprehensive Curriculum',
                  style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold, fontSize: 16),
                ),
                const SizedBox(height: 4),
                Text(
                  showBn
                      ? 'CEFR-অনুপ্রাণিত স্তরবিন্যাস (A0 বর্ণমালা থেকে C2 ও প্রফেশনাল ফ্লুয়েন্সি)।'
                      : 'Structured from absolute zero English knowledge to global academic and executive mastery.',
                  style: GoogleFonts.hindSiliguri(fontSize: 13),
                ),
              ],
            ),
          );
        }

        final st = _stagesData[idx - 1];
        final Color col = st['color'] as Color;

        return Card(
          margin: const EdgeInsets.only(bottom: 14),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: col.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        st['cefr'].toString(),
                        style: GoogleFonts.inter(fontSize: 11, fontWeight: FontWeight.bold, color: col),
                      ),
                    ),
                    Text(
                      '${st['lessonsCount']} Lessons',
                      style: GoogleFonts.inter(fontSize: 11.5, color: Colors.grey, fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  st['title'].toString(),
                  style: GoogleFonts.plusJakartaSans(fontSize: 15.5, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                Text(
                  showBn ? st['descBn'].toString() : st['desc'].toString(),
                  style: GoogleFonts.hindSiliguri(fontSize: 13, height: 1.4),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    icon: const Icon(Icons.arrow_forward_rounded, size: 16),
                    label: Text(showBn ? 'এই স্তরের অধ্যায়গুলো অনুশীলন করুন' : 'Explore Stage Lessons'),
                    onPressed: () {
                      context.go('/learn');
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
