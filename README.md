# Fifteen Game

Sliding-puzzle game (3×3, 4×4, 5×5) for Android and iOS, built with Flutter.

## Structure

| Folder | What it holds |
|---|---|
| `lib/src/core` | Game logic with no UI dependency: board, moves, shuffle, game session, high scores, settings |
| `lib/src/ui` | Screens: menu, game, settings, high scores, about |
| `lib/src/ads` | AdMob (`google_mobile_ads`): GDPR consent, banner, interstitial |
| `test/core` | Unit tests for the game logic |
| `assets` | Tile images and the app icon |

## Prerequisites

- Flutter SDK (stable)
- Android SDK with an emulator or a device (`flutter doctor` lists what is missing)
- A Mac with Xcode for iOS builds

## Common commands

```bash
flutter test
```

```bash
flutter run
```

```bash
flutter build appbundle
```

After changing `assets/icon/icon.png`, regenerate the launcher icons:

```bash
dart run flutter_launcher_icons
```

## Ads

Debug and profile builds use Google's public test ad units; release builds use the
real ones (`lib/src/ads/ad_config.dart`). The AdMob application ids are in
`android/app/src/main/AndroidManifest.xml` and `ios/Runner/Info.plist`.

On start the app asks for consent through Google's User Messaging Platform when the
user is in a region that requires it (EEA, UK, Switzerland). The GDPR message itself
must be created and published in the AdMob console (Privacy & messaging); until then
no form is shown. Users can change their choice from the About page.
