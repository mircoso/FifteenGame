import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

/// Opens the author's PayPal page. Web only: the app stores restrict links to
/// donations outside their own payment systems.
class DonateButton extends StatelessWidget {
  const DonateButton({super.key, this.visible = kIsWeb});

  static final url = Uri.parse('https://paypal.me/MircoSolato');

  final bool visible;

  @override
  Widget build(BuildContext context) => visible
      ? Padding(
          padding: const EdgeInsets.only(top: 16),
          child: OutlinedButton.icon(
            onPressed: () => launchUrl(url),
            icon: const Icon(Icons.favorite_border, color: Color(0xFFD6336C)),
            label: const Text('Donate'),
          ),
        )
      : const SizedBox.shrink();
}
