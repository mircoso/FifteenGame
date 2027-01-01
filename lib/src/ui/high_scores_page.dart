import 'package:flutter/material.dart';

import '../core/difficulty.dart';
import '../core/high_scores.dart';
import 'format.dart';
import 'page_width.dart';

class HighScoresPage extends StatefulWidget {
  const HighScoresPage({
    super.key,
    required this.highScores,
    required this.initial,
  });

  final HighScoreService highScores;
  final Difficulty initial;

  @override
  State<HighScoresPage> createState() => _HighScoresPageState();
}

class _HighScoresPageState extends State<HighScoresPage> {
  late Difficulty _difficulty = widget.initial;

  Future<void> _clear() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear high scores'),
        content: const Text('Delete every high score, for all difficulties?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (ok != true) return;
    await widget.highScores.clear();
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final scores = widget.highScores.get(_difficulty);
    final localizations = MaterialLocalizations.of(context);
    final header = Theme.of(context).textTheme.titleMedium
        ?.copyWith(fontWeight: FontWeight.bold);
    const cell = TextStyle(fontSize: 17);

    Widget row(List<String> values, TextStyle? style) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          SizedBox(width: 40, child: Text(values[0], style: style)),
          Expanded(flex: 3, child: Text(values[1], style: style)),
          Expanded(flex: 3, child: Text(values[2], style: style)),
          Expanded(flex: 3, child: Text(values[3], style: style)),
        ],
      ),
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Hit score'),
        actions: [
          TextButton(
            onPressed: _clear,
            style: TextButton.styleFrom(foregroundColor: Colors.white),
            child: const Text('Clear'),
          ),
        ],
      ),
      body: PageWidth(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            DropdownButton<Difficulty>(
              value: _difficulty,
              isExpanded: true,
              items: [
                for (final d in Difficulty.values)
                  DropdownMenuItem(value: d, child: Text(d.displayName)),
              ],
              onChanged: (d) => setState(() => _difficulty = d ?? _difficulty),
            ),
            const SizedBox(height: 8),
            row(const ['#', 'Time', 'Moves', 'Date'], header),
            if (scores.isEmpty)
              const Padding(
                padding: EdgeInsets.only(top: 32),
                child: Center(child: Text('No games solved yet.', style: cell)),
              )
            else
              for (final (i, s) in scores.indexed)
                row([
                  '${i + 1}',
                  formatDuration(s.time),
                  '${s.moves}',
                  localizations.formatShortDate(s.date),
                ], cell),
          ],
        ),
      ),
    );
  }
}
