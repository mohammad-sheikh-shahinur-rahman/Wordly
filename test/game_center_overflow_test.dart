import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wordly/app/theme/theme.dart';
import 'package:wordly/features/games/game_center_screen.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('GameCenterScreen renders all tabs without RenderFlex overflow across viewports (320px, 360px, 412px)', (tester) async {
    for (final size in [const Size(320, 640), const Size(360, 640), const Size(412, 892)]) {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            home: const GameCenterScreen(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.byType(GameCenterScreen), findsOneWidget);
      expect(find.byType(TabBar), findsOneWidget);

      // Verify all 4 tabs can be selected without overflow
      await tester.tap(find.byType(Tab).at(1), warnIfMissed: false);
      await tester.pumpAndSettle();

      await tester.tap(find.byType(Tab).at(2), warnIfMissed: false);
      await tester.pumpAndSettle();

      await tester.tap(find.byType(Tab).at(3), warnIfMissed: false);
      await tester.pumpAndSettle();

      await tester.tap(find.byType(Tab).at(0), warnIfMissed: false);
      await tester.pumpAndSettle();
    }
  });
}
