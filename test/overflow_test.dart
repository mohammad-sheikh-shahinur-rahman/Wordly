import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wordly/app/theme/theme.dart';
import 'package:wordly/features/curricula/academic_hub_screen.dart';
import 'package:wordly/features/profile/profile_screen.dart';
import 'package:wordly/shared/widgets/learning_mode_selector.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('ProfileScreen renders without RenderFlex overflow on small screens (320px, 360px & 412px)', (tester) async {
    for (final size in [const Size(320, 640), const Size(360, 640), const Size(412, 892)]) {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            home: const ProfileScreen(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text('Wordly Academic Scholar'), findsOneWidget);
      expect(find.text('Liquid Glass Appearance & Performance'), findsOneWidget);
      expect(find.text('System Sync'), findsOneWidget);
    }
  });

  testWidgets('AcademicHubScreen renders without RenderFlex overflow on small screens (320px, 360px, 412px, 600px)', (tester) async {
    for (final size in [const Size(320, 640), const Size(360, 640), const Size(412, 892), const Size(600, 900)]) {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            home: const AcademicHubScreen(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.byType(AcademicHubScreen), findsOneWidget);
      expect(find.byType(TabBar), findsOneWidget);
    }
  });

  testWidgets('LearningModeSelector compact & normal modes render without error', (tester) async {
    for (final size in [const Size(280, 100), const Size(320, 100), const Size(360, 100)]) {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            home: const Scaffold(
              body: Row(
                children: [
                  Expanded(child: Text('Short Title')),
                  Flexible(child: LearningModeSelector(isCompact: true)),
                ],
              ),
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();
      expect(find.text('Immersion'), findsOneWidget);
      expect(find.text('Bilingual'), findsOneWidget);
      expect(find.text('Guided'), findsOneWidget);
    }
  });
}
