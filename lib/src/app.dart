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

/// Darker than [_primary], so white text on it is easy to read.
const _action = Color(0xFF2F62C9);

const _buttonText = TextStyle(fontSize: 17, fontWeight: FontWeight.w500);
final _buttonShape = RoundedRectangleBorder(
  borderRadius: BorderRadius.circular(10),
);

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
        toolbarHeight: 76, // room around the title, mostly for phones
      ),
      // Flat buttons: one filled main action per page, the others outlined.
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: _action,
          foregroundColor: Colors.white,
          minimumSize: const Size(64, 52),
          iconSize: 22,
          textStyle: _buttonText,
          shape: _buttonShape,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          backgroundColor: scheme.surfaceContainerLowest,
          foregroundColor: scheme.onSurface,
          minimumSize: const Size(64, 52),
          iconSize: 22,
          textStyle: _buttonText,
          side: BorderSide(color: scheme.outlineVariant),
          shape: _buttonShape,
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
