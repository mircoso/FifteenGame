import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../ads/ad_service.dart';
import 'donate_button.dart';

class AboutPage extends StatelessWidget {
  const AboutPage({super.key, required this.ads});

  final AdService ads;

  /// The AGPL asks network users to be offered the source: keep this link, and
  /// point it at your own repository if you publish a modified version.
  static final sourceUrl = Uri.parse('https://github.com/mircoso/FifteenGame');

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: const Text('About')),
      body: Center(
        child: SingleChildScrollView(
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
              const SizedBox(height: 8),
              const Text(
                '© 2019–2027 Mirco Solato\n'
                'Free software under the GNU AGPL v3 or later, '
                'without any warranty.',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Wrap(
                alignment: WrapAlignment.center,
                children: [
                  TextButton(
                    onPressed: () => launchUrl(sourceUrl),
                    child: const Text('Source code'),
                  ),
                  TextButton(
                    onPressed: () => showLicensePage(
                      context: context,
                      applicationName: 'Fifteen Game',
                    ),
                    child: const Text('Licenses'),
                  ),
                  if (kIsWeb)
                    TextButton(
                      onPressed: () => launchUrl(Uri.base.resolve('privacy/')),
                      child: const Text('Privacy'),
                    ),
                ],
              ),
              const DonateButton(),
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
