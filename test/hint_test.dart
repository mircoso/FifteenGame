import 'dart:math';

import 'package:fifteen_game/src/core/board.dart';
import 'package:fifteen_game/src/core/difficulty.dart';
import 'package:fifteen_game/src/core/game_session.dart';
import 'package:fifteen_game/src/core/hint.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('a solved board has no hint', () {
    expect(findHint(Board(4)), isNull);
  });

  test('one move from the end, suggests that move', () {
    final board = Board(4)..move(2, 3);
    expect(findHint(board), (3, 3));
  });

  for (final (size, games, limit) in [
    (2, 20, 6),
    (3, 100, 31),
    (4, 60, 200),
    (5, 40, 450),
  ]) {
    test('following the hints solves $size×$size', () {
      for (var seed = 0; seed < games; seed++) {
        final board = Board(size)..shuffle(Random(seed));
        var moves = 0;
        while (!board.isSolved) {
          final (row, col) = findHint(board)!;
          expect(board.move(row, col), hasLength(1));
          expect(++moves, lessThanOrEqualTo(limit), reason: 'seed $seed');
        }
      }
    });
  }

  test('hints still work after ignoring one', () {
    final random = Random(1);
    final board = Board(4)..shuffle(random);
    for (var i = 0; i < 30; i++) {
      findHint(board);
      board.move(board.emptyRow, random.nextInt(4));
    }
    var moves = 0;
    while (!board.isSolved) {
      final (row, col) = findHint(board)!;
      board.move(row, col);
      expect(++moves, lessThanOrEqualTo(200));
    }
  });

  test('a session counts hints once per move and only while playing', () {
    final session = GameSession(Difficulty.easy, random: Random(1));
    session.askHint();
    expect(session.hint, isNull);
    expect(session.hints, 0);

    session.start();
    session.askHint();
    session.askHint();
    expect(session.hints, 1);
    final (row, col) = session.hint!;
    session.tap(row, col);
    expect(session.hint, isNull);

    session.askHint();
    expect(session.hints, 2);
    session.start();
    expect(session.hints, 0);
    expect(session.hint, isNull);
  });
}
