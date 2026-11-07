import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../ads/ad_service.dart';

class AboutPage extends StatelessWidget {
  const AboutPage({super.key, required this.ads});

  final AdService ads;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: const Text('About')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Image.asset('assets/icon/icon.png', width: 120, height: 120),
              const SizedBox(height: 16),
              Text('Fifteen Game', style: text.headlineMedium),
              const SizedBox(height: 8),
              FutureBuilder(
                future: PackageInfo.fromPlatform(),
                builder: (context, snapshot) => Text(
                  snapshot.hasData
                      ? 'Version ${snapshot.data!.version} (${snapshot.data!.buildNumber})'
                      : '',
                  style: text.bodyLarge,
                ),
              ),
              const SizedBox(height: 24),
              Text('Thanks to Mircoso Developer', style: text.titleMedium),
              ValueListenableBuilder(
                valueListenable: ads.privacyOptionsRequired,
                builder: (context, required, _) => required
                    ? Padding(
                        padding: const EdgeInsets.only(top: 32),
                        child: OutlinedButton(
                          onPressed: ads.showPrivacyOptions,
                          child: const Text('Privacy settings'),
                        ),
                      )
                    : const SizedBox.shrink(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
