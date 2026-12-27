import 'dart:math';

enum Kind { acorn, water, ember, stone, seed, moss }

enum Outcome { playing, won, burned, caught, short }

class Seg {
  const Seg(this.x1, this.y1, this.x2, this.y2);
  final double x1, y1, x2, y2;
}

/// A pin slides out along its own line, towards its ring at (x2, y2).
class Pin {
  Pin(this.seg);
  final Seg seg;
  double out = 0;
  bool pulled = false;
  double get length => sqrt(pow(seg.x2 - seg.x1, 2) + pow(seg.y2 - seg.y1, 2));
  bool get gone => out >= length;
}

class Pile {
  const Pile(this.kind, this.x, this.y, this.cols, this.rows);
  final Kind kind;
  final double x, y;
  final int cols, rows;
}

class Level {
  const Level({
    required this.walls,
    required this.pins,
    required this.piles,
    required this.hero,
    this.beetles = const [],
    required this.goal,
    required this.solution,
    this.trap,
    this.hint,
  });
  final List<Seg> walls, pins;
  final List<Pile> piles;
  final Point<double> hero;
  final List<Point<double>> beetles;
  final int goal;
  final List<int> solution;
  final List<int>? trap;
  final String? hint;
}

class Body {
  Body(this.x, this.y, this.r, [this.kind]) : px = x, py = y;
  double x, y, px, py;
  double r;
  Kind? kind;
  bool dead = false;
}

/// Deterministic position-based simulation. The world is 100 wide and 130 high, y points down.
class Sim {
  Sim(this.level)
    : pins = [for (final s in level.pins) Pin(s)],
      hero = Body(level.hero.x, level.hero.y, heroR),
      beetles = [for (final b in level.beetles) Body(b.x, b.y, beetleR)] {
    for (final p in level.piles) {
      for (var r = 0; r < p.rows; r++) {
        for (var c = 0; c < p.cols; c++) {
          grains.add(Body(p.x + c * 3.1 + (r.isOdd ? .7 : 0), p.y + r * 3.1, grainR, p.kind));
        }
      }
    }
  }

  static const width = 100.0, height = 130.0;
  static const grainR = 1.5, heroR = 6.0, beetleR = 4.5, wallR = 1.6, pinR = 1.1, mossR = 3.4;
  static const dt = 1 / 120, _g = 150.0, _maxStep = .9;

  final Level level;
  final List<Pin> pins;
  final Body hero;
  final List<Body> beetles;
  final List<Body> grains = [];
  Outcome outcome = Outcome.playing;
  int collected = 0;
  double _quiet = 0, _carry = 0;

  /// The walls and pins of the current step, so they are built once and not once per grain.
  List<(Seg, double)> _solids = const [];
  final _grid = List.generate(_cols * _rows, (_) => <Body>[]);
  static const _cell = 7.2, _cols = 18, _rows = 24;

  void pull(int i) {
    if (outcome == Outcome.playing) pins[i].pulled = true;
  }

  /// Runs whole fixed steps, so the result does not depend on the frame rate.
  void advance(double seconds) {
    _carry += min(seconds, .1);
    while (_carry >= dt) {
      _carry -= dt;
      step();
    }
  }

  void step() {
    if (outcome != Outcome.playing) return;
    for (final p in pins) {
      if (p.pulled && !p.gone) p.out += 160 * dt;
    }
    final all = [...grains, ...beetles, hero];
    _solids = solids.toList();
    for (final b in all) {
      _move(b);
    }
    for (final b in beetles) {
      if (_sees(b)) b.x += (hero.x - b.x).sign * 14 * dt;
    }
    for (var i = 0; i < 3; i++) {
      _contacts();
      for (final b in all) {
        _solid(b);
      }
    }
    grains.removeWhere((g) => g.dead || g.y > height + 5);
    beetles.removeWhere((b) => b.dead || b.y > height + 5);
    _judge(all);
  }

  void _move(Body b) {
    if (b.kind == Kind.moss) return;
    final drag = b.kind == Kind.water ? .999 : .992;
    var vx = (b.x - b.px) * drag, vy = (b.y - b.py) * drag + _g * dt * dt;
    final v = sqrt(vx * vx + vy * vy);
    if (v > _maxStep) {
      vx *= _maxStep / v;
      vy *= _maxStep / v;
    }
    b.px = b.x;
    b.py = b.y;
    // The hero stands his ground: grains cannot shove him sideways.
    if (b != hero) b.x += vx;
    b.y += vy;
  }

  Iterable<(Seg, double)> get solids sync* {
    for (final w in level.walls) {
      yield (w, wallR);
    }
    for (final p in pins) {
      if (p.gone) continue;
      final k = p.out / p.length, s = p.seg;
      yield (Seg(s.x1 + (s.x2 - s.x1) * k, s.y1 + (s.y2 - s.y1) * k, s.x2, s.y2), pinR);
    }
  }

  void _solid(Body b) {
    if (b.kind == Kind.moss) return;
    for (final (s, t) in _solids) {
      final reach = b.r + t;
      if (b.x < min(s.x1, s.x2) - reach || b.x > max(s.x1, s.x2) + reach) continue;
      if (b.y < min(s.y1, s.y2) - reach || b.y > max(s.y1, s.y2) + reach) continue;
      final dx = s.x2 - s.x1, dy = s.y2 - s.y1;
      final k = (((b.x - s.x1) * dx + (b.y - s.y1) * dy) / (dx * dx + dy * dy)).clamp(0.0, 1.0);
      final nx = b.x - s.x1 - dx * k, ny = b.y - s.y1 - dy * k;
      final d = sqrt(nx * nx + ny * ny), gap = b.r + t;
      if (d < gap && d > 1e-9) {
        if (b != hero) b.x += nx / d * (gap - d);
        b.y += ny / d * (gap - d);
        // He lands without a bounce; two slopes pushing in turn would make him hover.
        if (b == hero) b.py = b.y;
      }
    }
  }

  void _contacts() {
    int col(double x) => (x / _cell).floor().clamp(-1, _cols - 2) + 1;
    int row(double y) => (y / _cell).floor().clamp(-1, _rows - 2) + 1;
    for (final c in _grid) {
      c.clear();
    }
    for (final g in grains) {
      if (!g.dead) _grid[col(g.x) * _rows + row(g.y)].add(g);
    }
    for (final a in grains) {
      final cx = col(a.x), cy = row(a.y);
      for (var i = max(0, cx - 1); i <= min(_cols - 1, cx + 1); i++) {
        for (var j = max(0, cy - 1); j <= min(_rows - 1, cy + 1); j++) {
          for (final b in _grid[i * _rows + j]) {
            if (identical(a, b) || a.dead || b.dead) continue;
            if (_touch(a, b, .25)) _react(a, b);
          }
        }
      }
    }
    for (final g in grains) {
      if (g.dead) continue;
      for (final b in beetles) {
        if (_touch(g, b, .2) && g.kind == Kind.ember) b.dead = true;
      }
      if (_touch(g, hero, .3)) {
        if (g.kind == Kind.acorn) {
          g.dead = true;
          collected++;
        } else if (g.kind == Kind.ember) {
          outcome = Outcome.burned;
        } else if (g.kind == Kind.water) {
          g.dead = true; // He shakes it off, so puddles never block the acorns.
        }
      }
    }
  }

  /// Pushes two overlapping bodies apart and reports whether they are in contact.
  bool _touch(Body a, Body b, double slack) {
    var dx = b.x - a.x, dy = b.y - a.y;
    final gap = a.r + b.r, d2 = dx * dx + dy * dy;
    if (d2 > (gap + slack) * (gap + slack)) return false;
    final d = max(sqrt(d2), 1e-6), push = gap - d;
    if (push > 0) {
      dx *= push / d;
      dy *= push / d;
      final aw = a.kind == Kind.moss ? 0.0 : 1.0;
      final bw = b.kind == Kind.moss || b.kind == null ? 0.0 : 1.0;
      final t = aw + bw;
      if (t > 0) {
        a.x -= dx * aw / t;
        a.y -= dy * aw / t;
        b.x += dx * bw / t;
        b.y += dy * bw / t;
      }
    }
    return true;
  }

  void _react(Body a, Body b) {
    bool pair(Kind p, Kind q) => a.kind == p && b.kind == q;
    if (pair(Kind.water, Kind.ember)) {
      a.dead = true;
      b.kind = Kind.stone;
    } else if (pair(Kind.water, Kind.seed)) {
      a.dead = true;
      b.kind = Kind.moss;
      b.r = mossR;
    } else if (pair(Kind.ember, Kind.acorn)) {
      b.dead = true;
    }
  }

  bool _sees(Body b) {
    if ((b.y - hero.y).abs() > 6) return false;
    double side(Seg s, double x, double y) => (s.x2 - s.x1) * (y - s.y1) - (s.y2 - s.y1) * (x - s.x1);
    for (final (s, _) in _solids) {
      final sight = Seg(b.x, b.y, hero.x, hero.y);
      if (side(s, b.x, b.y) * side(s, hero.x, hero.y) < 0 &&
          side(sight, s.x1, s.y1) * side(sight, s.x2, s.y2) < 0) {
        return false;
      }
    }
    return !grains.any((g) =>
        (g.kind == Kind.moss || g.kind == Kind.stone) &&
        (g.y - b.y).abs() < 4 &&
        (g.x - b.x) * (g.x - hero.x) < 0);
  }

  void _judge(List<Body> all) {
    if (outcome != Outcome.playing) return;
    if (beetles.any((b) => pow(b.x - hero.x, 2) + pow(b.y - hero.y, 2) < pow(heroR + beetleR + .3, 2))) {
      outcome = Outcome.caught;
      return;
    }
    if (hero.y > height) {
      outcome = Outcome.short;
      return;
    }
    if (collected >= level.goal) {
      outcome = Outcome.won;
      return;
    }
    if (collected + grains.where((g) => g.kind == Kind.acorn).length < level.goal) {
      outcome = Outcome.short;
      return;
    }
    // Everything is pulled and has stopped moving: nothing more can happen.
    final still = all.every((b) => (b.x - b.px).abs() < .03 && (b.y - b.py).abs() < .03);
    _quiet = pins.every((p) => p.gone) && still ? _quiet + dt : 0;
    if (_quiet > 1.5) outcome = Outcome.short;
  }
}
