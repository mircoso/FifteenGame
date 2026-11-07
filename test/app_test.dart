import 'package:fifteen_game/src/ads/ad_service.dart';
import 'package:fifteen_game/src/app.dart';
import 'package:fifteen_game/src/core/difficulty.dart';
import 'package:fifteen_game/src/core/game_settings.dart';
import 'package:fifteen_game/src/core/high_scores.dart';
import 'package:fifteen_game/src/core/key_value_store.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppServices services;

  setUp(() {
    final store = MemoryKeyValueStore();
    services = AppServices(
      settings: GameSettings(store),
      highScores: HighScoreService(store),
      ads: AdService(), // never initialized: no platform calls in tests
    );
  });

  testWidgets('menu opens the game, which starts on the chosen difficulty', (
    tester,
  ) async {
    await services.settings.setDifficulty(Difficulty.easy);
    await tester.pumpWidget(FifteenApp(services: services));

    expect(find.text('Fifteen Game'), findsOneWidget);
    await tester.tap(find.text('Game'));
    await tester.pumpAndSettle();

    expect(find.text('Easy (3×3)'), findsOneWidget);
    expect(find.text('Moves: 0'), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp(r'^\d+$')), findsNWidgets(8));

    await tester.tap(find.text('Start'));
    await tester.pump();
    expect(find.text('Restart'), findsOneWidget);

    // Leaving the page stops its timer.
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Settings'), findsOneWidget);
  });

  testWidgets('settings change the stored difficulty', (tester) async {
    await tester.pumpWidget(FifteenApp(services: services));
    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Hard (5×5)'));
    await tester.pumpAndSettle();
    expect(services.settings.difficulty, Difficulty.hard);
  });

  testWidgets('high scores show an empty table', (tester) async {
    await tester.pumpWidget(FifteenApp(services: services));
    await tester.tap(find.text('Hit score'));
    await tester.pumpAndSettle();
    expect(find.text('No games solved yet.'), findsOneWidget);
  });
}
