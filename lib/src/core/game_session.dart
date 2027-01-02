import 'dart:math';

import 'board.dart';
import 'difficulty.dart';
import 'high_scores.dart';
import 'hint.dart';

enum GameState { ready, playing, won }

/// One game: the board, the move counter and the clock.
class GameSession {
  /// [clock] only dates the score. The game is timed with [uptime], which must
  /// never go back, unlike the clock of the device.
  GameSession(
    this.difficulty, {
    DateTime Function()? clock,
    Duration Function()? uptime,
    Random? random,
  }) : board = Board(difficulty.boardSize),
       _clock = clock ?? DateTime.now,
       _uptime = uptime ?? _stopwatchTime,
       _random = random ?? Random();

  static final _stopwatch = Stopwatch()..start();
  static Duration _stopwatchTime() => _stopwatch.elapsed;

  final Difficulty difficulty;
  final Board board;
  final DateTime Function() _clock;
  final Duration Function() _uptime;
  final Random _random;

  GameState _state = GameState.ready;
  int _moves = 0;
  int _hints = 0;
  (int row, int col)? _hint;
  DateTime? _wonAt;

  /// Time played up to the last pause.
  Duration _played = Duration.zero;

  /// The uptime when the clock last started; null while it is stopped.
  Duration? _runningSince;

  GameState get state => _state;
  int get moves => _moves;

  /// How many hints were asked for in this game.
  int get hints => _hints;

  /// The cell suggested for the next move; gone after any move.
  (int row, int col)? get hint => _hint;

  /// Time played since [start], without the pauses; frozen once the game is won.
  Duration get elapsed {
    final since = _runningSince;
    return since == null ? _played : _played + (_uptime() - since);
  }

  /// Shuffles the board and starts the clock.
  void start() {
    board.reset();
    board.shuffle(_random);
    _moves = 0;
    _hints = 0;
    _hint = null;
    _wonAt = null;
    _played = Duration.zero;
    _runningSince = _uptime();
    _state = GameState.playing;
  }

  /// Stops the clock until [resume].
  void pause() {
    _played = elapsed;
    _runningSince = null;
  }

  /// Restarts the clock of a paused game.
  void resume() {
    if (_state == GameState.playing) _runningSince ??= _uptime();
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
      pause();
      _wonAt = _clock();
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
      date: _wonAt!,
    );
  }
}
