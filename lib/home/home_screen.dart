import 'dart:math';

import 'package:flutter/material.dart';

import '../game/levels.dart';
import '../game/painter.dart';
import '../game/play_screen.dart';
import '../game/sim.dart';
import '../save.dart';
import '../sound.dart';
import 'levels_screen.dart';
import 'repairs.dart';
import 'settings_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.save, this.sound});
  final Save save;
  final Sound? sound;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with SingleTickerProviderStateMixin {
  late final _clock = AnimationController.unbounded(vsync: this);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _clock.stop();
    } else if (!_clock.isAnimating) {
      _clock.repeat(min: 0, max: 3600, period: const Duration(hours: 1));
    }
  }

  @override
  void dispose() {
    _clock.dispose();
    super.dispose();
  }

  void _play(int index) => Navigator.push(
    context,
    MaterialPageRoute<void>(builder: (_) => PlayScreen(index: index, onWon: widget.save.win, sound: widget.sound)),
  );

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: widget.save,
    builder: (context, _) {
      final save = widget.save, text = Theme.of(context).textTheme;
      final next = save.repaired < repairs.length ? repairs[save.repaired] : null;
      return Scaffold(
        body: Stack(
          children: [
            Positioned.fill(
              child: RepaintBoundary(
                child: Semantics(
                  label: "Quillby's tree home, ${save.repaired} of ${repairs.length} repairs done",
                  child: CustomPaint(painter: TreePainter(save.repaired, _clock, foot: (next == null ? 190 : 240) + MediaQuery.paddingOf(context).bottom)),
                ),
              ),
            ),
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Row(
                      children: [
                        IconButton.filled(
                          tooltip: 'Settings',
                          style: IconButton.styleFrom(backgroundColor: const Color(0xFFFFF0D2), foregroundColor: _ink, minimumSize: const Size(48, 48)),
                          onPressed: () => Navigator.push(context, MaterialPageRoute<void>(builder: (_) => SettingsScreen(save: save))),
                          icon: const Icon(Icons.settings_rounded),
                        ),
                        const SizedBox(width: 8),
                        IconButton.filled(
                          tooltip: 'Levels',
                          style: IconButton.styleFrom(backgroundColor: const Color(0xFFFFF0D2), foregroundColor: _ink, minimumSize: const Size(48, 48)),
                          onPressed: () => Navigator.push(context, MaterialPageRoute<void>(builder: (_) => LevelsScreen(solved: save.solved, onPick: _play))),
                          icon: const Icon(Icons.grid_view_rounded),
                        ),
                        Expanded(
                          child: Align(alignment: Alignment.centerRight, child: _card(Text('${save.acorns} acorns', style: text.titleMedium?.copyWith(color: _ink)))),
                        ),
                      ],
                    ),
                    const Spacer(),
                    _card(
                      Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            save.repaired == 0 ? 'The storm took my home. Will you help?' : repairs[save.repaired - 1].story,
                            style: text.bodyLarge?.copyWith(color: _ink),
                            textAlign: TextAlign.center,
                          ),
                          if (next != null) ...[
                            const SizedBox(height: 10),
                            OutlinedButton(
                              style: OutlinedButton.styleFrom(
                                foregroundColor: _ink,
                                disabledForegroundColor: const Color(0xFF7A5540),
                                side: BorderSide(color: save.canRepair ? _ink : const Color(0x557A5540), width: 1.5),
                                minimumSize: const Size(220, 48),
                              ),
                              onPressed: save.canRepair
                                  ? () {
                                      save.repair();
                                      widget.sound?.play('repair');
                                    }
                                  : null,
                              child: Text('${next.name}: ${next.cost} acorns'),
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    FilledButton(
                      onPressed: () => _play(save.solved < levels.length ? save.solved : 0),
                      child: Text(save.solved < levels.length ? 'Play level ${save.solved + 1}' : 'Play again'),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      );
    },
  );

  static const _ink = Color(0xFF4A2718);

  Widget _card(Widget child) => DecoratedBox(
    decoration: BoxDecoration(
      color: const Color(0xFFFFF0D2),
      borderRadius: BorderRadius.circular(18),
      border: Border.all(color: const Color(0xFFB9783F), width: 3),
    ),
    child: Padding(padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10), child: child),
  );
}

/// The hollow tree at dusk. The tree is 100 x 160; [foot] pixels of grass stay free below for the buttons.
class TreePainter extends CustomPainter {
  TreePainter(this.done, this.clock, {this.foot = 190}) : super(repaint: clock);
  final int done;
  final Animation<double> clock;
  final double foot;

  @override
  void paint(Canvas c, Size size) {
    final t = clock.value, k = min(size.width / 96, (size.height - foot) / 160);
    c.translate(size.width / 2, size.height - foot);
    c.scale(k);
    c.translate(-50, -160);
    Paint fill(int v) => Paint()..color = Color(v);
    Paint line(int v, double w) => Paint()..color = Color(v)..style = PaintingStyle.stroke..strokeWidth = w..strokeCap = StrokeCap.round;

    const sky = Rect.fromLTRB(-60, -120, 160, 160);
    c.drawRect(sky, Paint()..shader = const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFF233A5E), Color(0xFF7A5B86), Color(0xFFF0A070), Color(0xFFF7C98A)], stops: [.35, .6, .8, .92]).createShader(sky));
    c.drawCircle(const Offset(18, 30), 7, fill(0xFFFFF1CC));
    void hill(double y, double amp, double phase, int color) {
      final p = Path()..moveTo(-60, 200);
      for (var x = -60.0; x <= 160; x += 4) {
        p.lineTo(x, y + sin(x * .045 + phase) * amp);
      }
      c.drawPath(p..lineTo(160, 200)..close(), fill(color));
    }

    hill(112, 7, 1, 0xFF8A6384);
    hill(126, 6, 3, 0xFF5E4A68);
    // Trunk
    final trunk = Path()
      ..moveTo(20, 44)..quadraticBezierTo(27, 100, 10, 158)..quadraticBezierTo(50, 150, 90, 158)
      ..quadraticBezierTo(73, 100, 80, 44)..close();
    c.drawPath(trunk, Paint()..shader = const LinearGradient(colors: [Color(0xFFA66E45), Color(0xFF7A4A30), Color(0xFF452822)]).createShader(const Rect.fromLTWH(10, 40, 80, 120)));
    for (final (x, y, h) in const [(25.0, 60.0, 30.0), (76.0, 70.0, 40.0), (21.0, 118.0, 26.0), (80.0, 122.0, 24.0)]) {
      c.drawPath(Path()..moveTo(x, y)..quadraticBezierTo(x + 2, y + h / 2, x - 1, y + h), line(0x66351C16, .9));
    }
    // Crown: three depths of leaves, lit from the upper left
    void leaves(int n, double spread, double y, double r, int color, double sway) {
      for (var i = 0; i < n; i++) {
        final x = 50 + (i / (n - 1) - .5) * spread + sin(t * .8 + i) * sway;
        c.drawCircle(Offset(x, y + (i * 37 % 11) - pow((i / (n - 1) - .5) * 4, 2) * -2), r + i * 13 % 5, fill(color));
      }
    }

    leaves(9, 84, 32, 14, 0xFF23482F, .2);
    leaves(8, 74, 25, 12, 0xFF3B7340, .3);
    leaves(6, 56, 17, 9, 0xFF6FA04A, .4);
    for (var i = 0; i < 70; i++) {
      final a = i * 2.4, d = sqrt(i / 70);
      final o = Offset(50 + cos(a) * d * 46 + sin(t * .8 + i) * .4, 24 + sin(a) * d * 17);
      c.save();
      c.translate(o.dx, o.dy);
      c.rotate(a);
      c.drawOval(const Rect.fromLTWH(-2, -.8, 4, 1.6), fill(o.dy < 22 ? 0xFF9CC765 : 0xFF4F8F4A));
      c.restore();
    }
    if (done < 1) {
      c.drawPath(Path()..moveTo(33, 47)..lineTo(37, 42)..lineTo(42, 44)..lineTo(46, 38)..lineTo(52, 42)..lineTo(57, 37)..lineTo(61, 43)..lineTo(66, 41)..lineTo(68, 48)..lineTo(56, 52)..lineTo(45, 50)..close(), fill(0xFF1D1420));
    } else {
      for (var i = 0; i < 7; i++) {
        c.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(33 + i * 5.0, 41 - (i - 3).abs() * -1.0, 4.6, 8), const Radius.circular(1.4)), fill(i.isEven ? 0xFFC65B3A : 0xFFDB7A4A));
      }
    }
    // Two rooms cut into the trunk
    void room(Rect r, int wall) {
      final rr = RRect.fromRectAndRadius(r, const Radius.circular(9));
      c.drawRRect(rr.inflate(2), fill(0xFF2E1914));
      c.drawRRect(rr.inflate(1.2), fill(0xFFC98D52));
      c.drawRRect(rr, fill(done > 2 ? wall : 0xFF4A3230));
      c.save();
      c.clipRRect(rr);
      c.drawRect(Rect.fromLTRB(r.left, r.bottom - 5, r.right, r.bottom), fill(0xFF6B4028));
      if (done > 2) c.drawRect(r, Paint()..shader = RadialGradient(center: const Alignment(-.6, .5), radius: 1.1, colors: [Color.fromRGBO(255, 180, 80, .35 + .05 * sin(t * 6)), const Color(0x00FFB450)]).createShader(r));
      c.restore();
    }

    room(const Rect.fromLTWH(30, 58, 40, 34), 0xFF7F6A78);
    room(const Rect.fromLTWH(25, 100, 50, 38), 0xFF8E6A52);
    if (done > 2) {
      c.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(28, 113, 14, 20), const Radius.circular(3)), fill(0xFF8D8790));
      c.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(30.5, 120, 9, 13), const Radius.circular(4)), fill(0xFF2A1616));
      for (var i = 0; i < 3; i++) {
        final h = 5 + sin(t * 7 + i * 2) * 1.3;
        c.drawPath(Path()..moveTo(32.0 + i * 2, 132)..quadraticBezierTo(32.0 + i * 2, 130 - h / 2, 33.4 + i * 2, 132 - h)..quadraticBezierTo(35.4 + i * 2, 130 - h / 2, 35.0 + i * 2, 132)..close(), fill(i == 1 ? 0xFFFFD35A : 0xFFF0702C));
      }
    }
    if (done > 3) {
      c.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(44, 79, 23, 7), const Radius.circular(2)), fill(0xFF8C5628));
      for (var i = 0; i < 5; i++) {
        c.drawRect(Rect.fromLTWH(47 + i * 4.0, 75, 4, 6), fill(const [0xFFC65B3A, 0xFF3F8C8C, 0xFFE8B64C, 0xFF6A8F3F, 0xFF9A5A8C][i]));
      }
      c.drawOval(const Rect.fromLTWH(43, 72.5, 7, 5), fill(0xFFFFF0D2));
    }
    if (done > 4) {
      c.drawRect(const Rect.fromLTWH(56, 121, 16, 2.4), fill(0xFFB9783F));
      c.drawRect(const Rect.fromLTWH(57.5, 123, 1.8, 10), fill(0xFF8C5628));
      c.drawRect(const Rect.fromLTWH(68.5, 123, 1.8, 10), fill(0xFF8C5628));
      c.drawCircle(const Offset(60, 118.8), 1.7, line(0xFFD9A336, .9));
      c.drawLine(const Offset(61.7, 118.8), const Offset(68, 118.8), line(0xFFD9A336, .9));
    }
    if (done > 5) {
      for (final (i, x) in const [36.0, 50.0, 64.0].indexed) {
        final o = Offset(x + sin(t + i) * .5, 66.0 + (i == 1 ? 2 : 0));
        c.drawLine(Offset(x, 58), o, line(0xFF2E1914, .5));
        c.drawCircle(o, 5, fill(0x33FFE36B));
        c.drawCircle(o, 1.8, fill(0xFFFFE98A));
      }
    }
    if (done > 6) {
      c.drawOval(const Rect.fromLTWH(42, 132.5, 17, 4), fill(0xFFC65B3A));
      c.drawOval(const Rect.fromLTWH(44.5, 133.2, 12, 2.6), fill(0xFFE8B64C));
      c.drawOval(const Rect.fromLTWH(47.5, 133.8, 6, 1.4), fill(0xFF3F8C8C));
    }
    if (done > 7) {
      c.drawRect(const Rect.fromLTWH(45, 106, 26, 1.4), fill(0xFFB9783F));
      for (var i = 0; i < 9; i++) {
        final h = 5.0 + i * 5 % 3;
        c.drawRect(Rect.fromLTWH(46.5 + i * 2.6, 106 - h, 2.2, h), fill(const [0xFF3F8C8C, 0xFFC65B3A, 0xFF6A8F3F, 0xFFE8B64C][i % 4]));
      }
    }
    if (done > 9) {
      final swing = sin(t * 1.3) * 2;
      c.drawLine(const Offset(84, 46), Offset(83 + swing, 132), line(0xFFD8B682, .7));
      c.drawLine(const Offset(91, 46), Offset(90 + swing, 132), line(0xFFD8B682, .7));
      c.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(81 + swing, 131, 11, 2.2), const Radius.circular(1)), fill(0xFFB9783F));
    }
    if (done > 10) {
      c.drawLine(const Offset(50, 41), const Offset(50, 24), line(0xFF4A2718, 1));
      c.save();
      c.translate(50, 27);
      c.scale(cos(t * .7), 1);
      c.drawPath(Path()..moveTo(-8, -1)..lineTo(5, -1)..lineTo(5, -3)..lineTo(10, 0)..lineTo(5, 3)..lineTo(5, 1)..lineTo(-8, 1)..close(), fill(0xFFE8B64C));
      c.restore();
    }
    if (done > 11) {
      c.drawPath(Path()..moveTo(27, 93)..quadraticBezierTo(50, 96, 73, 93), line(0xFFFFF0D2, .5));
      for (var i = 0; i < 8; i++) {
        final x = 30.0 + i * 5.7, d = (x - 50) / 23, y = 93 + 1.5 * (1 - d * d);
        c.drawPath(Path()..moveTo(x - 1.8, y)..lineTo(x + 1.8, y)..lineTo(x, y + 3.2)..close(), fill(const [0xFFC65B3A, 0xFFE8B64C, 0xFF3F8C8C][i % 3]));
      }
    }
    // Ground and door
    final ground = Path()..moveTo(-60, 360)..lineTo(-60, 152)..quadraticBezierTo(50, 142, 160, 154)..lineTo(160, 360)..close();
    c.drawPath(ground, Paint()..shader = const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFF6A9A48), Color(0xFF274A30)]).createShader(const Rect.fromLTWH(-60, 142, 220, 70)));
    if (done > 1) {
      c.drawCircle(const Offset(72, 145), 7.5, fill(0xFF2E1914));
      c.drawCircle(const Offset(72, 145), 6.4, fill(0xFF3F8C8C));
      c.drawLine(const Offset(72, 139), const Offset(72, 151), line(0xFF2F6C70, .7));
      c.drawCircle(const Offset(75.6, 145.5), .9, fill(0xFFF2C75C));
    } else {
      c.drawCircle(const Offset(72, 145), 6.4, fill(0xFF1D1420));
    }
    if (done > 8) {
      for (final (x, y, r, col) in const [(17.0, 152.0, 4.5, 0xFFC94B3C), (24.0, 156.0, 3.2, 0xFF9A6142), (10.0, 158.0, 3.6, 0xFF9A6142)]) {
        c.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(x - r * .3, y, r * .6, r * 1.1), const Radius.circular(1)), fill(0xFFFFF0D2));
        c.drawArc(Rect.fromCircle(center: Offset(x, y + .6), radius: r), pi, pi, true, fill(col));
        c.drawCircle(Offset(x - r * .35, y - r * .4), r * .16, fill(0xFFFFF0D2));
      }
    }
    paintQuillby(c, const Offset(42, 149), 7, t, done == repairs.length ? Outcome.won : Outcome.playing);
  }

  @override
  bool shouldRepaint(TreePainter old) => old.done != done;
}
