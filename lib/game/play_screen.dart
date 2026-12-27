import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../sound.dart';
import 'levels.dart';
import 'painter.dart';
import 'sim.dart';

class PlayScreen extends StatefulWidget {
  const PlayScreen({super.key, required this.index, required this.onWon, this.sound});
  final Sound? sound;
  final int index;
  final void Function(int index, int acorns) onWon;

  @override
  State<PlayScreen> createState() => _PlayScreenState();
}

class _PlayScreenState extends State<PlayScreen> with SingleTickerProviderStateMixin {
  late int _index = widget.index;
  late Sim _sim = Sim(levels[_index]);
  late final Ticker _ticker = createTicker(_tick);
  final _frame = ValueNotifier(0);
  Duration _last = Duration.zero;
  double _time = 0;
  int _shown = 0, _stones = 0, _moss = 0;
  Outcome _outcome = Outcome.playing;

  @override
  void initState() {
    super.initState();
    _ticker.start();
  }

  @override
  void dispose() {
    _ticker.dispose();
    _frame.dispose();
    super.dispose();
  }

  void _tick(Duration now) {
    final dt = (now - _last).inMicroseconds / 1e6;
    _last = now;
    _time += dt;
    _sim.advance(dt);
    _frame.value++;
    int count(Kind k) => _sim.grains.where((g) => g.kind == k).length;
    final stones = count(Kind.stone), moss = count(Kind.moss);
    if (_sim.collected > _shown) widget.sound?.play('acorn');
    if (stones > _stones) widget.sound?.play('hiss');
    if (moss > _moss) widget.sound?.play('grow');
    _stones = stones;
    _moss = moss;
    if (_sim.collected != _shown || _sim.outcome != _outcome) {
      setState(() {
        _shown = _sim.collected;
        if (_sim.outcome != _outcome) {
          _outcome = _sim.outcome;
          if (_outcome == Outcome.won) widget.onWon(_index, _shown);
          widget.sound?.play(_outcome == Outcome.won ? 'win' : 'lose');
          widget.sound?.buzz(strong: true);
        }
      });
    }
  }

  void _load(int index) => setState(() {
    _index = index;
    _sim = Sim(levels[index]);
    _shown = _stones = _moss = 0;
    _outcome = Outcome.playing;
  });

  void _pull(int i) {
    if (_sim.pins[i].pulled || _sim.outcome != Outcome.playing) return;
    widget.sound?.play('pull');
    widget.sound?.buzz();
    _sim.pull(i);
  }

  /// The nearest pin within a finger's width of the tap, measured to its shaft or ring.
  void _tap(Offset world) {
    var best = 7.0, pick = -1;
    for (final (i, p) in _sim.pins.indexed) {
      if (p.pulled) continue;
      final a = Offset(p.seg.x1, p.seg.y1), d = Offset(p.seg.x2, p.seg.y2) - a;
      final k = ((world - a).dx * d.dx + (world - a).dy * d.dy) / d.distanceSquared;
      final distance = (world - a - d * k.clamp(0.0, 1 + 5 / d.distance)).distance;
      if (distance < best) {
        best = distance;
        pick = i;
      }
    }
    if (pick >= 0) _pull(pick);
  }

  @override
  Widget build(BuildContext context) {
    final level = levels[_index], text = Theme.of(context).textTheme;
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Row(
                children: [
                  IconButton(tooltip: 'Back', onPressed: () => Navigator.maybePop(context), icon: const Icon(Icons.arrow_back_rounded)),
                  Expanded(child: Text('Level ${_index + 1}', style: text.titleLarge)),
                  Semantics(
                    label: '$_shown of ${level.goal} acorns',
                    child: ExcludeSemantics(child: Text('$_shown / ${level.goal}', style: text.titleLarge)),
                  ),
                  IconButton(tooltip: 'Restart level', onPressed: () => _load(_index), icon: const Icon(Icons.replay_rounded)),
                ],
              ),
            ),
            Expanded(
              child: Center(
                child: AspectRatio(
                  aspectRatio: Sim.width / Sim.height,
                  child: LayoutBuilder(
                    builder: (context, box) {
                      final scale = box.maxWidth / Sim.width;
                      return Stack(
                        children: [
                          GestureDetector(
                            key: const Key('board'),
                            onTapDown: (d) => _tap(d.localPosition / scale),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(20),
                              child: RepaintBoundary(
                                child: CustomPaint(size: Size.infinite, painter: BoardPainter(_sim, () => _time, repaint: _frame)),
                              ),
                            ),
                          ),
                          // Screen reader buttons over each ring; touches go to the board below.
                          for (final (i, p) in _sim.pins.indexed)
                            Positioned(
                              left: p.seg.x2 * scale - 24,
                              top: p.seg.y2 * scale - 24,
                              width: 48,
                              height: 48,
                              child: IgnorePointer(
                                child: Semantics(button: true, label: 'Pull pin ${i + 1}', onTap: () => _pull(i), child: const SizedBox.expand()),
                              ),
                            ),
                          if (_outcome != Outcome.playing) Positioned.fill(child: _result(text)),
                        ],
                      );
                    },
                  ),
                ),
              ),
            ),
            SizedBox(
              height: 64,
              child: Center(child: Text(level.hint ?? '', style: text.bodyLarge, textAlign: TextAlign.center)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _result(TextTheme text) {
    final won = _outcome == Outcome.won, more = _index + 1 < levels.length;
    final (title, body) = switch (_outcome) {
      Outcome.won => ('Acorns saved!', 'Quillby carries $_shown acorns home.'),
      Outcome.burned => ('Too hot!', 'An ember reached Quillby. Cool it first.'),
      Outcome.caught => ('Beetle nip!', 'The beetle found an open path.'),
      _ => ('Not enough acorns', 'Too few are left. Try another order.'),
    };
    return TweenAnimationBuilder(
      key: ValueKey(_sim),
      tween: Tween(begin: 0.0, end: 1.0),
      duration: MediaQuery.disableAnimationsOf(context) ? Duration.zero : const Duration(milliseconds: 240),
      curve: Curves.easeOutCubic,
      builder: (context, v, child) => Opacity(opacity: v, child: Transform.scale(scale: .95 + .05 * v, child: child)),
      child: Center(
        child: Container(
          margin: const EdgeInsets.all(28),
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: const Color(0xFFFFF0D2),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: const Color(0xFFB9783F), width: 4),
            boxShadow: const [BoxShadow(color: Color(0x66000000), blurRadius: 18, offset: Offset(4, 8))],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(title, style: text.headlineSmall?.copyWith(color: const Color(0xFF4A2718)), textAlign: TextAlign.center),
              const SizedBox(height: 8),
              Text(body, style: text.bodyLarge?.copyWith(color: const Color(0xFF4A2718)), textAlign: TextAlign.center),
              const SizedBox(height: 18),
              FilledButton(
                onPressed: () => !won ? _load(_index) : more ? _load(_index + 1) : Navigator.maybePop(context),
                child: Text(!won ? 'Try again' : more ? 'Next level' : 'Done'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
