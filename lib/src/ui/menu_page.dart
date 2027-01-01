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
    Widget button(
      String text,
      IconData icon,
      String route, {
      bool main = false,
    }) {
      void open() => Navigator.pushNamed(context, route);
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.only(top: 12),
        child: main
            ? FilledButton.icon(
                onPressed: open,
                icon: Icon(icon),
                label: Text(text),
              )
            : OutlinedButton.icon(
                onPressed: open,
                icon: Icon(icon),
                label: Text(text),
              ),
      );
    }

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
                          const SizedBox(height: 8),
                          button(
                            'Game',
                            Icons.play_arrow_rounded,
                            Routes.game,
                            main: true,
                          ),
                          button('Settings', Icons.tune, Routes.settings),
                          button(
                            'Hit score',
                            Icons.emoji_events_outlined,
                            Routes.highScores,
                          ),
                          button('About', Icons.info_outline, Routes.about),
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
