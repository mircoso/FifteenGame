import 'package:flutter/material.dart';

import '../core/difficulty.dart';
import '../core/game_settings.dart';
import 'page_width.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key, required this.settings});

  final GameSettings settings;

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  late Difficulty _difficulty = widget.settings.difficulty;

  Future<void> _select(Difficulty? value) async {
    if (value == null) return;
    setState(() => _difficulty = value);
    await widget.settings.setDifficulty(value);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: PageWidth(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card.outlined(
              child: RadioGroup<Difficulty>(
                groupValue: _difficulty,
                onChanged: _select,
                child: Column(
                  children: [
                    for (final d in Difficulty.values)
                      RadioListTile<Difficulty>(
                        value: d,
                        title: Text(
                          d.displayName,
                          style: const TextStyle(fontSize: 18),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
