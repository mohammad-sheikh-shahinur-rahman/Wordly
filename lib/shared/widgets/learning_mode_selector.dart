import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../app/theme/app_colors.dart';
import '../../core/providers/learning_mode_provider.dart';

class LearningModeSelector extends ConsumerWidget {
  final bool isCompact;

  const LearningModeSelector({super.key, this.isCompact = false});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final activeMode = ref.watch(learningModeProvider);

    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Container(
        padding: EdgeInsets.all(isCompact ? 2 : 3),
        decoration: BoxDecoration(
          color: AppColors.electricBlue.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(isCompact ? 10 : 12),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _ModeChip(
              label: 'Immersion',
              isSelected: activeMode == LearningMode.immersion,
              isCompact: isCompact,
              onTap: () => ref.read(learningModeProvider.notifier).setMode(LearningMode.immersion),
            ),
            _ModeChip(
              label: 'Bilingual',
              isSelected: activeMode == LearningMode.bilingual,
              isCompact: isCompact,
              onTap: () => ref.read(learningModeProvider.notifier).setMode(LearningMode.bilingual),
            ),
            _ModeChip(
              label: 'Guided',
              isSelected: activeMode == LearningMode.bengaliGuided,
              isCompact: isCompact,
              onTap: () => ref.read(learningModeProvider.notifier).setMode(LearningMode.bengaliGuided),
            ),
          ],
        ),
      ),
    );
  }
}

class _ModeChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final bool isCompact;
  final VoidCallback onTap;

  const _ModeChip({
    required this.label,
    required this.isSelected,
    this.isCompact = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: EdgeInsets.symmetric(
          horizontal: isCompact ? 5 : 10,
          vertical: isCompact ? 4 : 7,
        ),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.electricBlue : Colors.transparent,
          borderRadius: BorderRadius.circular(isCompact ? 6 : 8),
        ),
        child: Text(
          label,
          style: GoogleFonts.plusJakartaSans(
            fontSize: isCompact ? 10.5 : 12,
            fontWeight: FontWeight.bold,
            color: isSelected
                ? Colors.white
                : (isDark ? AppColors.cloudWhite : AppColors.midnightNavy),
          ),
        ),
      ),
    );
  }
}
