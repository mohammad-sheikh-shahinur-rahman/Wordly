import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../app/theme/app_colors.dart';
import '../../core/providers/locale_provider.dart';
import '../../core/providers/learning_mode_provider.dart';
import '../../shared/widgets/liquid_glass.dart';

class LanguageSelectScreen extends ConsumerStatefulWidget {
  const LanguageSelectScreen({super.key});

  @override
  ConsumerState<LanguageSelectScreen> createState() =>
      _LanguageSelectScreenState();
}

class _LanguageSelectScreenState extends ConsumerState<LanguageSelectScreen> {
  final TextEditingController _nameController = TextEditingController(
    text: 'Wordly Scholar',
  );

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final currentLocale = ref.watch(localeProvider);
    final currentMode = ref.watch(learningModeProvider);

    return GlassScaffold(
      appBar: GlassAppBar(
        title: Image.asset(
          'assets/brand/wordly-logo-primary.png',
          height: 30,
          fit: BoxFit.contain,
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            GlassCard(
              enableBlur: true,
              tintColor: AppColors.electricBlue,
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppColors.midnightNavy,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: AppColors.electricBlue.withValues(alpha: 0.4),
                        width: 1.5,
                      ),
                    ),
                    child: Image.asset(
                      'assets/brand/wordly-symbol.png',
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
                          'Welcome to Wordly Liquid Glass',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'School • Cambridge O/A Level • IGCSE • IELTS • TOEFL • SAT',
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
            ),
            const SizedBox(height: 20),

            Text(
              '1. Choose Interface Language / অ্যাপের ভাষা',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),
            GlassCard(
              onTap: () => ref
                  .read(localeProvider.notifier)
                  .setLocale(const Locale('en')),
              borderColor: currentLocale.languageCode == 'en'
                  ? AppColors.electricBlue
                  : null,
              child: Row(
                children: [
                  const Text('🇬🇧', style: TextStyle(fontSize: 28)),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'English Interface',
                          style: GoogleFonts.plusJakartaSans(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        Text(
                          'International Academic Standard',
                          style: GoogleFonts.inter(fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                  if (currentLocale.languageCode == 'en')
                    const Icon(
                      Icons.check_circle_rounded,
                      color: AppColors.electricBlue,
                    ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            GlassCard(
              onTap: () => ref
                  .read(localeProvider.notifier)
                  .setLocale(const Locale('bn')),
              borderColor: currentLocale.languageCode == 'bn'
                  ? AppColors.electricBlue
                  : null,
              child: Row(
                children: [
                  const Text('🇧🇩', style: TextStyle(fontSize: 28)),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'বাংলা ইন্টারফেস (Bengali)',
                          style: GoogleFonts.hindSiliguri(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        Text(
                          'বাংলা নির্দেশিকা ও একাডেমিক ব্যাখ্যাসহ ইংরেজি শিক্ষা',
                          style: GoogleFonts.hindSiliguri(fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                  if (currentLocale.languageCode == 'bn')
                    const Icon(
                      Icons.check_circle_rounded,
                      color: AppColors.electricBlue,
                    ),
                ],
              ),
            ),

            const SizedBox(height: 20),
            Text(
              '2. Select Academic Learning Mode',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                ChoiceChip(
                  label: const Text('1. English Immersion'),
                  selected: currentMode == LearningMode.immersion,
                  onSelected: (_) => ref
                      .read(learningModeProvider.notifier)
                      .setMode(LearningMode.immersion),
                ),
                ChoiceChip(
                  label: const Text('2. English + বাংলা Bilingual'),
                  selected: currentMode == LearningMode.bilingual,
                  onSelected: (_) => ref
                      .read(learningModeProvider.notifier)
                      .setMode(LearningMode.bilingual),
                ),
                ChoiceChip(
                  label: const Text('3. বাংলা Guided Learning'),
                  selected: currentMode == LearningMode.bengaliGuided,
                  onSelected: (_) => ref
                      .read(learningModeProvider.notifier)
                      .setMode(LearningMode.bengaliGuided),
                ),
              ],
            ),

            const SizedBox(height: 20),
            GlassInputField(
              controller: _nameController,
              label: '3. Learner Profile Name (Offline & Cloud Ready)',
              hintText: 'Enter your name',
            ),

            const SizedBox(height: 24),
            GlassButton(
              fullWidth: true,
              icon: Icons.rocket_launch_rounded,
              label: currentLocale.languageCode == 'bn'
                  ? 'ড্যাশবোর্ডে প্রবেশ করুন'
                  : 'Enter Wordly Dashboard',
              onPressed: () => context.go('/home'),
            ),
          ],
        ),
      ),
    );
  }
}
