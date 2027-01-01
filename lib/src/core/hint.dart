import 'board.dart';

/// The cell to play next to get closer to the solution, or null when the board
/// is solved. It is always next to the empty cell.
///
/// Solves the board the way people do: the top row, then the left column, and
/// so on until a 3×3 block is left. The best way through a whole 5×5 board
/// would take far too long to find, while each of these steps is quick. Every
/// step is the shortest possible and never disturbs the previous ones, so
/// following the hints always ends, whatever was played in between.
(int row, int col)? findHint(Board board) {
  final size = board.size;
  final locked = List<bool>.filled(size * size, false);
  for (final tiles in _steps(size)) {
    final cell = _firstMove(board, tiles, locked);
    if (cell != null) return (cell ~/ size, cell % size);
    for (final tile in tiles) {
      locked[tile - 1] = true;
    }
  }
  return null;
}

/// The groups of tiles to put in place, in order.
Iterable<List<int>> _steps(int size) sync* {
  var k = 0;
  for (; size - k > 3; k++) {
    yield* _pairs([for (var col = k; col < size; col++) k * size + col + 1]);
    yield* _pairs([
      for (var row = k + 1; row < size; row++) row * size + k + 1,
    ]);
  }
  yield [
    for (var row = k; row < size; row++)
      for (var col = k; col < size; col++)
        if (row * size + col + 1 < size * size) row * size + col + 1,
  ];
}

/// Splits a line in pairs. The last two tiles must go together: with only one
/// cell left, the last one could not get in.
Iterable<List<int>> _pairs(List<int> line) sync* {
  var i = 0;
  if (line.length.isOdd) yield [line[i++]];
  for (; i < line.length; i += 2) {
    yield [line[i], line[i + 1]];
  }
}

/// A* over the positions of the empty cell and of [tiles] only. Returns the
/// first cell to play, or null when [tiles] are already in place.
int? _firstMove(Board board, List<int> tiles, List<bool> locked) {
  final size = board.size;
  final cells = size * size;

  int distance(int tile, int cell) {
    final goal = tile - 1;
    return (cell ~/ size - goal ~/ size).abs() +
        (cell % size - goal % size).abs();
  }

  // Positions packed in one number, the empty cell last. At most 9 digits in
  // base 25, which is still exact in JavaScript.
  int pack(List<int> positions) => positions.fold(0, (n, p) => n * cells + p);
  List<int> unpack(int state) {
    final positions = List<int>.filled(tiles.length + 1, 0);
    for (var i = tiles.length; i >= 0; i--) {
      positions[i] = state % cells;
      state ~/= cells;
    }
    return positions;
  }

  int index((int, int) cell) => cell.$1 * size + cell.$2;
  final start = [
    for (final tile in tiles) index(board.find(tile)),
    board.emptyRow * size + board.emptyCol,
  ];
  var estimate = 0;
  for (var i = 0; i < tiles.length; i++) {
    estimate += distance(tiles[i], start[i]);
  }
  if (estimate == 0) return null;

  final best = <int, int>{pack(start): 0};
  // Open states by estimated total length: (state, moves so far, first cell).
  final open = <int, List<(int, int, int)>>{
    estimate: [(pack(start), 0, -1)],
  };
  for (var total = estimate; ; total++) {
    final bucket = open[total];
    // A move changes the estimate by 0 or 2, so there can be gaps of one.
    while (bucket != null && bucket.isNotEmpty) {
      final (state, moves, first) = bucket.removeLast();
      if (best[state]! < moves) continue;
      final left = total - moves;
      if (left == 0) return first;

      final positions = unpack(state);
      final empty = positions.last;
      final row = empty ~/ size;
      final col = empty % size;
      for (final next in [
        if (row > 0) empty - size,
        if (row < size - 1) empty + size,
        if (col > 0) empty - 1,
        if (col < size - 1) empty + 1,
      ]) {
        if (locked[next]) continue;
        final moved = positions.indexOf(next);
        var newLeft = left;
        if (moved >= 0) {
          newLeft +=
              distance(tiles[moved], empty) - distance(tiles[moved], next);
          positions[moved] = empty;
        }
        positions[tiles.length] = next;
        final newState = pack(positions);
        positions[tiles.length] = empty;
        if (moved >= 0) positions[moved] = next;

        final newMoves = moves + 1;
        if (newMoves >= (best[newState] ?? 1 << 30)) continue;
        best[newState] = newMoves;
        (open[newMoves + newLeft] ??= []).add((
          newState,
          newMoves,
          first < 0 ? next : first,
        ));
      }
    }
    open.remove(total);
    if (open.isEmpty) throw StateError('This board cannot be solved.');
  }
}
