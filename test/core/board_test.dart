import 'dart:math';

import 'package:fifteen_game/src/core/board.dart';
import 'package:flutter_test/flutter_test.dart';

/// Inversions plus (for even sizes) the empty cell's row decide solvability.
bool isSolvable(Board b) {
  final tiles = <int>[];
  for (var r = 0; r < b.size; r++) {
    for (var c = 0; c < b.size; c++) {
      if (b.at(r, c) != 0) tiles.add(b.at(r, c));
    }
  }
  var inversions = 0;
  for (var i = 0; i < tiles.length; i++) {
    for (var j = i + 1; j < tiles.length; j++) {
      if (tiles[i] > tiles[j]) inversions++;
    }
  }
  if (b.size.isOdd) return inversions.isEven;
  final emptyRowFromBottom = b.size - b.emptyRow;
  return (inversions + emptyRowFromBottom).isOdd;
}

void main() {
  group('Board', () {
    test('starts solved with the empty cell last', () {
      final b = Board(4);
      expect(b.isSolved, isTrue);
      expect(b.at(0, 0), 1);
      expect(b.at(3, 2), 15);
      expect((b.emptyRow, b.emptyCol), (3, 3));
    });

    test('rejects sizes below 2', () {
      expect(() => Board(1), throwsArgumentError);
    });

    test('only cells in line with the empty cell can move', () {
      final b = Board(3);
      expect(b.canMove(2, 0), isTrue);
      expect(b.canMove(0, 2), isTrue);
      expect(b.canMove(0, 0), isFalse);
      expect(b.canMove(2, 2), isFalse, reason: 'the empty cell itself');
      expect(b.canMove(3, 2), isFalse, reason: 'outside the board');
      expect(b.move(0, 0), isEmpty);
    });

    test('moving an adjacent tile swaps it with the empty cell', () {
      final b = Board(3);
      final moves = b.move(2, 1);
      expect(moves, [const TileMove(8, 2, 1, 2, 2)]);
      expect(b.at(2, 2), 8);
      expect(b.at(2, 1), 0);
      expect((b.emptyRow, b.emptyCol), (2, 1));
      expect(b.isSolved, isFalse);
    });

    test('moving a distant tile slides the whole segment', () {
      final b = Board(4);
      final moves = b.move(3, 0);
      expect(moves, [
        const TileMove(15, 3, 2, 3, 3),
        const TileMove(14, 3, 1, 3, 2),
        const TileMove(13, 3, 0, 3, 1),
      ]);
      expect([b.at(3, 0), b.at(3, 1), b.at(3, 2), b.at(3, 3)], [0, 13, 14, 15]);
    });

    test('vertical slides work too', () {
      final b = Board(3);
      final moves = b.move(0, 2);
      expect(moves.map((m) => m.tile), [6, 3]);
      expect([b.at(0, 2), b.at(1, 2), b.at(2, 2)], [0, 3, 6]);
    });

    test('undoing a move solves the board again', () {
      final b = Board(3);
      b.move(0, 2);
      b.move(2, 2);
      expect(b.isSolved, isTrue);
    });

    test('shuffle never leaves the board solved and stays solvable', () {
      for (final size in [3, 4, 5]) {
        for (var seed = 0; seed < 50; seed++) {
          final b = Board(size)..shuffle(Random(seed));
          expect(b.isSolved, isFalse);
          expect(isSolvable(b), isTrue, reason: 'size $size seed $seed');
        }
      }
    });

    test('shuffle keeps every tile exactly once', () {
      final b = Board(5)..shuffle(Random(7));
      final seen = <int>{};
      for (var r = 0; r < 5; r++) {
        for (var c = 0; c < 5; c++) {
          seen.add(b.at(r, c));
        }
      }
      expect(seen, Set<int>.from(List.generate(25, (i) => i)));
    });

    test('find returns the position of a tile', () {
      final b = Board(3);
      expect(b.find(5), (1, 1));
      expect(b.find(0), (2, 2));
      expect(() => b.find(9), throwsArgumentError);
    });
  });
}
