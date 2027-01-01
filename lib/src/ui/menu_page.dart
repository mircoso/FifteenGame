import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../ads/ad_banner.dart';
import '../app.dart';
import 'donate_button.dart';

class MenuPage extends StatelessWidget {
  const MenuPage({super.key, required this.services});

  final AppServices services;

  @override
  Widget build(BuildContext context) {
    Widget button(String text, String route) => Padding(
      padding: const EdgeInsets.only(top: 16),
      child: FilledButton(
        onPressed: () => Navigator.pushNamed(context, route),
        child: Text(text),
      ),
    );

    // No app bar here: set the status bar icons for the page background.
    final dark = Theme.of(context).brightness == Brightness.dark;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: dark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
      child: Scaffold(
        body: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: Center(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: 28),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 420),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'Fifteen Game',
                            style: Theme.of(context).textTheme.displaySmall
                                ?.copyWith(fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 20),
                          Image.asset(
                            'assets/tiles/15.png',
                            width: 120,
                            height: 120,
                          ),
                          const SizedBox(height: 4),
                          button('Game', Routes.game),
                          button('Settings', Routes.settings),
                          button('Hit score', Routes.highScores),
                          button('About', Routes.about),
                          const DonateButton(),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              AdBanner(ads: services.ads),
            ],
          ),
        ),
      ),
    );
  }
}
