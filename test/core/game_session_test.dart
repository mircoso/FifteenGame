import 'dart:collection';
import 'dart:math';

import 'package:fifteen_game/src/core/board.dart';
import 'package:fifteen_game/src/core/difficulty.dart';
import 'package:fifteen_game/src/core/game_session.dart';
import 'package:flutter_test/flutter_test.dart';

class ManualClock {
  DateTime now = DateTime(2026, 1, 1, 12);
  Duration uptime = const Duration(hours: 3);

  void advance(Duration d) {
    now = now.add(d);
    uptime += d;
  }

  GameSession session(Difficulty difficulty, {required int seed}) =>
      GameSession(
        difficulty,
        clock: () => now,
        uptime: () => uptime,
        random: Random(seed),
      );
}

/// Shortest list of cells to tap to solve a 3×3 board (breadth-first search).
List<(int, int)> solve3x3(Board board) {
  final start = [
    for (var r = 0; r < 3; r++)
      for (var c = 0; c < 3; c++) board.at(r, c),
  ];
  const goal = '1,2,3,4,5,6,7,8,0';
  final prev = <String, (String, int)?>{start.join(','): null};
  final queue = Queue<List<int>>()..add(start);
  while (queue.isNotEmpty) {
    final cells = queue.removeFirst();
    final key = cells.join(',');
    if (key == goal) break;
    final e = cells.indexOf(0);
    for (final (dr, dc) in const [(1, 0), (-1, 0), (0, 1), (0, -1)]) {
      final r = e ~/ 3 + dr;
      final c = e % 3 + dc;
      if (r < 0 || r > 2 || c < 0 || c > 2) continue;
      final next = [...cells];
      next[e] = next[r * 3 + c];
      next[r * 3 + c] = 0;
      final nextKey = next.join(',');
      if (prev.containsKey(nextKey)) continue;
      prev[nextKey] = (key, r * 3 + c);
      queue.add(next);
    }
  }
  final taps = <(int, int)>[];
  var key = goal;
  while (prev[key] != null) {
    final (from, cell) = prev[key]!;
    taps.insert(0, (cell ~/ 3, cell % 3));
    key = from;
  }
  return taps;
}

void main() {
  group('GameSession', () {
    test('is ready with a solved board until started', () {
      final s = GameSession(Difficulty.easy);
      expect(s.state, GameState.ready);
      expect(s.board.isSolved, isTrue);
      expect(s.elapsed, Duration.zero);
      expect(s.tap(2, 1), isEmpty, reason: 'taps are ignored before start');
      expect(s.moves, 0);
    });

    test('board size follows the difficulty', () {
      expect(GameSession(Difficulty.easy).board.size, 3);
      expect(GameSession(Difficulty.medium).board.size, 4);
      expect(GameSession(Difficulty.hard).board.size, 5);
    });

    test('start shuffles, resets moves and starts the clock', () {
      final clock = ManualClock();
      final s = clock.session(Difficulty.medium, seed: 1)..start();
      expect(s.state, GameState.playing);
      expect(s.board.isSolved, isFalse);
      expect(s.moves, 0);
      clock.advance(const Duration(seconds: 42));
      expect(s.elapsed, const Duration(seconds: 42));
    });

    test('moves count every tile that slides; illegal taps count nothing', () {
      final s = GameSession(Difficulty.medium, random: Random(3))..start();
      final b = s.board;
      final farCol = b.emptyCol == 0 ? 3 : 0;
      final slid = s.tap(b.emptyRow, farCol);
      expect(s.moves, slid.length);
      expect(slid.length, greaterThanOrEqualTo(1));

      final before = s.moves;
      final diagonalRow = (b.emptyRow + 1) % 4;
      final diagonalCol = (b.emptyCol + 1) % 4;
      expect(s.tap(diagonalRow, diagonalCol), isEmpty);
      expect(s.moves, before);
    });

    test('solving wins the game, freezes the time and gives a high score', () {
      final clock = ManualClock();
      final s = clock.session(Difficulty.easy, seed: 5)..start();
      expect(() => s.toHighScore(), throwsStateError);

      final taps = solve3x3(s.board);
      for (final (r, c) in taps) {
        clock.advance(const Duration(seconds: 1));
        s.tap(r, c);
      }

      expect(s.state, GameState.won);
      expect(s.board.isSolved, isTrue);
      expect(s.moves, taps.length);
      final time = s.elapsed;
      clock.advance(const Duration(minutes: 5));
      expect(s.elapsed, time, reason: 'the clock stops on a win');
      expect(s.tap(2, 1), isEmpty, reason: 'no moves after winning');

      final score = s.toHighScore();
      expect(score.difficulty, Difficulty.easy);
      expect(score.moves, taps.length);
      expect(score.time, Duration(seconds: taps.length));
      expect(score.date, DateTime(2026, 1, 1, 12, 0, taps.length));
    });

    test('changing the clock of the device does not change the time', () {
      final clock = ManualClock();
      final s = clock.session(Difficulty.easy, seed: 5)..start();
      clock.advance(const Duration(seconds: 10));
      clock.now = clock.now.subtract(const Duration(hours: 1));
      expect(s.elapsed, const Duration(seconds: 10));
      for (final (r, c) in solve3x3(s.board)) {
        s.tap(r, c);
      }
      expect(s.toHighScore().time, const Duration(seconds: 10));
    });

    test('a pause does not count', () {
      final clock = ManualClock();
      final s = clock.session(Difficulty.easy, seed: 5);
      s.pause();
      s.resume();
      clock.advance(const Duration(seconds: 5));
      expect(s.elapsed, Duration.zero, reason: 'not started yet');

      s.start();
      for (var i = 0; i < 2; i++) {
        clock.advance(const Duration(seconds: 10));
        s.pause();
        s.pause();
        clock.advance(const Duration(minutes: 5));
        s.resume();
        s.resume();
      }
      clock.advance(const Duration(seconds: 1));
      expect(s.elapsed, const Duration(seconds: 21));

      for (final (r, c) in solve3x3(s.board)) {
        s.tap(r, c);
      }
      s.resume();
      clock.advance(const Duration(minutes: 5));
      expect(s.elapsed, const Duration(seconds: 21), reason: 'already won');

      s.start();
      expect(s.elapsed, Duration.zero);
    });

    test('starting again begins a fresh game', () {
      final s = GameSession(Difficulty.easy, random: Random(9))..start();
      for (final (r, c) in solve3x3(s.board)) {
        s.tap(r, c);
      }
      expect(s.state, GameState.won);
      s.start();
      expect(s.state, GameState.playing);
      expect(s.moves, 0);
      expect(s.board.isSolved, isFalse);
    });
  });
}
