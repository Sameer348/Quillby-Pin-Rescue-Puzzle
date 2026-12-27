import 'dart:math';

import 'package:flutter/material.dart';

import 'sim.dart';

/// Draws the board as a cutaway of an old tree. Light always comes from the upper left.
class BoardPainter extends CustomPainter {
  BoardPainter(this.sim, this.time, {super.repaint});
  final Sim sim;
  final double Function() time;

  static const _light = Alignment(-.45, -.55);

  static Paint _ball(Offset c, double r, List<Color> colors) =>
      Paint()..shader = RadialGradient(center: _light, radius: 1.1, colors: colors).createShader(Rect.fromCircle(center: c, radius: r));

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / Sim.width);
    final t = time();
    _back(canvas);
    canvas.save();
    canvas.translate(.9, 1.3);
    for (final (s, r) in sim.solids) {
      _line(canvas, s, r * 2 + .6, Paint()..color = const Color(0x55140A05));
    }
    canvas.restore();
    _water(canvas);
    for (final g in sim.grains) {
      if (g.kind != Kind.water) _grain(canvas, g, t);
    }
    for (final w in sim.level.walls) {
      _wall(canvas, w);
    }
    for (final b in sim.beetles) {
      _beetle(canvas, b, t);
    }
    paintQuillby(canvas, Offset(sim.hero.x, sim.hero.y), Sim.heroR, t, sim.outcome);
    for (final p in sim.pins) {
      if (!p.gone) _pin(canvas, p);
    }
  }

  void _line(Canvas c, Seg s, double w, Paint p) =>
      c.drawLine(Offset(s.x1, s.y1), Offset(s.x2, s.y2), p..strokeWidth = w..strokeCap = StrokeCap.round);

  void _back(Canvas c) {
    const all = Rect.fromLTWH(0, 0, Sim.width, Sim.height);
    c.drawRect(all, Paint()..shader = const RadialGradient(center: Alignment(-.3, -.5), radius: 1.2, colors: [Color(0xFF8A5A3A), Color(0xFF5A3524), Color(0xFF331C16)]).createShader(all));
    // Growth rings of the tree, off centre so they never look like a pattern.
    final ring = Paint()..style = PaintingStyle.stroke..color = const Color(0x18FFD9A0);
    for (var i = 1; i < 14; i++) {
      ring.strokeWidth = .4 + (i * 7 % 5) * .22;
      c.drawOval(Rect.fromCenter(center: const Offset(38, 52), width: i * 13.0 + i * i * .35, height: i * 17.0 + (i * 5 % 7)), ring);
    }
  }

  void _wall(Canvas c, Seg s) {
    _line(c, s, 3.6, Paint()..color = const Color(0xFF2A1510));
    _line(c, s, 2.8, Paint()..color = const Color(0xFFB9783F));
    c.save();
    c.translate(-.35, -.45);
    _line(c, s, .8, Paint()..color = const Color(0xFFF0BE7C));
    c.restore();
  }

  void _pin(Canvas c, Pin p) {
    final s = p.seg, d = Offset(s.x2 - s.x1, s.y2 - s.y1) / p.length;
    final a = Offset(s.x1, s.y1) + d * p.out, b = Offset(s.x2, s.y2) + d * p.out;
    final fade = (1 - p.out / p.length).clamp(0.0, 1.0);
    final brass = Color.fromRGBO(214, 160, 52, fade), dark = Color.fromRGBO(92, 52, 14, fade);
    final shine = Color.fromRGBO(255, 240, 190, fade);
    Paint line(Color col, double w) => Paint()..color = col..strokeWidth = w..strokeCap = StrokeCap.round;
    c.drawLine(a, b, line(dark, 2.9));
    c.drawLine(a, b, line(brass, 2.1));
    c.drawLine(a + const Offset(-.3, -.4), b + const Offset(-.3, -.4), line(shine, .5));
    final ring = b + d * 3.2;
    Paint loop(Color col, double w) => Paint()..color = col..style = PaintingStyle.stroke..strokeWidth = w;
    c.drawCircle(ring, 3.2, loop(dark, 2.4));
    c.drawCircle(ring, 3.2, loop(brass, 1.7));
    c.drawArc(Rect.fromCircle(center: ring, radius: 3.3), pi, pi / 2, false, loop(shine, .6));
  }

  void _water(Canvas c) {
    final body = Path(), shine = Path();
    for (final g in sim.grains) {
      if (g.kind != Kind.water) continue;
      body.addOval(Rect.fromCircle(center: Offset(g.x, g.y), radius: 2.15));
      shine.addOval(Rect.fromCircle(center: Offset(g.x - .5, g.y - .6), radius: .5));
    }
    c.drawPath(body, Paint()..color = const Color(0xFF17627E));
    c.drawPath(body.shift(const Offset(-.25, -.45)), Paint()..color = const Color(0xFF35A7BD));
    c.drawPath(shine, Paint()..color = const Color(0x99D8FBFF));
  }

  void _grain(Canvas c, Body g, double t) {
    final o = Offset(g.x, g.y), turn = g.x * .8;
    switch (g.kind!) {
      case Kind.acorn:
        c.save();
        c.translate(g.x, g.y);
        c.rotate(sin(turn) * .9);
        const nut = Rect.fromLTWH(-1.5, -1.5, 3, 3.7);
        c.drawOval(nut.inflate(.3), Paint()..color = const Color(0xFF4A2410));
        c.drawOval(nut, Paint()..color = const Color(0xFFF2A636));
        c.drawOval(const Rect.fromLTWH(-1, .1, .7, 1.2), Paint()..color = const Color(0xFFFFE6A0));
        c.drawArc(const Rect.fromLTWH(-1.9, -1.9, 3.8, 3.4), pi, pi, true, Paint()..color = const Color(0xFF8C5628));
        c.drawLine(const Offset(0, -1.8), const Offset(.3, -2.5), Paint()..color = const Color(0xFF8C5628)..strokeWidth = .6);
        c.restore();
      case Kind.ember:
        final glow = .75 + .25 * sin(t * 5 + g.x * 3);
        c.drawCircle(o, 3, Paint()..color = Color.fromRGBO(255, 90, 20, .22 * glow));
        c.drawCircle(o, 1.65, _ball(o, 1.65, [Color.lerp(const Color(0xFFFFB02E), const Color(0xFFFFF0A8), glow)!, const Color(0xFFF0531C), const Color(0xFF6E1410)]));
      case Kind.stone:
        c.drawCircle(o, 1.65, _ball(o, 1.65, const [Color(0xFFC3BFC2), Color(0xFF77747E), Color(0xFF3E3A47)]));
      case Kind.seed:
        c.drawOval(Rect.fromCenter(center: o, width: 2.4, height: 3), Paint()..color = const Color(0xFFE9DDB4));
        c.drawLine(o - const Offset(0, 1.2), o + const Offset(0, 1.2), Paint()..color = const Color(0xFF7D9A3C)..strokeWidth = .5);
      case Kind.moss:
        c.drawCircle(o, g.r, _ball(o, g.r, const [Color(0xFFB9D95A), Color(0xFF5F9A34), Color(0xFF2C5524)]));
        for (var i = 0; i < 6; i++) {
          final a = i * 1.05 + g.x;
          c.drawCircle(o + Offset(cos(a), sin(a)) * g.r * .7, .7, Paint()..color = const Color(0xFF83BD42));
        }
      case Kind.water:
        break;
    }
  }

  void _beetle(Canvas c, Body b, double t) {
    final walk = (b.x - b.px).abs() > .02 ? sin(t * 18) : 0.0;
    final face = sim.hero.x < b.x ? -1.0 : 1.0;
    c.save();
    c.translate(b.x, b.y);
    c.scale(face, 1);
    final leg = Paint()..color = const Color(0xFF1E1230)..strokeWidth = .9..strokeCap = StrokeCap.round;
    for (var i = -1; i <= 1; i++) {
      c.drawLine(Offset(i * 2.2, 2), Offset(i * 2.6 + walk * (i.isEven ? 1 : -1) * .7, 4.4), leg);
    }
    c.drawCircle(const Offset(3.6, .6), 1.9, Paint()..color = const Color(0xFF2B1B44));
    final shell = Rect.fromCenter(center: const Offset(-.6, -.2), width: 8.4, height: 7);
    c.drawOval(shell, Paint()..shader = const RadialGradient(center: _light, colors: [Color(0xFFB58AE8), Color(0xFF6A3BA8), Color(0xFF2C1650)]).createShader(shell));
    c.drawArc(shell.deflate(.4), -pi / 2, pi * .8, false, Paint()..style = PaintingStyle.stroke..strokeWidth = .4..color = const Color(0xFF1E1230));
    c.drawCircle(const Offset(4, .2), .75, Paint()..color = const Color(0xFFFFE36B));
    c.drawLine(const Offset(4.6, -1), const Offset(6.2, -2.8), leg..strokeWidth = .5);
    c.restore();
  }

  @override
  bool shouldRepaint(BoardPainter old) => old.sim != sim;
}

/// Quillby: a round tinkerer with a leaf-green scarf and brass goggles pushed up on his quills.
void paintQuillby(Canvas c, Offset at, double r, double t, Outcome mood) {
  c.save();
  c.translate(at.dx, at.dy);
  c.scale(r / 6);
  final happy = mood == Outcome.won, sad = mood != Outcome.won && mood != Outcome.playing;
  if (happy) c.translate(0, -sin(t * 9).abs() * 2);
  final breathe = 1 + sin(t * 2.4) * .015;
  c.drawOval(const Rect.fromLTWH(-5.5, 5, 11, 1.8), Paint()..color = const Color(0x44000000));
  c.scale(1 / breathe, breathe);
  final quills = Path();
  for (var i = 0; i <= 22; i++) {
    final a = pi * .82 + i * pi * 1.36 / 22, d = i.isEven ? 9.0 : 6.6;
    final p = Offset(cos(a) * d * .92, sin(a) * d * .95 + .3);
    i == 0 ? quills.moveTo(p.dx, p.dy) : quills.lineTo(p.dx, p.dy);
  }
  quills.close();
  c.drawPath(quills, Paint()..style = PaintingStyle.stroke..strokeWidth = 1.1..strokeJoin = StrokeJoin.round..color = const Color(0xFFF3CF98));
  const box = Rect.fromLTWH(-8, -8, 16, 16);
  c.drawPath(quills, Paint()..shader = const RadialGradient(center: Alignment(-.45, -.55), radius: .9, colors: [Color(0xFFA8714A), Color(0xFF6B4030), Color(0xFF3A2020)]).createShader(box));
  final foot = Paint()..color = const Color(0xFF9A6142);
  c.drawOval(const Rect.fromLTWH(-4, 4.7, 3.4, 1.7), foot);
  c.drawOval(const Rect.fromLTWH(.6, 4.7, 3.4, 1.7), foot);
  final ear = Paint()..color = const Color(0xFFC98A62);
  c.drawCircle(const Offset(-3.9, -2.9), 1.5, ear);
  c.drawCircle(const Offset(3.9, -2.9), 1.5, ear);
  const face = Rect.fromLTWH(-4.7, -3.7, 9.4, 9.2);
  c.drawOval(face, Paint()..shader = const RadialGradient(center: Alignment(-.45, -.55), colors: [Color(0xFFFFEBCB), Color(0xFFF2C899), Color(0xFFCC9164)]).createShader(face));
  final blush = Paint()..color = const Color(0x55F0665A);
  c.drawCircle(const Offset(-3, 1.4), .95, blush);
  c.drawCircle(const Offset(3, 1.4), .95, blush);
  final ink = Paint()..color = const Color(0xFF2A1616);
  final line = Paint()..color = const Color(0xFF2A1616)..style = PaintingStyle.stroke..strokeWidth = .5..strokeCap = StrokeCap.round;
  final blink = t % 3.7 < .12;
  for (final x in const [-1.9, 1.9]) {
    if (happy) {
      c.drawArc(Rect.fromCenter(center: Offset(x, .1), width: 1.8, height: 1.8), pi, pi, false, line);
    } else if (blink) {
      c.drawLine(Offset(x - .8, 0), Offset(x + .8, 0), line);
    } else {
      c.drawOval(Rect.fromCenter(center: Offset(x, 0), width: 1.7, height: 2.1), ink);
      c.drawCircle(Offset(x - .3, -.45), .4, Paint()..color = Colors.white);
    }
  }
  c.drawOval(const Rect.fromLTWH(-.8, .9, 1.6, 1.15), ink);
  c.drawArc(Rect.fromCenter(center: Offset(0, sad ? 3.3 : 2.1), width: 2, height: 1.4), sad ? pi : 0, pi, false, line);
  c.drawPath(Path()..moveTo(-4.2, 3.2)..quadraticBezierTo(0, 5.6, 4.2, 3.2)..lineTo(4, 4.6)..quadraticBezierTo(0, 6.6, -4, 4.6)..close(), Paint()..color = const Color(0xFF4F8F4A));
  c.drawPath(Path()..moveTo(2.4, 4.6)..lineTo(4.6, 7)..lineTo(2.6, 7)..close(), Paint()..color = const Color(0xFF3B7340));
  final brass = Paint()..color = const Color(0xFFD9A336)..style = PaintingStyle.stroke..strokeWidth = .7;
  c.drawLine(const Offset(-4.4, -4), const Offset(4.4, -4), Paint()..color = const Color(0xFF5A3420)..strokeWidth = .8);
  for (final x in const [-1.7, 1.7]) {
    c.drawCircle(Offset(x, -4.3), 1.45, Paint()..color = const Color(0xFF9FE0E6));
    c.drawCircle(Offset(x - .4, -4.7), .4, Paint()..color = Colors.white);
    c.drawCircle(Offset(x, -4.3), 1.45, brass);
  }
  c.restore();
}
