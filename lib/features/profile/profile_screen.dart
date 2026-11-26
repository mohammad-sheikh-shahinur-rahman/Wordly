import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../app/theme/app_colors.dart';
import '../../core/notifications/notification_service.dart';
import '../../core/providers/learning_mode_provider.dart';
import '../../core/providers/locale_provider.dart';
import '../../core/providers/theme_provider.dart';
import '../../core/providers/user_profile_provider.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../shared/widgets/liquid_glass.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  bool _notificationsEnabled = true;
  String _selectedLevel = 'B1 Intermediate';

  @override
  void initState() {
    super.initState();
    // Sync the daily-reminder toggle with the persisted preference.
    NotificationService.instance.isReminderEnabled.then((enabled) {
      if (mounted && enabled != _notificationsEnabled) {
        setState(() => _notificationsEnabled = enabled);
      }
    });
  }

  final List<String> _cefrLevels = [
    'A1 Beginner',
    'A2 Elementary',
    'B1 Intermediate',
    'B2 Upper-Intermediate',
    'C1 Advanced',
    'C2 Proficient',
    'O Level (1123)',
    'A Level (9093/9695)',
    'IELTS / TOEFL Target',
  ];

  static const List<List<Color>> _avatarGradients = [
    [AppColors.electricBlue, AppColors.softViolet],
    [AppColors.midnightNavy, AppColors.electricBlue],
    [AppColors.skyCyan, AppColors.electricBlue],
    [AppColors.successGreen, AppColors.skyCyan],
    [AppColors.warningOrange, AppColors.softViolet],
    [AppColors.softViolet, AppColors.electricBlue],
  ];

  static const List<String> _avatarEmojis = [
    '🎓', '📚', '🏆', '🔬', '🚀', '🎯', '🌟', '💻', '👑', '⚡'
  ];

  void _showEditProfileModal(BuildContext context, UserProfile currentProfile) {
    final nameController = TextEditingController(text: currentProfile.name);
    final emailController = TextEditingController(text: currentProfile.email);
    final instController = TextEditingController(text: currentProfile.institution);
    final bioController = TextEditingController(text: currentProfile.bio);

    String selectedEmoji = currentProfile.avatarEmoji;
    int selectedColorIdx = currentProfile.avatarColorIndex;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            final isDark = Theme.of(context).brightness == Brightness.dark;
            final activeGradient = _avatarGradients[
              selectedColorIdx.clamp(0, _avatarGradients.length - 1)
            ];

            return Container(
              padding: EdgeInsets.only(
                top: 20,
                left: 20,
                right: 20,
                bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
              ),
              decoration: BoxDecoration(
                color: isDark ? AppColors.midnightNavy : Colors.white,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
                border: Border.all(
                  color: AppColors.electricBlue.withValues(alpha: 0.3),
                  width: 1.5,
                ),
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        width: 44,
                        height: 5,
                        decoration: BoxDecoration(
                          color: AppColors.electricBlue.withValues(alpha: 0.3),
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    Row(
                      children: [
                        const Icon(Icons.edit_square, color: AppColors.electricBlue),
                        const SizedBox(width: 10),
                        Text(
                          'Edit Scholar Profile & Avatar',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Avatar Preview & Selector
                    Center(
                      child: Column(
                        children: [
                          Container(
                            width: 76,
                            height: 76,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: LinearGradient(colors: activeGradient),
                              border: Border.all(color: Colors.white, width: 3),
                              boxShadow: [
                                BoxShadow(
                                  color: activeGradient.first.withValues(alpha: 0.4),
                                  blurRadius: 12,
                                  spreadRadius: 2,
                                ),
                              ],
                            ),
                            child: Center(
                              child: Text(
                                selectedEmoji,
                                style: const TextStyle(fontSize: 36),
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'Choose Avatar Emoji & Gradient Theme',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),

                    // Emoji Selection Bar
                    SizedBox(
                      height: 48,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: _avatarEmojis.length,
                        separatorBuilder: (_, __) => const SizedBox(width: 8),
                        itemBuilder: (context, idx) {
                          final emoji = _avatarEmojis[idx];
                          final isSelected = emoji == selectedEmoji;
                          return ChoiceChip(
                            label: Text(emoji, style: const TextStyle(fontSize: 18)),
                            selected: isSelected,
                            onSelected: (_) {
                              setModalState(() => selectedEmoji = emoji);
                            },
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 10),

                    // Gradient Color Selection Bar
                    SizedBox(
                      height: 40,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: _avatarGradients.length,
                        separatorBuilder: (_, __) => const SizedBox(width: 10),
                        itemBuilder: (context, idx) {
                          final grad = _avatarGradients[idx];
                          final isSelected = idx == selectedColorIdx;
                          return GestureDetector(
                            onTap: () {
                              setModalState(() => selectedColorIdx = idx);
                            },
                            child: Container(
                              width: 34,
                              height: 34,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: LinearGradient(colors: grad),
                                border: Border.all(
                                  color: isSelected ? Colors.white : Colors.transparent,
                                  width: 2.5,
                                ),
                              ),
                              child: isSelected
                                  ? const Icon(Icons.check, size: 18, color: Colors.white)
                                  : null,
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Inputs: Name, Email, Institution, Bio
                    TextFormField(
                      controller: nameController,
                      decoration: InputDecoration(
                        labelText: 'Full Name / Scholar Name',
                        prefixIcon: const Icon(Icons.person_outline_rounded, color: AppColors.electricBlue),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                      ),
                    ),
                    const SizedBox(height: 12),

                    TextFormField(
                      controller: emailController,
                      keyboardType: TextInputType.emailAddress,
                      decoration: InputDecoration(
                        labelText: 'Email Address / Student ID',
                        prefixIcon: const Icon(Icons.alternate_email_rounded, color: AppColors.electricBlue),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                      ),
                    ),
                    const SizedBox(height: 12),

                    TextFormField(
                      controller: instController,
                      decoration: InputDecoration(
                        labelText: 'School / Institution / College',
                        prefixIcon: const Icon(Icons.school_outlined, color: AppColors.electricBlue),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                      ),
                    ),
                    const SizedBox(height: 12),

                    TextFormField(
                      controller: bioController,
                      maxLines: 2,
                      decoration: InputDecoration(
                        labelText: 'Academic Goal / Bio',
                        prefixIcon: const Icon(Icons.description_outlined, color: AppColors.electricBlue),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Save Button
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.electricBlue,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        icon: const Icon(Icons.check_circle_rounded),
                        label: Text(
                          'Save Scholar Profile',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        onPressed: () {
                          ref.read(userProfileProvider.notifier).updateProfile(
                                name: nameController.text.trim(),
                                email: emailController.text.trim(),
                                institution: instController.text.trim(),
                                bio: bioController.text.trim(),
                                avatarEmoji: selectedEmoji,
                                avatarColorIndex: selectedColorIdx,
                              );
                          Navigator.pop(ctx);
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Profile & Scholar Identity updated successfully! 🎉'),
                              backgroundColor: AppColors.successGreen,
                            ),
                          );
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

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final activeLocale = ref.watch(localeProvider);
    final learningMode = ref.watch(learningModeProvider);
    final themeSettings = ref.watch(themeSettingsProvider);
    final userProfile = ref.watch(userProfileProvider);

    final activeGradient = _avatarGradients[
      userProfile.avatarColorIndex.clamp(0, _avatarGradients.length - 1)
    ];

    return GlassScaffold(
      appBar: GlassAppBar(
        title: Text(
          l10n?.profileTitle ?? 'Profile & Settings',
          style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w800, fontSize: 18),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. Scholar Profile Identity Header Card
            GlassCard(
              enableBlur: true,
              tintColor: AppColors.electricBlue,
              child: Column(
                children: [
                  Row(
                    children: [
                      GestureDetector(
                        onTap: () => _showEditProfileModal(context, userProfile),
                        child: Stack(
                          children: [
                            Container(
                              width: 68,
                              height: 68,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: LinearGradient(colors: activeGradient),
                                border: Border.all(color: Colors.white, width: 2.5),
                                boxShadow: [
                                  BoxShadow(
                                    color: activeGradient.first.withValues(alpha: 0.35),
                                    blurRadius: 10,
                                    spreadRadius: 1,
                                  ),
                                ],
                              ),
                              child: Center(
                                child: Text(
                                  userProfile.avatarEmoji,
                                  style: const TextStyle(fontSize: 32),
                                ),
                              ),
                            ),
                            Positioned(
                              right: 0,
                              bottom: 0,
                              child: Container(
                                padding: const EdgeInsets.all(4),
                                decoration: BoxDecoration(
                                  color: AppColors.electricBlue,
                                  shape: BoxShape.circle,
                                  border: Border.all(color: Colors.white, width: 1.5),
                                ),
                                child: const Icon(
                                  Icons.edit_rounded,
                                  size: 13,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              userProfile.name,
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            Text(
                              userProfile.email,
                              style: GoogleFonts.inter(
                                fontSize: 12,
                                color: AppColors.electricBlue,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${userProfile.institution} • $_selectedLevel',
                              style: GoogleFonts.inter(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w500,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: AppColors.electricBlue.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.format_quote_rounded, size: 16, color: AppColors.electricBlue),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            userProfile.bio,
                            style: GoogleFonts.inter(fontSize: 12, fontStyle: FontStyle.italic),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: GlassButton(
                          icon: Icons.edit_note_rounded,
                          label: 'Edit Profile & Avatar',
                          onPressed: () => _showEditProfileModal(context, userProfile),
                        ),
                      ),
                      const SizedBox(width: 8),
                      IconButton(
                        tooltip: 'Language & Onboarding Setup',
                        onPressed: () => context.push('/language-select'),
                        icon: const Icon(Icons.tune_rounded, color: AppColors.electricBlue),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // 2. Liquid Glass Theme & Performance Settings (Light / Dark / System + Reduced Effects)
            GlassCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.palette_outlined, color: AppColors.electricBlue),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Liquid Glass Appearance & Performance',
                          style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w800, fontSize: 15),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      ChoiceChip(
                        label: const Text('System Sync'),
                        selected: themeSettings.themeMode == ThemeMode.system,
                        onSelected: (_) =>
                            ref.read(themeSettingsProvider.notifier).setThemeMode(ThemeMode.system),
                      ),
                      ChoiceChip(
                        label: const Text('☀️ Light Glass'),
                        selected: themeSettings.themeMode == ThemeMode.light,
                        onSelected: (_) =>
                            ref.read(themeSettingsProvider.notifier).setThemeMode(ThemeMode.light),
                      ),
                      ChoiceChip(
                        label: const Text('🌙 Dark Midnight Glass'),
                        selected: themeSettings.themeMode == ThemeMode.dark,
                        onSelected: (_) =>
                            ref.read(themeSettingsProvider.notifier).setThemeMode(ThemeMode.dark),
                      ),
                    ],
                  ),
                  const Divider(height: 20),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      'Reduced Blur Effects Mode (Low-End Android Optimization)',
                      style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w700, fontSize: 13.5),
                    ),
                    subtitle: Text(
                      'Replaces live BackdropFilter blur with high-contrast translucent gradients for 60fps smoothness on budget devices',
                      style: GoogleFonts.inter(fontSize: 11.5),
                    ),
                    value: themeSettings.reducedEffects,
                    onChanged: (val) =>
                        ref.read(themeSettingsProvider.notifier).setReducedEffects(val),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // 3. Language & 3-Mode Academic Support
            GlassCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.translate_rounded, color: AppColors.electricBlue),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          l10n?.appLanguage ?? 'Language & Academic Support Mode',
                          style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w800, fontSize: 15),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: GlassButton(
                          label: 'English 🇬🇧',
                          isOutlined: activeLocale.languageCode != 'en',
                          onPressed: () =>
                              ref.read(localeProvider.notifier).setLocale(const Locale('en')),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: GlassButton(
                          label: 'বাংলা 🇧🇩',
                          isOutlined: activeLocale.languageCode != 'bn',
                          onPressed: () =>
                              ref.read(localeProvider.notifier).setLocale(const Locale('bn')),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      ChoiceChip(
                        label: const Text('Immersion'),
                        selected: learningMode == LearningMode.immersion,
                        onSelected: (_) =>
                            ref.read(learningModeProvider.notifier).setMode(LearningMode.immersion),
                      ),
                      ChoiceChip(
                        label: const Text('Bilingual (EN+BN)'),
                        selected: learningMode == LearningMode.bilingual,
                        onSelected: (_) =>
                            ref.read(learningModeProvider.notifier).setMode(LearningMode.bilingual),
                      ),
                      ChoiceChip(
                        label: const Text('বাংলা Guided'),
                        selected: learningMode == LearningMode.bengaliGuided,
                        onSelected: (_) =>
                            ref.read(learningModeProvider.notifier).setMode(LearningMode.bengaliGuided),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // 4. Target Pathway & Notifications
            GlassCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n?.cefrLevel ?? 'Target Academic Level / Syllabus',
                    style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w800, fontSize: 15),
                  ),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<String>(
                    value: _selectedLevel,
                    isExpanded: true,
                    decoration: InputDecoration(
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    ),
                    items: _cefrLevels
                        .map((lvl) => DropdownMenuItem(
                              value: lvl,
                              child: Text(lvl, overflow: TextOverflow.ellipsis),
                            ))
                        .toList(),
                    selectedItemBuilder: (context) {
                      return _cefrLevels.map((lvl) {
                        return Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            lvl,
                            overflow: TextOverflow.ellipsis,
                            maxLines: 1,
                            softWrap: false,
                          ),
                        );
                      }).toList();
                    },
                    onChanged: (val) {
                      if (val != null) setState(() => _selectedLevel = val);
                    },
                  ),
                  const Divider(height: 20),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    secondary: const Icon(Icons.notifications_active_rounded, color: AppColors.electricBlue),
                    title: Text(
                      l10n?.dailyReminder ?? 'Daily Study Notifications',
                      style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w700, fontSize: 14),
                    ),
                    subtitle: Text(
                      'Receive daily streak & mock exam revision alerts',
                      style: GoogleFonts.inter(fontSize: 12),
                    ),
                    value: _notificationsEnabled,
                    onChanged: (val) async {
                      setState(() => _notificationsEnabled = val);
                      await NotificationService.instance
                          .setDailyReminderEnabled(val);
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // 5. Offline Content Management, Subscription & Help/Support
            GlassCard(
              child: Column(
                children: [
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.offline_pin_rounded, color: AppColors.successGreen),
                    title: Text('Offline Content & SQLite Pack Manager',
                        style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w700, fontSize: 14)),
                    subtitle: Text(
                      'All 20 Grammar Modules, O/A Level Syllabuses, IELTS/SAT Mocks & SM-2 Lexicon synced offline',
                      style: GoogleFonts.inter(fontSize: 12),
                    ),
                    trailing: const Chip(label: Text('Synced', style: TextStyle(fontSize: 11))),
                  ),
                  const Divider(height: 12),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.workspace_premium_rounded, color: AppColors.softViolet),
                    title: Text('Wordly Scholar Pass & Subscription',
                        style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w700, fontSize: 14)),
                    subtitle: Text('All Academic Pathways Unlocked • IT Amadersomaj Inc.',
                        style: GoogleFonts.inter(fontSize: 12)),
                  ),
                  const Divider(height: 12),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.help_outline_rounded, color: AppColors.electricBlue),
                    title: Text('Help, Support & Curriculum Integrity Policy',
                        style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w700, fontSize: 14)),
                    subtitle: Text(
                      'Independent educational platform. Original & AI-assisted practice materials.',
                      style: GoogleFonts.inter(fontSize: 12),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // 6. Wordly Official Brand Identity & Specs Card
            GlassCard(
              enableBlur: true,
              tintColor: AppColors.electricBlue,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: AppColors.midnightNavy,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: AppColors.electricBlue.withValues(alpha: 0.4)),
                        ),
                        child: Image.asset(
                          'assets/brand/wordly-symbol.png',
                          width: 22,
                          height: 22,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Wordly Official Brand Identity',
                          style: GoogleFonts.plusJakartaSans(
                            fontWeight: FontWeight.w800,
                            fontSize: 15,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Center(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Image.asset(
                        Theme.of(context).brightness == Brightness.dark
                            ? 'assets/brand/wordly-logo-white.png'
                            : 'assets/brand/wordly-logo-primary.png',
                        height: 38,
                        fit: BoxFit.contain,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Learn Beyond Words. • IT Amadersomaj Inc.',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.inter(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.electricBlue,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Official Brand Palette:',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: [
                      _BrandColorChip(name: 'Midnight Navy', color: AppColors.midnightNavy),
                      _BrandColorChip(name: 'Electric Blue', color: AppColors.electricBlue),
                      _BrandColorChip(name: 'Sky Cyan', color: AppColors.skyCyan),
                      _BrandColorChip(name: 'Soft Violet', color: AppColors.softViolet),
                      _BrandColorChip(name: 'Cloud White', color: AppColors.cloudWhite, darkText: true),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Version 2.0.0+2 • Academic & International English System',
                    style: GoogleFonts.inter(
                      fontSize: 11,
                      color: Theme.of(context).brightness == Brightness.dark
                          ? AppColors.darkTextSecondary
                          : AppColors.lightTextSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BrandColorChip extends StatelessWidget {
  final String name;
  final Color color;
  final bool darkText;

  const _BrandColorChip({
    required this.name,
    required this.color,
    this.darkText = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.3),
        ),
      ),
      child: Text(
        name,
        style: TextStyle(
          fontSize: 10.5,
          fontWeight: FontWeight.bold,
          color: darkText ? AppColors.midnightNavy : Colors.white,
        ),
      ),
    );
  }
}
