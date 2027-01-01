import 'dart:math';

import 'board.dart';
import 'difficulty.dart';
import 'high_scores.dart';
import 'hint.dart';

enum GameState { ready, playing, won }

/// One game: the board, the move counter and the clock.
class GameSession {
  GameSession(this.difficulty, {DateTime Function()? clock, Random? random})
    : board = Board(difficulty.boardSize),
      _clock = clock ?? DateTime.now,
      _random = random ?? Random();

  final Difficulty difficulty;
  final Board board;
  final DateTime Function() _clock;
  final Random _random;

  GameState _state = GameState.ready;
  int _moves = 0;
  int _hints = 0;
  (int row, int col)? _hint;
  DateTime? _startedAt;
  DateTime? _endedAt;

  GameState get state => _state;
  int get moves => _moves;

  /// How many hints were asked for in this game.
  int get hints => _hints;

  /// The cell suggested for the next move; gone after any move.
  (int row, int col)? get hint => _hint;

  /// Time since [start]; frozen once the game is won.
  Duration get elapsed {
    final start = _startedAt;
    if (start == null) return Duration.zero;
    return (_endedAt ?? _clock()).difference(start);
  }

  /// Shuffles the board and starts the clock.
  void start() {
    board.reset();
    board.shuffle(_random);
    _moves = 0;
    _hints = 0;
    _hint = null;
    _startedAt = _clock();
    _endedAt = null;
    _state = GameState.playing;
  }

  /// Suggests the next move in [hint]. Asking again before moving is free.
  void askHint() {
    if (_state != GameState.playing || _hint != null) return;
    _hint = findHint(board);
    _hints++;
  }

  /// Plays the cell at [row], [col]. Ignored unless a game is in progress.
  /// Each tile that slides counts as one move.
  List<TileMove> tap(int row, int col) {
    if (_state != GameState.playing) return const [];
    final slid = board.move(row, col);
    if (slid.isEmpty) return slid;
    _moves += slid.length;
    _hint = null;
    if (board.isSolved) {
      _endedAt = _clock();
      _state = GameState.won;
    }
    return slid;
  }

  /// The score of a won game.
  HighScore toHighScore() {
    if (_state != GameState.won) {
      throw StateError('The game is not won yet.');
    }
    return HighScore(
      difficulty: difficulty,
      moves: _moves,
      time: elapsed,
      date: _endedAt!,
    );
  }
}
