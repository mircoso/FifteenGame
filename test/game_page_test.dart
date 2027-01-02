import 'dart:math';

import 'package:fifteen_game/src/ads/ad_service.dart';
import 'package:fifteen_game/src/app.dart';
import 'package:fifteen_game/src/core/difficulty.dart';
import 'package:fifteen_game/src/core/game_session.dart';
import 'package:fifteen_game/src/core/game_settings.dart';
import 'package:fifteen_game/src/core/high_scores.dart';
import 'package:fifteen_game/src/core/hint.dart';
import 'package:fifteen_game/src/core/key_value_store.dart';
import 'package:fifteen_game/src/ui/game_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppServices services;
  late GameSession session;
  late Duration uptime;

  setUp(() {
    final store = MemoryKeyValueStore();
    services = AppServices(
      settings: GameSettings(store),
      highScores: HighScoreService(store),
      ads: AdService(), // never initialized: no platform calls in tests
    );
    uptime = Duration.zero;
    session = GameSession(
      Difficulty.easy,
      uptime: () => uptime,
      random: Random(1),
    );
  });

  Future<void> start(WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: GamePage(services: services, session: session),
      ),
    );
    await tester.tap(find.text('Start'));
    await tester.pump();
  }

  /// Plays up to the winning move, without asking for hints.
  Future<void> solve(WidgetTester tester) async {
    while (session.state == GameState.playing) {
      final (row, col) = findHint(session.board)!;
      await tester.tap(find.byKey(ValueKey(session.board.at(row, col))));
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  testWidgets('Start right after the winning move does not lose the win', (
    tester,
  ) async {
    await start(tester);
    await solve(tester);
    expect(find.text('Solved!'), findsNothing); // not open yet
    await tester.tap(find.text('Start'));
    await tester.pumpAndSettle();

    expect(session.state, GameState.won); // no new game behind the dialog
    expect(find.text('Solved!'), findsOneWidget);
    expect(find.text('New best time!'), findsOneWidget);
    expect(services.highScores.getAll(), hasLength(1));

    await tester.tap(find.text('New game'));
    await tester.pumpAndSettle();
    expect(session.state, GameState.playing);
    await tester.pumpWidget(const SizedBox()); // stops the timer
  });

  testWidgets('leaving right after the winning move keeps the score', (
    tester,
  ) async {
    await start(tester);
    await solve(tester);
    await tester.pumpWidget(const SizedBox());
    expect(services.highScores.getAll(), hasLength(1));
    await tester.pumpAndSettle(const Duration(seconds: 1));
  });

  testWidgets('the clock stops while the app is in the background', (
    tester,
  ) async {
    await start(tester);
    uptime += const Duration(seconds: 5);
    for (final state in const [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(state);
    }
    uptime += const Duration(minutes: 10);
    for (final state in const [
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(state);
    }
    uptime += const Duration(seconds: 2);
    await tester.pump(const Duration(milliseconds: 250));
    expect(find.text('00:07'), findsOneWidget);
    await tester.pumpWidget(const SizedBox()); // stops the timer
  });
}
