# Fifteen Game

Sliding-puzzle game (3×3, 4×4, 5×5) for Android, iOS and the web, built with Flutter.

## Structure

| Folder | What it holds |
|---|---|
| `lib/src/core` | Game logic with no UI dependency: board, moves, shuffle, hints, game session, high scores, settings |
| `lib/src/ui` | Screens: menu, game, settings, high scores, about |
| `lib/src/ads` | AdMob (`google_mobile_ads`): GDPR consent, banner, interstitial |
| `test/core` | Unit tests for the game logic |
| `assets` | Tile images, app icon, Roboto font |
| `web` | Web page, manifest, privacy page, security headers |
| `tool` | Web build script and service worker template |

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

## Web app (PWA)

```bash
dart run tool/build_web.dart
```

This writes the site to `build/web`, with a service worker that makes the game
work offline after the first visit. A new version is loaded by itself when the app is
opened or comes back on screen, but never during a game. The game's files are all served
from the site itself: no CDN, no Google Fonts. The only outside request is the visit count
(GoatCounter, no cookies), made only on `fifteen.mircoso.com`: see
`web/flutter_bootstrap.js` and `web/_headers`. Ads are off for now (see below). Arrow keys move the tiles.

The site is hosted on Cloudflare (`wrangler.jsonc`, static files only) at
`fifteen.mircoso.com`. Response headers are in `web/_headers`.

To publish from your own machine, sign in once with `npx wrangler login`, then:

```bash
npx wrangler@4.177.0 deploy
```

GitHub Actions can publish every push to `master` instead. It stays off until the
repository has:

- the secrets `CLOUDFLARE_API_TOKEN` (limited to Workers and the mircoso.com zone)
  and `CLOUDFLARE_ACCOUNT_ID`
- the variable `CLOUDFLARE_DEPLOY` set to `true`

## Ads

### Web (AdSense)

The page has room for one banner below the game. While `enabled` in `web_ads.json` is
`false`, the site holds no trace of ads. To switch it on, in this order:

1. Wait until AdSense approves `mircoso.com` (its `ads.txt` also covers the
   subdomains).
2. Publish the GDPR message under Privacy & messaging. One message, in the name of
   mircoso.com, covers every app on its subdomains.
3. Leave Auto ads off: they would also appear over the game.
4. Put the number of this game's own display unit in `slot`. Never use the unit of
   another app: the earnings of each one must stay separate.
5. Set `enabled` to `true`.
6. Run `dart run tool/build_web.dart` and publish. The privacy page and the
   security headers of the game page change by themselves.

A copy of the site must use its own ids, or leave ads off.

### Android and iOS (AdMob)

Debug and profile builds use Google's public test ad units; release builds use the
real ones (`lib/src/ads/ad_config.dart`). The AdMob application ids are in
`android/app/src/main/AndroidManifest.xml` and `ios/Runner/Info.plist`.

On start the app asks for consent through Google's User Messaging Platform when the
user is in a region that requires it (EEA, UK, Switzerland). The GDPR message itself
must be created and published in the AdMob console (Privacy & messaging); until then
no form is shown. Users can change their choice from the About page.

## License

Copyright © 2019–2027 Mirco Solato.

The code and the tile images are free software under the
[GNU Affero General Public License](LICENSE), version 3 or later. In short: you may
use, study, change and share them, also commercially, but a modified version that
you distribute **or run as a website** must offer its source under the same license.
There is no warranty.

Additional permission under section 7 of the AGPL: you may combine this program with
the Google Mobile Ads SDK and the Google User Messaging Platform SDK, and convey the
result, without the AGPL applying to those SDKs. You may also convey it through the
Apple App Store and Google Play under their terms, as long as the source stays
available under the AGPL.

The Fifteen Game and Mircoso names and the app icon are not covered by the license:
see [TRADEMARKS.md](TRADEMARKS.md). The Roboto font is under the Apache License 2.0
(`assets/fonts/LICENSE.txt`).

To contribute, read [CONTRIBUTING.md](CONTRIBUTING.md). To report a vulnerability,
read [SECURITY.md](SECURITY.md).
