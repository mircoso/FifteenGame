import 'difficulty.dart';
import 'key_value_store.dart';

/// User settings, persisted in a [KeyValueStore].
class GameSettings {
  GameSettings(this._store);

  static const levelKey = 'level';

  final KeyValueStore _store;

  Difficulty get difficulty =>
      Difficulty.fromIndex(int.tryParse(_store.getString(levelKey) ?? ''));

  Future<void> setDifficulty(Difficulty value) =>
      _store.setString(levelKey, value.index.toString());
}
