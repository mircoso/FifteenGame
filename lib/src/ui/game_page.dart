import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../ads/ad_banner.dart';
import '../app.dart';
import '../core/game_session.dart';
import 'format.dart';
import 'page_width.dart';

enum _WinChoice { newGame, highScores, menu }

class GamePage extends StatefulWidget {
  const GamePage({super.key, required this.services});

  final AppServices services;

  @override
  State<GamePage> createState() => _GamePageState();
}

class _GamePageState extends State<GamePage> {
  late final GameSession _session = GameSession(
    widget.services.settings.difficulty,
  );
  Timer? _ticker;

  static const _slideDuration = Duration(milliseconds: 90);
  static const _gap = 2.0;

  bool _starting = false;

  Future<void> _start() async {
    if (_starting) return;
    _starting = true;
    _ticker?.cancel();
    try {
      await widget.services.ads.beforeGameStart();
    } catch (e) {
      // An ad problem must never block the game.
      debugPrint('Interstitial error: $e');
    } finally {
      _starting = false;
    }
    if (!mounted) return;
    setState(_session.start);
    _ticker = Timer.periodic(const Duration(milliseconds: 250), (_) {
      if (mounted) setState(() {});
    });
  }

  void _tap(int tile) {
    final (row, col) = _session.board.find(tile);
    _play(row, col);
  }

  /// Arrow keys push the tile next to the empty cell in that direction.
  void _push(int dRow, int dCol) {
    final board = _session.board;
    _play(board.emptyRow - dRow, board.emptyCol - dCol);
  }

  Future<void> _play(int row, int col) async {
    final moves = _session.tap(row, col);
    if (moves.isEmpty) return;
    setState(() {});
    if (_session.state == GameState.won) {
      _ticker?.cancel();
      await Future<void>.delayed(_slideDuration * 2);
      await _onWon();
    }
  }

  Future<void> _onWon() async {
    final score = _session.toHighScore();
    final rank = await widget.services.highScores.add(score);
    if (!mounted) return;

    final message = StringBuffer(
      'Solved in ${formatDuration(score.time)} with ${score.moves} moves.',
    );
    if (rank != null) message.write('\nNew high score: #$rank!');

    final choice = await showDialog<_WinChoice>(
      context: context,
      builder: (context) => SimpleDialog(
        title: Text(message.toString(), style: const TextStyle(fontSize: 18)),
        children: [
          for (final (value, label) in const [
            (_WinChoice.newGame, 'New game'),
            (_WinChoice.highScores, 'Hit score'),
            (_WinChoice.menu, 'Menu'),
          ])
            SimpleDialogOption(
              onPressed: () => Navigator.pop(context, value),
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
              child: Text(label, style: const TextStyle(fontSize: 16)),
            ),
        ],
      ),
    );
    if (!mounted) return;
    switch (choice) {
      case _WinChoice.newGame:
        _start();
      case _WinChoice.highScores:
        Navigator.pushReplacementNamed(context, Routes.highScores);
      case _WinChoice.menu:
        Navigator.pop(context);
      case null:
        break;
    }
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final playing = _session.state == GameState.playing;

    return Scaffold(
      appBar: AppBar(title: Text(_session.difficulty.displayName)),
      body: CallbackShortcuts(
        bindings: {
          const SingleActivator(LogicalKeyboardKey.arrowUp): () => _push(-1, 0),
          const SingleActivator(LogicalKeyboardKey.arrowDown): () =>
              _push(1, 0),
          const SingleActivator(LogicalKeyboardKey.arrowLeft): () =>
              _push(0, -1),
          const SingleActivator(LogicalKeyboardKey.arrowRight): () =>
              _push(0, 1),
        },
        child: Focus(autofocus: true, child: _buildBody(context, playing)),
      ),
    );
  }

  Widget _buildBody(BuildContext context, bool playing) {
    const info = TextStyle(fontSize: 20);
    return SafeArea(
      child: PageWidth(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              child: Row(
                children: [
                  const Icon(Icons.timer_outlined, size: 22),
                  const SizedBox(width: 6),
                  Text(formatDuration(_session.elapsed), style: info),
                  const Spacer(),
                  Text('Moves: ${_session.moves}', style: info),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: FilledButton.icon(
                onPressed: _start,
                icon: Icon(playing ? Icons.replay : Icons.play_arrow_rounded),
                style: FilledButton.styleFrom(minimumSize: const Size(140, 48)),
                label: Text(playing ? 'Restart' : 'Start'),
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Center(
                  child: AspectRatio(
                    aspectRatio: 1,
                    child: _buildBoard(context),
                  ),
                ),
              ),
            ),
            AdBanner(ads: widget.services.ads),
          ],
        ),
      ),
    );
  }

  Widget _buildBoard(BuildContext context) {
    final board = _session.board;
    final dark = Theme.of(context).brightness == Brightness.dark;

    return LayoutBuilder(
      builder: (context, constraints) {
        final cell = constraints.maxWidth / board.size;
        return Container(
          color: dark ? const Color(0xFF303030) : const Color(0xFFE8E8E8),
          child: Stack(
            children: [
              for (var tile = 1; tile < board.size * board.size; tile++)
                _positionedTile(tile, cell),
            ],
          ),
        );
      },
    );
  }

  Widget _positionedTile(int tile, double cell) {
    final (row, col) = _session.board.find(tile);
    return AnimatedPositioned(
      key: ValueKey(tile),
      duration: _slideDuration,
      left: col * cell,
      top: row * cell,
      width: cell,
      height: cell,
      child: GestureDetector(
        onTap: () => _tap(tile),
        child: Padding(
          padding: const EdgeInsets.all(_gap / 2),
          child: Image.asset(
            'assets/tiles/$tile.png',
            fit: BoxFit.fill,
            gaplessPlayback: true,
            semanticLabel: '$tile',
          ),
        ),
      ),
    );
  }
}
