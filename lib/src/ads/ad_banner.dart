import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import 'ad_config.dart';
import 'ad_service.dart';

/// Anchored adaptive banner. Takes no space until an ad has loaded, and none
/// at all when ads are not allowed.
class AdBanner extends StatefulWidget {
  const AdBanner({super.key, required this.ads});

  final AdService ads;

  @override
  State<AdBanner> createState() => _AdBannerState();
}

class _AdBannerState extends State<AdBanner> {
  BannerAd? _ad;
  bool _loaded = false;
  double? _width;

  @override
  void initState() {
    super.initState();
    widget.ads.ready.addListener(_load);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final width = MediaQuery.sizeOf(context).width;
    if (width != _width) {
      _width = width;
      _load();
    }
  }

  Future<void> _load() async {
    final width = _width;
    if (!widget.ads.ready.value || width == null) return;

    final size = await AdSize.getLargeAnchoredAdaptiveBannerAdSize(
      width.truncate(),
    );
    if (!mounted || size == null) return;

    await _ad?.dispose();
    setState(() {
      _loaded = false;
      _ad = BannerAd(
        adUnitId: AdConfig.bannerId,
        size: size,
        request: const AdRequest(),
        listener: BannerAdListener(
          onAdLoaded: (_) {
            if (mounted) setState(() => _loaded = true);
          },
          onAdFailedToLoad: (ad, error) {
            debugPrint('Banner failed to load: ${error.message}');
            ad.dispose();
            if (mounted) setState(() => _ad = null);
          },
        ),
      )..load();
    });
  }

  @override
  void dispose() {
    widget.ads.ready.removeListener(_load);
    _ad?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ad = _ad;
    if (ad == null || !_loaded) return const SizedBox.shrink();
    return SafeArea(
      top: false,
      child: SizedBox(
        width: ad.size.width.toDouble(),
        height: ad.size.height.toDouble(),
        child: AdWidget(ad: ad),
      ),
    );
  }
}
