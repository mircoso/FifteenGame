import 'dart:math';

/// One tile sliding from one cell to the next one.
class TileMove {
  const TileMove(this.tile, this.fromRow, this.fromCol, this.toRow, this.toCol);

  final int tile;
  final int fromRow;
  final int fromCol;
  final int toRow;
  final int toCol;

  @override
  bool operator ==(Object other) =>
      other is TileMove &&
      other.tile == tile &&
      other.fromRow == fromRow &&
      other.fromCol == fromCol &&
      other.toRow == toRow &&
      other.toCol == toCol;

  @override
  int get hashCode => Object.hash(tile, fromRow, fromCol, toRow, toCol);

  @override
  String toString() => 'TileMove($tile: $fromRow,$fromCol -> $toRow,$toCol)';
}

/// A sliding-puzzle board. Tiles are numbered 1..size²-1; 0 is the empty cell.
class Board {
  Board(this.size) : _cells = List<int>.filled(size * size, 0) {
    if (size < 2) {
      throw ArgumentError.value(size, 'size', 'must be at least 2');
    }
    reset();
  }

  final int size;
  final List<int> _cells;
  int _emptyRow = 0;
  int _emptyCol = 0;

  int get emptyRow => _emptyRow;
  int get emptyCol => _emptyCol;

  /// The tile at [row], [col] (0 = empty).
  int at(int row, int col) => _cells[row * size + col];

  /// True when the tiles are in order with the empty cell last.
  bool get isSolved {
    for (var i = 0; i < _cells.length - 1; i++) {
      if (_cells[i] != i + 1) return false;
    }
    return true;
  }

  /// Puts the tiles back in order.
  void reset() {
    for (var i = 0; i < _cells.length - 1; i++) {
      _cells[i] = i + 1;
    }
    _cells[_cells.length - 1] = 0;
    _emptyRow = size - 1;
    _emptyCol = size - 1;
  }

  /// A cell can move when it holds a tile on the same row or column as the
  /// empty cell.
  bool canMove(int row, int col) =>
      _inside(row, col) &&
      !(row == _emptyRow && col == _emptyCol) &&
      (row == _emptyRow || col == _emptyCol);

  /// Slides the tile at [row], [col] and every tile between it and the empty
  /// cell one step towards the empty cell. Returns the moves, the one closest
  /// to the empty cell first; empty when the cell cannot move.
  List<TileMove> move(int row, int col) {
    if (!canMove(row, col)) return const [];

    final dRow = (row - _emptyRow).sign;
    final dCol = (col - _emptyCol).sign;
    final moves = <TileMove>[];

    var r = _emptyRow;
    var c = _emptyCol;
    while (r != row || c != col) {
      final fromRow = r + dRow;
      final fromCol = c + dCol;
      final tile = at(fromRow, fromCol);
      _set(r, c, tile);
      moves.add(TileMove(tile, fromRow, fromCol, r, c));
      r = fromRow;
      c = fromCol;
    }
    _set(row, col, 0);
    _emptyRow = row;
    _emptyCol = col;
    return moves;
  }

  /// Shuffles with random legal moves, so the result is always solvable.
  /// Never undoes the previous move, and never leaves the board solved.
  void shuffle(Random random, {int? steps}) {
    final count = steps ?? size * size * 25;
    do {
      int? prevRow;
      int? prevCol;
      for (var i = 0; i < count; i++) {
        final options = <(int, int)>[];
        for (final (dr, dc) in const [(1, 0), (-1, 0), (0, 1), (0, -1)]) {
          final r = _emptyRow + dr;
          final c = _emptyCol + dc;
          if (_inside(r, c) && !(r == prevRow && c == prevCol)) {
            options.add((r, c));
          }
        }
        final (r, c) = options[random.nextInt(options.length)];
        prevRow = _emptyRow;
        prevCol = _emptyCol;
        move(r, c);
      }
    } while (isSolved);
  }

  /// Position of [tile] on the board.
  (int row, int col) find(int tile) {
    final i = _cells.indexOf(tile);
    if (i < 0) throw ArgumentError.value(tile, 'tile', 'not on the board');
    return (i ~/ size, i % size);
  }

  bool _inside(int row, int col) =>
      row >= 0 && row < size && col >= 0 && col < size;

  void _set(int row, int col, int tile) => _cells[row * size + col] = tile;
}
