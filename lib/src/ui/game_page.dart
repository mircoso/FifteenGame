import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../ads/ad_banner.dart';
import '../app.dart';
import '../core/game_session.dart';
import 'format.dart';
import 'page_width.dart';
import 'win_dialog.dart';

class GamePage extends StatefulWidget {
  const GamePage({super.key, required this.services, this.session});

  final AppServices services;

  /// The game to play; a new one on the chosen difficulty when null.
  @visibleForTesting
  final GameSession? session;

  @override
  State<GamePage> createState() => _GamePageState();
}

class _GamePageState extends State<GamePage> {
  late final GameSession _session =
      widget.session ?? GameSession(widget.services.settings.difficulty);
  late final AppLifecycleListener _lifecycle;
  Timer? _ticker;

  static const _slideDuration = Duration(milliseconds: 90);
  static const _gap = 2.0;
  static const _hintColor = Color(0xFFFFD600);

  bool _starting = false;

  /// From the winning move until the win dialog opens.
  bool _winning = false;

  @override
  void initState() {
    super.initState();
    // The game cannot be played, nor seen, in the background.
    _lifecycle = AppLifecycleListener(
      onHide: _session.pause,
      onShow: _session.resume,
    );
  }

  Future<void> _start() async {
    if (_starting || _winning) return;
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

  void _askHint() {
    final first = _session.hints == 0;
    setState(_session.askHint);
    if (!first) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Games played with hints do not enter the high scores.'),
      ),
    );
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
    if (_starting) return; // this board is about to be replaced
    final moves = _session.tap(row, col);
    if (moves.isEmpty) return;
    setState(() {});
    if (_session.state == GameState.won) {
      _ticker?.cancel();
      await _onWon();
    }
  }

  Future<void> _onWon() async {
    final score = _session.toHighScore();
    final hints = _session.hints;
    final highScores = widget.services.highScores;
    final int? rank;
    _winning = true;
    try {
      // Saved first: the player may leave before the last tile has settled.
      rank = hints == 0 ? await highScores.add(score) : null;
      await Future<void>.delayed(_slideDuration * 2);
    } finally {
      _winning = false;
    }
    if (!mounted) return;

    final choice = await showWinDialog(
      context,
      score: score,
      hints: hints,
      rank: rank,
      best: highScores.get(score.difficulty).firstOrNull,
    );
    if (!mounted) return;
    switch (choice) {
      case WinChoice.newGame:
        _start();
      case WinChoice.highScores:
        Navigator.pushReplacementNamed(context, Routes.highScores);
      case WinChoice.menu:
        Navigator.pop(context);
      case null:
        break;
    }
  }

  @override
  void dispose() {
    _lifecycle.dispose();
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
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  FilledButton.icon(
                    onPressed: _start,
                    icon: Icon(
                      playing ? Icons.replay : Icons.play_arrow_rounded,
                    ),
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(140, 48),
                    ),
                    label: Text(playing ? 'Restart' : 'Start'),
                  ),
                  const SizedBox(width: 12),
                  OutlinedButton.icon(
                    onPressed: playing ? _askHint : null,
                    icon: const Icon(Icons.lightbulb_outline),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(110, 48),
                    ),
                    label: const Text('Hint'),
                  ),
                ],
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
    final suggested = _session.hint == (row, col);
    return AnimatedPositioned(
      key: ValueKey(tile),
      duration: _slideDuration,
      left: col * cell,
      top: row * cell,
      width: cell,
      height: cell,
      child: GestureDetector(
        onTap: () => _tap(tile),
        child: Container(
          margin: const EdgeInsets.all(_gap / 2),
          foregroundDecoration: suggested
              ? BoxDecoration(
                  border: Border.all(color: _hintColor, width: cell * 0.09),
                )
              : null,
          child: Image.asset(
            'assets/tiles/$tile.png',
            fit: BoxFit.fill,
            gaplessPlayback: true,
            semanticLabel: suggested ? '$tile, suggested move' : '$tile',
          ),
        ),
      ),
    );
  }
}
