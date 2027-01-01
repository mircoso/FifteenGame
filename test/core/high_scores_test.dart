import 'dart:convert';

import 'package:fifteen_game/src/core/difficulty.dart';
import 'package:fifteen_game/src/core/game_settings.dart';
import 'package:fifteen_game/src/core/high_scores.dart';
import 'package:fifteen_game/src/core/key_value_store.dart';
import 'package:flutter_test/flutter_test.dart';

HighScore score(
  int seconds, {
  int moves = 50,
  Difficulty d = Difficulty.medium,
  int day = 1,
}) => HighScore(
  difficulty: d,
  moves: moves,
  time: Duration(seconds: seconds),
  date: DateTime(2026, 1, day),
);

void main() {
  group('HighScoreService', () {
    late MemoryKeyValueStore store;
    late HighScoreService service;

    setUp(() {
      store = MemoryKeyValueStore();
      service = HighScoreService(store);
    });

    test('is empty at first', () {
      expect(service.getAll(), isEmpty);
      expect(service.get(Difficulty.easy), isEmpty);
    });

    test('ranks by time, then moves, then date', () async {
      expect(await service.add(score(60)), 1);
      expect(await service.add(score(30)), 1);
      expect(await service.add(score(60, moves: 40)), 2);
      expect(await service.add(score(60, moves: 40, day: 2)), 3);

      final times = service
          .get(Difficulty.medium)
          .map((s) => (s.time.inSeconds, s.moves, s.date.day));
      expect(times, [(30, 50, 1), (60, 40, 1), (60, 40, 2), (60, 50, 1)]);
    });

    test('keeps difficulties separate', () async {
      await service.add(score(10, d: Difficulty.easy));
      expect(await service.add(score(99, d: Difficulty.hard)), 1);
      expect(service.get(Difficulty.easy), hasLength(1));
      expect(service.get(Difficulty.hard), hasLength(1));
      expect(service.get(Difficulty.medium), isEmpty);
    });

    test('keeps only the best 10 per difficulty', () async {
      for (var i = 1; i <= 10; i++) {
        await service.add(score(i * 10));
      }
      await service.add(score(5, d: Difficulty.easy));
      expect(await service.add(score(1000)), isNull);
      expect(await service.add(score(15)), 2);
      final table = service.get(Difficulty.medium);
      expect(table, hasLength(10));
      expect(table.last.time.inSeconds, 90);
      expect(service.get(Difficulty.easy), hasLength(1));
    });

    test('survives a reload from the same store', () async {
      await service.add(score(42, moves: 7));
      final reloaded = HighScoreService(store).get(Difficulty.medium).single;
      expect(reloaded.time, const Duration(seconds: 42));
      expect(reloaded.moves, 7);
      expect(reloaded.date, DateTime(2026, 1, 1));
    });

    test('a corrupt table reads as empty and can be overwritten', () async {
      await store.setString(HighScoreService.storageKey, '{not json');
      expect(service.getAll(), isEmpty);
      expect(await service.add(score(1)), 1);
    });

    test('a table that is not a list reads as empty', () async {
      await store.setString(HighScoreService.storageKey, '{"moves": 1}');
      expect(service.getAll(), isEmpty);
    });

    test('invalid scores do not take the others away', () async {
      final good = score(10).toJson();
      await store.setString(
        HighScoreService.storageKey,
        jsonEncode([
          good,
          {...good}..remove('moves'),
          {...good, 'timeMs': -300000},
          {...good, 'timeMs': 'fast'},
          {...good, 'date': 'yesterday'},
          null,
          score(20).toJson(),
        ]),
      );
      List<int> seconds() => [
        for (final s in service.get(Difficulty.medium)) s.time.inSeconds,
      ];
      expect(seconds(), [10, 20]);
      expect(await service.add(score(15)), 2);
      expect(seconds(), [10, 15, 20]);
    });

    test('clear removes everything', () async {
      await service.add(score(1));
      await service.clear();
      expect(service.getAll(), isEmpty);
    });
  });

  group('GameSettings', () {
    test('defaults to medium', () {
      expect(GameSettings(MemoryKeyValueStore()).difficulty, Difficulty.medium);
    });

    test('stores the difficulty', () async {
      final store = MemoryKeyValueStore();
      await GameSettings(store).setDifficulty(Difficulty.hard);
      expect(GameSettings(store).difficulty, Difficulty.hard);
    });

    test('invalid stored values fall back to medium', () async {
      final store = MemoryKeyValueStore();
      for (final bad in ['7', '-1', 'abc', '']) {
        await store.setString(GameSettings.levelKey, bad);
        expect(GameSettings(store).difficulty, Difficulty.medium, reason: bad);
      }
    });
  });
}
