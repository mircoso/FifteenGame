import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'src/ads/ad_service.dart';
import 'src/app.dart';
import 'src/core/game_settings.dart';
import 'src/core/high_scores.dart';
import 'src/core/key_value_store.dart';

/// [KeyValueStore] backed by the platform preferences.
class PreferencesStore implements KeyValueStore {
  PreferencesStore(this._prefs);

  final SharedPreferencesWithCache _prefs;

  @override
  String? getString(String key) => _prefs.getString(key);

  @override
  Future<void> setString(String key, String value) =>
      _prefs.setString(key, value);

  @override
  Future<void> remove(String key) => _prefs.remove(key);
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  LicenseRegistry.addLicense(() async* {
    yield LicenseEntryWithLineBreaks(const [
      'Roboto font',
    ], await rootBundle.loadString('assets/fonts/LICENSE.txt'));
  });

  final prefs = await SharedPreferencesWithCache.create(
    cacheOptions: const SharedPreferencesWithCacheOptions(),
  );
  final store = PreferencesStore(prefs);
  final services = AppServices(
    settings: GameSettings(store),
    highScores: HighScoreService(store),
    ads: AdService(),
  );

  runApp(FifteenApp(services: services));

  // Consent form (if required) and ads start after the first frame, so the
  // game is usable straight away.
  services.ads.initialize();
}
