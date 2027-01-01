import 'dart:convert';

import 'difficulty.dart';
import 'key_value_store.dart';

/// A finished game.
class HighScore {
  const HighScore({
    required this.difficulty,
    required this.moves,
    required this.time,
    required this.date,
  });

  final Difficulty difficulty;
  final int moves;
  final Duration time;
  final DateTime date;

  Map<String, Object> toJson() => {
    'difficulty': difficulty.index,
    'moves': moves,
    'timeMs': time.inMilliseconds,
    'date': date.toIso8601String(),
  };

  static HighScore fromJson(Map<String, dynamic> json) => HighScore(
    difficulty: Difficulty.fromIndex(json['difficulty'] as int),
    moves: json['moves'] as int,
    time: Duration(milliseconds: json['timeMs'] as int),
    date: DateTime.parse(json['date'] as String),
  );

  /// Faster first, then fewer moves, then older first.
  static int compare(HighScore a, HighScore b) {
    final byTime = a.time.compareTo(b.time);
    if (byTime != 0) return byTime;
    final byMoves = a.moves.compareTo(b.moves);
    if (byMoves != 0) return byMoves;
    return a.date.compareTo(b.date);
  }
}

/// Top [maxPerDifficulty] scores per difficulty, stored as JSON.
class HighScoreService {
  HighScoreService(this._store);

  static const storageKey = 'highscores';
  static const maxPerDifficulty = 10;

  final KeyValueStore _store;

  /// Adds [score]. Returns its 1-based rank, or null when it did not make the
  /// table.
  Future<int?> add(HighScore score) async {
    final all = getAll();
    final table = all.where((s) => s.difficulty == score.difficulty).toList()
      ..add(score)
      ..sort(HighScore.compare);
    final rank = table.indexOf(score);
    if (rank >= maxPerDifficulty) return null;

    final kept = [
      ...all.where((s) => s.difficulty != score.difficulty),
      ...table.take(maxPerDifficulty),
    ];
    await _store.setString(
      storageKey,
      jsonEncode(kept.map((s) => s.toJson()).toList()),
    );
    return rank + 1;
  }

  /// Scores for [difficulty], best first.
  List<HighScore> get(Difficulty difficulty) =>
      getAll().where((s) => s.difficulty == difficulty).toList()
        ..sort(HighScore.compare);

  /// Every stored score. A corrupt table reads as empty.
  List<HighScore> getAll() {
    final json = _store.getString(storageKey);
    if (json == null || json.isEmpty) return [];
    try {
      return (jsonDecode(json) as List)
          .map((e) => HighScore.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> clear() => _store.remove(storageKey);
}
