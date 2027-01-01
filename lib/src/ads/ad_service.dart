import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import 'ad_config.dart';

/// Ads behind the GDPR consent (Google UMP): asks for consent when the user
/// needs to give it, then starts the Mobile Ads SDK and keeps an interstitial
/// ready for every [AdConfig.gamesPerInterstitial]-th game.
class AdService {
  /// True once the SDK is started and ads may be requested.
  final ValueNotifier<bool> ready = ValueNotifier(false);

  /// True when the user must be able to reopen the consent form (EU users).
  final ValueNotifier<bool> privacyOptionsRequired = ValueNotifier(false);

  InterstitialAd? _interstitial;
  int _gamesStarted = 0;
  bool _initializing = false;

  /// Gathers consent (showing the form if required), then starts the SDK.
  /// Safe to call more than once. Never throws: without consent or network
  /// the game simply runs without ads. AdMob only exists on Android and
  /// iOS: the web page has its own banner (web/ads.js).
  Future<void> initialize() async {
    if (kIsWeb || _initializing || ready.value) return;
    _initializing = true;
    try {
      await _gatherConsent();
      await _updatePrivacyOptionsStatus();
      if (await ConsentInformation.instance.canRequestAds()) {
        await MobileAds.instance.initialize();
        ready.value = true;
        _loadInterstitial();
      }
    } catch (e) {
      debugPrint('Ads disabled: $e');
    } finally {
      _initializing = false;
    }
  }

  /// Reopens the consent form so the user can change their choice.
  Future<void> showPrivacyOptions() async {
    final done = Completer<void>();
    ConsentForm.showPrivacyOptionsForm((FormError? error) {
      if (error != null) debugPrint('Privacy options: ${error.message}');
      done.complete();
    });
    await done.future;
    if (!ready.value) await initialize();
  }

  /// Call before a game starts. Every few games shows an interstitial and
  /// completes when it is closed, so the game clock does not run behind it.
  Future<void> beforeGameStart() async {
    _gamesStarted++;
    if (_gamesStarted % AdConfig.gamesPerInterstitial != 0) return;
    final ad = _interstitial;
    if (ad == null) return;
    _interstitial = null;

    final closed = Completer<void>();
    late final AppLifecycleListener lifecycle;
    void finish() {
      if (closed.isCompleted) return;
      lifecycle.dispose();
      ad.dispose();
      _loadInterstitial();
      closed.complete();
    }

    // The plugin's dismiss event does not always reach Dart (seen on an
    // API 35 emulator), so coming back to the foreground after the ad's
    // full-screen activity also counts as closed.
    var hidden = false;
    lifecycle = AppLifecycleListener(
      onHide: () => hidden = true,
      onResume: () {
        if (hidden) finish();
      },
    );
    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (_) => finish(),
      onAdFailedToShowFullScreenContent: (_, error) {
        debugPrint('Interstitial failed to show: ${error.message}');
        finish();
      },
    );
    try {
      await ad.show();
    } catch (e) {
      debugPrint('Interstitial failed to show: $e');
      finish();
    }
    await closed.future.timeout(const Duration(minutes: 2), onTimeout: finish);
  }

  Future<void> _gatherConsent() {
    final done = Completer<void>();
    ConsentInformation.instance.requestConsentInfoUpdate(
      ConsentRequestParameters(),
      () => ConsentForm.loadAndShowConsentFormIfRequired((FormError? error) {
        if (error != null) debugPrint('Consent form: ${error.message}');
        done.complete();
      }),
      (FormError error) {
        // Offline or misconfigured: canRequestAds() still reflects any
        // consent given in a previous session.
        debugPrint('Consent info: ${error.message}');
        done.complete();
      },
    );
    return done.future;
  }

  Future<void> _updatePrivacyOptionsStatus() async {
    privacyOptionsRequired.value =
        await ConsentInformation.instance
            .getPrivacyOptionsRequirementStatus() ==
        PrivacyOptionsRequirementStatus.required;
  }

  void _loadInterstitial() {
    InterstitialAd.load(
      adUnitId: AdConfig.interstitialId,
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) => _interstitial = ad,
        onAdFailedToLoad: (error) =>
            debugPrint('Interstitial failed to load: ${error.message}'),
      ),
    );
  }
}
