import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../shared/widgets/main_shell.dart';
import '../../features/onboarding/language_select_screen.dart';
import '../../features/home/home_screen.dart';
import '../../features/curricula/academic_hub_screen.dart';
import '../../features/vocabulary/vocabulary_screen.dart';
import '../../features/practice/practice_hub_screen.dart';
import '../../features/progress/progress_screen.dart';
import '../../features/profile/profile_screen.dart';
import '../../features/practice/ai_writing_assistant_screen.dart';
import '../../features/library/digital_library_screen.dart';
import '../../features/library/gutendex_book_library_screen.dart';
import '../../features/practice/conversation_partner_screen.dart';
import '../../features/vocabulary/dictionary_notebook_screen.dart';
import '../../features/games/game_center_screen.dart';
import '../../features/mock_tests/mock_test_hub_screen.dart';
import '../../features/curricula/zero_to_hero_hub_screen.dart';
import '../../features/practice/additional_tools_screen.dart';

final GlobalKey<NavigatorState> _rootNavigatorKey = GlobalKey<NavigatorState>();

final GoRouter appRouter = GoRouter(
  navigatorKey: _rootNavigatorKey,
  initialLocation: '/home',
  routes: [
    GoRoute(
      path: '/language-select',
      builder: (context, state) => const LanguageSelectScreen(),
    ),
    GoRoute(
      path: '/academic',
      builder: (context, state) => const AcademicHubScreen(),
    ),
    GoRoute(
      path: '/ai-writing-assistant',
      builder: (context, state) => const AiWritingAssistantScreen(),
    ),
    GoRoute(
      path: '/digital-library',
      builder: (context, state) => const DigitalLibraryScreen(),
    ),
    GoRoute(
      path: '/conversation-partner',
      builder: (context, state) => const ConversationPartnerScreen(),
    ),
    GoRoute(
      path: '/dictionary-notebook',
      builder: (context, state) => const DictionaryNotebookScreen(),
    ),
    GoRoute(
      path: '/games',
      builder: (context, state) => const GameCenterScreen(),
    ),
    GoRoute(
      path: '/mock-tests',
      builder: (context, state) => const MockTestHubScreen(),
    ),
    GoRoute(
      path: '/zero-to-hero',
      builder: (context, state) => const ZeroToHeroHubScreen(),
    ),
    GoRoute(
      path: '/additional-tools',
      builder: (context, state) => const AdditionalToolsScreen(),
    ),
    StatefulShellRoute.indexedStack(
      builder: (context, state, navigationShell) {
        return MainShell(navigationShell: navigationShell);
      },
      branches: [
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/home',
              builder: (context, state) => const HomeScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/learn',
              builder: (context, state) => const VocabularyScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/practice',
              builder: (context, state) => const PracticeHubScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/books',
              builder: (context, state) => const GutendexBookLibraryScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/progress',
              builder: (context, state) => const ProgressScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/profile',
              builder: (context, state) => const ProfileScreen(),
            ),
          ],
        ),
      ],
    ),
  ],
);
