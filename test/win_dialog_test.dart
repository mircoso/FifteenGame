import 'package:fifteen_game/src/core/difficulty.dart';
import 'package:fifteen_game/src/core/high_scores.dart';
import 'package:fifteen_game/src/ui/win_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

HighScore _score(int seconds) => HighScore(
  difficulty: Difficulty.hard,
  moves: 1234,
  time: Duration(seconds: seconds),
  date: DateTime(2027),
);

void main() {
  WinChoice? choice;

  Future<void> open(
    WidgetTester tester, {
    int hints = 0,
    int? rank,
    HighScore? best,
    TransitionBuilder? builder,
  }) async {
    choice = null;
    await tester.pumpWidget(
      MaterialApp(
        builder: builder,
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () async => choice = await showWinDialog(
              context,
              score: _score(83),
              hints: hints,
              rank: rank,
              best: best,
            ),
            child: const Text('open'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
  }

  testWidgets('shows the result and a new best time', (tester) async {
    await open(tester, rank: 1, best: _score(83));
    expect(find.text('Hard (5×5)'), findsOneWidget);
    expect(find.text('01:23'), findsOneWidget);
    expect(find.text('1234'), findsOneWidget);
    expect(find.text('New best time!'), findsOneWidget);
    expect(find.text('Hints'), findsNothing);
  });

  testWidgets('shows a lower place in the scores', (tester) async {
    await open(tester, rank: 4, best: _score(60));
    expect(find.text('New high score: #4'), findsOneWidget);
  });

  testWidgets('shows the time to beat without a place', (tester) async {
    await open(tester, best: _score(60));
    expect(find.text('Your best time: 01:00'), findsOneWidget);
  });

  testWidgets('every button returns its choice', (tester) async {
    for (final (label, value) in const [
      ('New game', WinChoice.newGame),
      ('Scores', WinChoice.highScores),
      ('Menu', WinChoice.menu),
    ]) {
      await open(tester);
      await tester.tap(find.text(label));
      await tester.pumpAndSettle();
      expect(choice, value);
    }
  });

  testWidgets('fits small screens, large text and no animations', (
    tester,
  ) async {
    addTearDown(tester.view.reset);
    tester.view.devicePixelRatio = 1;
    for (final size in const [Size(320, 480), Size(740, 320)]) {
      tester.view.physicalSize = size;
      await open(
        tester,
        hints: 120,
        best: _score(60),
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: const TextScaler.linear(1.6),
            disableAnimations: true,
          ),
          child: child!,
        ),
      );
      expect(tester.takeException(), isNull);
      await tester.ensureVisible(find.text('Menu'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Menu'));
      await tester.pumpAndSettle();
      expect(choice, WinChoice.menu);
    }
  });

  testWidgets('a phone on its side shows every button', (tester) async {
    addTearDown(tester.view.reset);
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(740, 360);
    await open(tester, hints: 2, best: _score(60));
    expect(tester.getBottomLeft(find.text('Menu')).dy, lessThan(345));
    await tester.tap(find.text('Menu'));
    await tester.pumpAndSettle();
    expect(choice, WinChoice.menu);
  });
}
