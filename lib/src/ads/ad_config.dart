import 'dart:io';

import 'package:flutter/foundation.dart';

/// AdMob ad unit ids. Debug and profile builds always use Google's public test
/// units (https://developers.google.com/admob/flutter/test-ads): clicking real
/// ads during development can get the AdMob account suspended.
///
/// The AdMob *application* ids live in android/app/src/main/AndroidManifest.xml
/// and ios/Runner/Info.plist.
abstract final class AdConfig {
  /// Show an interstitial at most once every this many games.
  static const gamesPerInterstitial = 3;

  static String get bannerId => Platform.isAndroid
      ? (kReleaseMode
            ? 'ca-app-pub-5549664777890806/6912197713'
            : 'ca-app-pub-3940256099942544/9214589741')
      : (kReleaseMode
            ? 'ca-app-pub-5549664777890806/5793244089'
            : 'ca-app-pub-3940256099942544/2435281174');

  static String get interstitialId => Platform.isAndroid
      ? (kReleaseMode
            ? 'ca-app-pub-5549664777890806/5106848372'
            : 'ca-app-pub-3940256099942544/1033173712')
      : (kReleaseMode
            ? 'ca-app-pub-5549664777890806/6093940064'
            : 'ca-app-pub-3940256099942544/4411468910');
}
