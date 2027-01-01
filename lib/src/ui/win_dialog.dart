import 'dart:math';

import 'package:flutter/material.dart';

import '../core/high_scores.dart';
import 'format.dart';

enum WinChoice { newGame, highScores, menu }

const _gold = Color(0xFFFFC83D);

/// Celebrates a solved game. [rank] is its place in the high scores, or null
/// when it did not enter them; [best] is the fastest game stored so far.
Future<WinChoice?> showWinDialog(
  BuildContext context, {
  required HighScore score,
  required int hints,
  int? rank,
  HighScore? best,
}) => showDialog<WinChoice>(
  context: context,
  useSafeArea: false, // the confetti falls over the whole screen
  builder: (_) =>
      _WinDialog(score: score, hints: hints, rank: rank, best: best),
);

class _WinDialog extends StatefulWidget {
  const _WinDialog({
    required this.score,
    required this.hints,
    required this.rank,
    required this.best,
  });

  final HighScore score;
  final int hints;
  final int? rank;
  final HighScore? best;

  @override
  State<_WinDialog> createState() => _WinDialogState();
}

class _WinDialogState extends State<_WinDialog>
    with SingleTickerProviderStateMixin {
  late final _animation = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 3200),
  );
  late final _trophyScale = CurvedAnimation(
    parent: _animation,
    curve: const Interval(0, 0.3, curve: Curves.elasticOut),
  );
  final _confetti = _Confetti.burst(Random());

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _animation.value = 1; // trophy in place, confetti already gone
    } else if (_animation.isDismissed) {
      _animation.forward();
    }
  }

  @override
  void dispose() {
    _trophyScale.dispose();
    _animation.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // A phone on its side: leave the trophy out, so the buttons stay in view.
    final low = MediaQuery.sizeOf(context).height < 480;
    return Stack(
      children: [
        SafeArea(
          child: Dialog(
            clipBehavior: Clip.antiAlias,
            backgroundColor: Theme.of(context).colorScheme.surfaceContainerLow,
            insetPadding: EdgeInsets.all(low ? 12 : 24),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 360),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _header(low),
                    Padding(
                      padding: EdgeInsets.all(low ? 14 : 20),
                      child: _details(context),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        Positioned.fill(
          child: IgnorePointer(
            child: CustomPaint(
              painter: _ConfettiPainter(_confetti, _animation),
            ),
          ),
        ),
      ],
    );
  }

  Widget _header(bool low) => Container(
    padding: low
        ? const EdgeInsets.all(10)
        : const EdgeInsets.fromLTRB(20, 24, 20, 20),
    decoration: const BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFF3F74DB), Color(0xFF2450A8)],
      ),
    ),
    child: Column(
      children: [
        if (!low) ...[
          ScaleTransition(
            scale: _trophyScale,
            child: Container(
              width: 84,
              height: 84,
              decoration: const BoxDecoration(
                color: Color(0x33FFFFFF),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.emoji_events_rounded,
                size: 54,
                color: _gold,
              ),
            ),
          ),
          const SizedBox(height: 12),
        ],
        Semantics(
          namesRoute: true,
          header: true,
          child: const Text(
            'Solved!',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white,
              fontSize: 30,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        const SizedBox(height: 2),
        Text(
          widget.score.difficulty.displayName,
          textAlign: TextAlign.center,
          style: const TextStyle(color: Colors.white, fontSize: 16),
        ),
      ],
    ),
  );

  Widget _details(BuildContext context) {
    void choose(WinChoice choice) => Navigator.pop(context, choice);
    final note = _note(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _stat(context, 'Time', formatDuration(widget.score.time)),
            const SizedBox(width: 10),
            _stat(context, 'Moves', '${widget.score.moves}'),
            if (widget.hints > 0) ...[
              const SizedBox(width: 10),
              _stat(context, 'Hints', '${widget.hints}'),
            ],
          ],
        ),
        if (note != null) ...[const SizedBox(height: 14), note],
        const SizedBox(height: 20),
        FilledButton.icon(
          onPressed: () => choose(WinChoice.newGame),
          icon: const Icon(Icons.replay),
          label: const Text('New game'),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: () => choose(WinChoice.highScores),
                child: const Text('Scores'),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: OutlinedButton(
                onPressed: () => choose(WinChoice.menu),
                child: const Text('Menu'),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _stat(BuildContext context, String label, String value) {
    final colors = Theme.of(context).colorScheme;
    return Expanded(
      child: MergeSemantics(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 12),
          decoration: BoxDecoration(
            color: colors.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            children: [
              Text(
                label,
                style: TextStyle(fontSize: 14, color: colors.onSurfaceVariant),
              ),
              const SizedBox(height: 2),
              SizedBox(
                height: MediaQuery.textScalerOf(context).scale(32),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    value,
                    style: const TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// How this game compares with the earlier ones.
  Widget? _note(BuildContext context) {
    final rank = widget.rank;
    final best = widget.best;
    if (rank == null) {
      if (best == null) return null;
      return Text(
        'Your best time: ${formatDuration(best.time)}',
        textAlign: TextAlign.center,
        style: TextStyle(
          fontSize: 15,
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        ),
      );
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: _gold,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        rank == 1 ? 'New best time!' : 'New high score: #$rank',
        textAlign: TextAlign.center,
        style: const TextStyle(
          color: Color(0xFF3A2A00),
          fontSize: 16,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}

/// One piece of paper. Positions are fractions of the screen size.
class _Confetti {
  _Confetti(Random random)
    : x = random.nextDouble(),
      drift = (random.nextDouble() - 0.5) * 0.25,
      delay = random.nextDouble() * 0.35,
      size = 6 + random.nextDouble() * 6,
      turns = 1 + random.nextDouble() * 3,
      color = _colors[random.nextInt(_colors.length)];

  static List<_Confetti> burst(Random random) =>
      List.generate(90, (_) => _Confetti(random));

  static const _colors = [
    _gold,
    Color(0xFF6495ED),
    Color(0xFFD6336C),
    Color(0xFF37B679),
    Color(0xFFFF8A3D),
  ];

  final double x, drift, delay, size, turns;
  final Color color;
}

class _ConfettiPainter extends CustomPainter {
  _ConfettiPainter(this.confetti, this.animation) : super(repaint: animation);

  final List<_Confetti> confetti;
  final Animation<double> animation;

  @override
  void paint(Canvas canvas, Size size) {
    if (animation.isCompleted) return;
    final paint = Paint();
    for (final c in confetti) {
      final t = (animation.value - c.delay) / (1 - c.delay);
      if (t <= 0) continue;
      final angle = t * c.turns * 2 * pi;
      canvas
        ..save()
        ..translate(
          (c.x + c.drift * t) * size.width,
          -20 + (size.height + 40) * t,
        )
        ..rotate(angle)
        // Seen from the side and from the front in turn, like falling paper.
        ..scale(1, cos(angle * 1.5));
      paint.color = c.color;
      canvas
        ..drawRect(
          Rect.fromCenter(
            center: Offset.zero,
            width: c.size,
            height: c.size * 0.6,
          ),
          paint,
        )
        ..restore();
    }
  }

  @override
  bool shouldRepaint(_ConfettiPainter old) => old.confetti != confetti;
}
