import 'package:flutter/material.dart';

import 'ads/ad_service.dart';
import 'core/game_settings.dart';
import 'core/high_scores.dart';
import 'ui/about_page.dart';
import 'ui/game_page.dart';
import 'ui/high_scores_page.dart';
import 'ui/menu_page.dart';
import 'ui/settings_page.dart';

/// Shared services, created once in main().
class AppServices {
  const AppServices({
    required this.settings,
    required this.highScores,
    required this.ads,
  });

  final GameSettings settings;
  final HighScoreService highScores;
  final AdService ads;
}

abstract final class Routes {
  static const menu = '/';
  static const game = '/game';
  static const settings = '/settings';
  static const highScores = '/highscores';
  static const about = '/about';
}

const _primary = Color(0xFF6495ED);

class FifteenApp extends StatelessWidget {
  const FifteenApp({super.key, required this.services});

  final AppServices services;

  ThemeData _theme(Brightness brightness) {
    final scheme = ColorScheme.fromSeed(
      seedColor: _primary,
      brightness: brightness,
    );
    return ThemeData(
      colorScheme: scheme,
      appBarTheme: const AppBarTheme(
        backgroundColor: _primary,
        foregroundColor: Colors.white,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: _primary,
          foregroundColor: Colors.white,
          minimumSize: const Size.fromHeight(52),
          textStyle: const TextStyle(fontSize: 20),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Fifteen Game',
      debugShowCheckedModeBanner: false,
      theme: _theme(Brightness.light),
      darkTheme: _theme(Brightness.dark),
      initialRoute: Routes.menu,
      routes: {
        Routes.menu: (_) => MenuPage(services: services),
        Routes.game: (_) => GamePage(services: services),
        Routes.settings: (_) => SettingsPage(settings: services.settings),
        Routes.highScores: (_) => HighScoresPage(
          highScores: services.highScores,
          initial: services.settings.difficulty,
        ),
        Routes.about: (_) => AboutPage(ads: services.ads),
      },
    );
  }
}
