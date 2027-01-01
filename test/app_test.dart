import 'package:fifteen_game/src/ads/ad_service.dart';
import 'package:fifteen_game/src/app.dart';
import 'package:fifteen_game/src/core/difficulty.dart';
import 'package:fifteen_game/src/core/game_settings.dart';
import 'package:fifteen_game/src/core/high_scores.dart';
import 'package:fifteen_game/src/core/key_value_store.dart';
import 'package:flutter/services.dart';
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

  testWidgets('arrow keys slide tiles while playing', (tester) async {
    await tester.pumpWidget(FifteenApp(services: services));
    await tester.tap(find.text('Game'));
    await tester.pumpAndSettle();

    // Ignored before the game starts.
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pump();
    expect(find.text('Moves: 0'), findsOneWidget);

    await tester.tap(find.text('Start'));
    await tester.pump();
    // One of two opposite directions is always possible, and if both are the
    // second undoes the first: 1 or 2 moves.
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
    await tester.pump();
    expect(find.textContaining(RegExp(r'^Moves: [12]$')), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
  });

  testWidgets('hints lead to the solution and keep it out of the scores', (
    tester,
  ) async {
    await services.settings.setDifficulty(Difficulty.easy);
    await tester.pumpWidget(FifteenApp(services: services));
    await tester.tap(find.text('Game'));
    await tester.pumpAndSettle();

    // Nothing to suggest before the game starts.
    final suggested = find.bySemanticsLabel(RegExp('suggested move'));
    await tester.tap(find.text('Hint'));
    await tester.pump();
    expect(suggested, findsNothing);

    await tester.tap(find.text('Start'));
    await tester.pump();
    var moves = 0;
    while (find.text('Solved!').evaluate().isEmpty) {
      await tester.tap(find.text('Hint'));
      await tester.pump();
      expect(suggested, findsOneWidget);
      expect(find.text('Moves: $moves'), findsOneWidget);
      await tester.tap(suggested);
      moves++;
      expect(moves, lessThanOrEqualTo(31)); // the hardest 3×3 board
      await tester.pump(const Duration(milliseconds: 200));
      await tester.pump(const Duration(milliseconds: 200));
    }
    // Time, moves and hints; no place in the scores to announce.
    expect(find.text('Hints'), findsOneWidget);
    expect(find.text('$moves'), findsNWidgets(2));
    expect(find.textContaining('New'), findsOneWidget); // the button
    expect(services.highScores.getAll(), isEmpty);

    await tester.pumpAndSettle();
    await tester.tap(find.text('New game'));
    await tester.pumpAndSettle(const Duration(milliseconds: 50));
    expect(find.text('Solved!'), findsNothing);
    expect(find.text('Moves: 0'), findsOneWidget);
    expect(find.text('Restart'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
  });

  testWidgets('about offers the source code and the licenses', (tester) async {
    await tester.pumpWidget(FifteenApp(services: services));
    await tester.tap(find.text('About'));
    await tester.pumpAndSettle();
    expect(find.text('Source code'), findsOneWidget);
    expect(find.text('Licenses'), findsOneWidget);
    expect(find.textContaining('AGPL'), findsOneWidget);
  });
}
