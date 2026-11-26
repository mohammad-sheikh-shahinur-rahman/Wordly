import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../app/theme/app_colors.dart';
import '../../core/audio/tts_service.dart';
import '../../core/speech/speech_service.dart';
import '../../shared/widgets/liquid_glass.dart';

class ConversationPartnerScreen extends StatefulWidget {
  const ConversationPartnerScreen({super.key});

  @override
  State<ConversationPartnerScreen> createState() => _ConversationPartnerScreenState();
}

class _ConversationPartnerScreenState extends State<ConversationPartnerScreen> {
  int _selectedScenarioIdx = 0;
  bool _isListening = false;
  final TextEditingController _inputController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  final List<Map<String, dynamic>> _scenarios = [
    {
      'id': 'interview',
      'title': 'Job & University Admission Interview',
      'titleBn': 'চাকরি ও বিশ্ববিদ্যালয়ে ভর্তির ইন্টারভিউ',
      'icon': Icons.business_center_rounded,
      'color': AppColors.electricBlue,
      'accent': 'British (UK)',
      'initialMessage': "Good morning. Thank you for attending this interview today. To start with, could you please introduce yourself and highlight your academic strengths?",
      'initialMessageBn': "শুভ সকাল। আজকের ইন্টারভিউতে উপস্থিত হওয়ার জন্য ধন্যবাদ। শুরুতে নিজের পরিচয় দিন এবং আপনার একাডেমিক শক্তির দিকগুলো সংক্ষেপে বলুন।",
      'suggestedAnswers': [
        "Good morning. My name is [Name], and I specialize in analytical writing and literature...",
        "Thank you for this opportunity. I am a dedicated scholar focusing on Cambridge English...",
      ],
      'systemPrompts': {
        'default': "That is commendable. How do you handle collaborative disagreements when working on high-stakes academic projects?",
      }
    },
    {
      'id': 'airport',
      'title': 'International Airport & Border Clearance',
      'titleBn': 'আন্তর্জাতিক বিমানবন্দর ও ইমিগ্রেশন কথোপকথন',
      'icon': Icons.flight_takeoff_rounded,
      'color': AppColors.skyCyan,
      'accent': 'American (US)',
      'initialMessage': "Good afternoon, traveler. May I see your passport and university acceptance letter, please? What is the intended duration of your stay?",
      'initialMessageBn': "শুভ অপরাহ্ন। আপনার পাসপোর্ট এবং বিশ্ববিদ্যালয় অফার লেটারটি দেখতে পারি? আপনার অবস্থান করার সম্ভাব্য মেয়াদ কতদিন?",
      'suggestedAnswers': [
        "Good afternoon, Officer. Here are my documents. I am enrolled for a three-year undergraduate program.",
        "Certainly. I will be residing in the UK for two academic semesters.",
      ],
      'systemPrompts': {
        'default': "Thank you. Where will you be residing during your stay, and do you have proof of student accommodation?",
      }
    },
    {
      'id': 'business',
      'title': 'Business Meeting & Project Negotiation',
      'titleBn': 'বিজনেস মিটিং ও ক্লায়েন্ট প্রেজেন্টেশন',
      'icon': Icons.groups_rounded,
      'color': AppColors.softViolet,
      'accent': 'British (UK)',
      'initialMessage': "Welcome to our quarterly strategy session. Before we examine the financial projections, what are the primary operational challenges we need to mitigate?",
      'initialMessageBn': "আমাদের ত্রৈমাসিক স্ট্র্যাটেজি মিটিংয়ে স্বাগতম। আর্থিক বিশ্লেষণের আগে আমাদের প্রধান কোন অপারেশনাল চ্যালেঞ্জগুলো মোকাবিলা করা দরকার?",
      'suggestedAnswers': [
        "From our analysis, logistical bottlenecks and currency fluctuations are the primary impediments.",
        "We should prioritize optimizing supply-chain resilience and expanding digital sales channels.",
      ],
      'systemPrompts': {
        'default': "Precisely. What timeline do you propose for rolling out these preventative measures across regional offices?",
      }
    },
    {
      'id': 'cambridge_speaking',
      'title': 'Cambridge O/A Level Speaking & Discussion',
      'titleBn': 'কেমব্রিজ ও/এ লেভেল স্পিকিং ও মৌখিক পরীক্ষা',
      'icon': Icons.school_rounded,
      'color': AppColors.successGreen,
      'accent': 'British (UK)',
      'initialMessage': "In this discussion, we are examining environmental sustainability. Do you believe renewable energy infrastructure should be made mandatory for urban high-rises?",
      'initialMessageBn': "এই পর্বে আমরা পরিবেশগত স্থায়িত্ব নিয়ে আলোচনা করছি। আপনার মতে কি শহরের বহুতল ভবনে নবায়নযোগ্য জ্বালানি বাধ্যতামূলক করা উচিত?",
      'suggestedAnswers': [
        "Indisputably, statutory mandates on solar installations would substantially reduce urban carbon footprints.",
        "While advantageous, local municipalities must offer subsidies to offset the initial capital expenditure.",
      ],
      'systemPrompts': {
        'default': "That is a well-reasoned argument. Could you elaborate on how government subsidies might be structured?",
      }
    },
  ];

  late List<Map<String, String>> _messages;

  @override
  void initState() {
    super.initState();
    _resetScenario(0);
  }

  void _resetScenario(int idx) {
    final sc = _scenarios[idx];
    setState(() {
      _selectedScenarioIdx = idx;
      _messages = [
        {
          'sender': 'ai',
          'text': sc['initialMessage'] as String,
          'textBn': sc['initialMessageBn'] as String,
        }
      ];
    });
    TtsService.instance.speak(sc['initialMessage'] as String);
  }

  void _sendMessage([String? presetText]) {
    final text = (presetText ?? _inputController.text).trim();
    if (text.isEmpty) return;

    setState(() {
      _messages.add({'sender': 'user', 'text': text});
      if (presetText == null) _inputController.clear();
    });

    _scrollToBottom();

    // AI Partner response
    Future.delayed(const Duration(milliseconds: 700), () {
      if (!mounted) return;
      final scenario = _scenarios[_selectedScenarioIdx];
      final aiReply = (scenario['systemPrompts'] as Map<String, dynamic>?)?['default']?.toString() ??
          "Thank you for sharing that perspective. Could you elaborate further with a specific example?";

      setState(() {
        _messages.add({
          'sender': 'ai',
          'text': aiReply,
          'textBn': 'চমৎকার যুক্তি! অনুগ্রহ করে একটি বাস্তবসম্মত উদাহরণ দিয়ে বিষয়টি আরও বিস্তারিত ব্যাখ্যা করুন।',
        });
      });

      TtsService.instance.speak(aiReply);
      _scrollToBottom();
    });
  }

  void _toggleMicrophone() async {
    if (_isListening) {
      await SpeechService.instance.stopListening();
      setState(() => _isListening = false);
    } else {
      setState(() => _isListening = true);
      await SpeechService.instance.startListening(
        onResult: (spokenText) {
          setState(() {
            _inputController.text = spokenText;
          });
        },
        onDone: () {
          setState(() => _isListening = false);
          if (_inputController.text.trim().isNotEmpty) {
            _sendMessage();
          }
        },
      );
    }
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  void dispose() {
    _inputController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final currentSc = _scenarios[_selectedScenarioIdx];
    final suggested = (currentSc['suggestedAnswers'] as List<dynamic>?) ?? [];

    return GlassScaffold(
      appBar: GlassAppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'AI Conversation Partner',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold, fontSize: 17),
            ),
            Text(
              'Interactive Role-Play • ${currentSc['accent']} Accent Voice Engine',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.inter(fontSize: 10.5, color: AppColors.electricBlue),
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          // 1. Scenario Chips Bar
          Container(
            height: 48,
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: _scenarios.length,
              itemBuilder: (context, idx) {
                final sc = _scenarios[idx];
                final isSelected = _selectedScenarioIdx == idx;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    showCheckmark: false,
                    avatar: Icon(sc['icon'] as IconData, size: 16, color: isSelected ? Colors.white : sc['color'] as Color),
                    label: Text(sc['title'].toString(), style: const TextStyle(fontSize: 12)),
                    selected: isSelected,
                    selectedColor: AppColors.electricBlue,
                    labelStyle: TextStyle(color: isSelected ? Colors.white : null, fontWeight: isSelected ? FontWeight.bold : FontWeight.w500),
                    onSelected: (_) => _resetScenario(idx),
                  ),
                );
              },
            ),
          ),
          const Divider(height: 1),

          // 2. Chat Conversation History
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.all(16),
              itemCount: _messages.length,
              itemBuilder: (context, idx) {
                final msg = _messages[idx];
                final isAi = msg['sender'] == 'ai';

                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Row(
                    mainAxisAlignment: isAi ? MainAxisAlignment.start : MainAxisAlignment.end,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (isAi)
                        CircleAvatar(
                          radius: 16,
                          backgroundColor: AppColors.electricBlue.withValues(alpha: 0.15),
                          child: const Icon(Icons.smart_toy_rounded, size: 18, color: AppColors.electricBlue),
                        ),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: isAi
                                ? (isDark ? AppColors.darkSurface : const Color(0xFFF0F4FF))
                                : AppColors.electricBlue,
                            borderRadius: BorderRadius.only(
                              topLeft: const Radius.circular(16),
                              topRight: const Radius.circular(16),
                              bottomLeft: Radius.circular(isAi ? 2 : 16),
                              bottomRight: Radius.circular(isAi ? 16 : 2),
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                msg['text'] ?? '',
                                style: GoogleFonts.inter(
                                  fontSize: 14,
                                  color: isAi ? null : Colors.white,
                                  height: 1.45,
                                ),
                              ),
                              if (isAi && msg['textBn'] != null) ...[
                                const SizedBox(height: 6),
                                Text(
                                  'বাংলা অর্থ: ${msg['textBn']}',
                                  style: GoogleFonts.hindSiliguri(fontSize: 12, color: AppColors.electricBlue, fontWeight: FontWeight.w600),
                                ),
                              ],
                              if (isAi) ...[
                                const SizedBox(height: 4),
                                Align(
                                  alignment: Alignment.centerRight,
                                  child: IconButton(
                                    visualDensity: VisualDensity.compact,
                                    icon: const Icon(Icons.volume_up_rounded, size: 18, color: AppColors.electricBlue),
                                    onPressed: () => TtsService.instance.speak(msg['text'] ?? ''),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),

          // 3. Recommended Native Answers (Quick Tap Suggestions)
          if (suggested.isNotEmpty)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              color: AppColors.electricBlue.withValues(alpha: 0.05),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Suggested Academic Responses (ট্যাপ করে প্রেরণ করুন):', style: GoogleFonts.plusJakartaSans(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.electricBlue)),
                  const SizedBox(height: 4),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: suggested.map((ans) {
                        return Padding(
                          padding: const EdgeInsets.only(right: 6),
                          child: ActionChip(
                            visualDensity: VisualDensity.compact,
                            label: Text(
                              ans.toString(),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontSize: 11),
                            ),
                            onPressed: () => _sendMessage(ans.toString()),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ],
              ),
            ),

          // 4. Input Field & Microphone Voice Bar
          SafeArea(
            top: false,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: isDark ? AppColors.darkSurface : Colors.white,
                border: Border(top: BorderSide(color: AppColors.electricBlue.withValues(alpha: 0.15))),
              ),
              child: Row(
                children: [
                  IconButton(
                    icon: Icon(_isListening ? Icons.stop_circle_rounded : Icons.mic_rounded),
                    color: _isListening ? AppColors.errorRed : AppColors.electricBlue,
                    onPressed: _toggleMicrophone,
                  ),
                  Expanded(
                    child: TextField(
                      controller: _inputController,
                      decoration: InputDecoration(
                        hintText: _isListening ? 'Listening... Speak now...' : 'Type or speak your answer...',
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(20)),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                        isDense: true,
                      ),
                      onSubmitted: (_) => _sendMessage(),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    icon: const Icon(Icons.send_rounded, color: AppColors.electricBlue),
                    onPressed: () => _sendMessage(),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
