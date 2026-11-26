import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum LearningMode {
  immersion,    // Mode A: English Immersion (English UI & Content, Bengali hidden)
  bilingual,    // Mode B: Bilingual Learning (English + Bengali side-by-side)
  bengaliGuided // Mode C: Bengali Guided (Bengali UI & instructions, English learning content)
}

final learningModeProvider = StateNotifierProvider<LearningModeNotifier, LearningMode>((ref) {
  return LearningModeNotifier();
});

class LearningModeNotifier extends StateNotifier<LearningMode> {
  static const String _prefKey = 'wordly_learning_mode';

  LearningModeNotifier() : super(LearningMode.bilingual) {
    _loadSavedMode();
  }

  Future<void> _loadSavedMode() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final modeIndex = prefs.getInt(_prefKey);
      if (modeIndex != null && modeIndex >= 0 && modeIndex < LearningMode.values.length) {
        state = LearningMode.values[modeIndex];
      }
    } catch (_) {}
  }

  Future<void> setMode(LearningMode mode) async {
    state = mode;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt(_prefKey, mode.index);
    } catch (_) {}
  }
}
