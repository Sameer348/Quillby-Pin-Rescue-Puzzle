// Finds new levels: random boards, every pin order played, only the thoughtful ones kept.
// dart compile exe tool/find.dart -o build/find && build/find <first seed> <seconds>
import 'dart:math';

import 'package:quillby/game/sim.dart';

const gaps = [2.5, 3.1, 3.7, 4.3];

/// Seeds from a million up are moss chutes; from two million up, beetle dens.
Level boardFor(int seed) {
  final r = Random(seed);
  return seed >= 2000000 ? den(r) : seed >= 1000000 ? chute(r) : board(r);
}

/// Embers and acorns share a pin; watered seeds must plug the chute between them first.
Level chute(Random r) {
  final flip = r.nextBool(), y = 46.0 + r.nextInt(4) * 3, wide = 13.0 + r.nextInt(3) * 1.5;
  final right = 84.0 + r.nextInt(3) * 2, heroX = 60.0 + r.nextInt(4) * 4, extra = r.nextInt(3);
  double fx(double x) => flip ? 100 - x : x;
  Seg seg(double a, double b, double c, double d) => Seg(fx(a), b, fx(c), d);
  Pile pile(Kind k, double x, double y, int cols, int rows) => Pile(k, flip ? 100 - x - (cols - 1) * 3.1 - .7 : x, y, cols, rows);
  final mid = 12 + wide, cols = ((mid - 12 - 5) / 3.1).floor(), ember = ((44 - mid - 5) / 3.1).floor();
  final deep = 2 + r.nextInt(2);
  return Level(
    walls: [
      seg(12, 10, 12, 78), seg(mid, 10, mid, y + 10), seg(12, 78, 44, 96), seg(44, 10, 44, 83), seg(44, 92, 44, 114),
      seg(right, 10, right, 114), seg(44, 114, heroX, 124), seg(heroX, 124, right, 114),
    ],
    pins: [
      seg(mid - 1, y, 8, y),
      seg(mid + 1, y, right + 4, y),
      if (extra > 0) seg(45, y + 24, right + 4, y + 24),
    ],
    piles: [
      pile(Kind.water, 15.5, y - 22, cols, 6),
      pile(Kind.ember, mid + 3.5, y - 3 - deep * 3.1, ember, deep),
      pile(Kind.seed, 32, 80, 3, 2),
      pile(Kind.acorn, 49, y - 17, ((right - 44 - 9) / 3.1).floor(), 4),
      if (extra == 1) pile(Kind.ember, 50, y + 19, 5, 1),
      if (extra == 2) pile(Kind.water, 50, y + 12, 7, 3),
    ],
    hero: Point(fx(heroX), 116),
    goal: 20,
    solution: const [],
  );
}

/// A beetle waits behind a gate on a slope, under a stack of three or four pins.
Level den(Random r) {
  final flip = r.nextBool(), mid = 40.0 + r.nextInt(4) * 3, right = 84.0 + r.nextInt(3) * 2, low = 22.0 + r.nextInt(3) * 3;
  double fx(double x) => flip ? 100 - x : x;
  Seg seg(double a, double b, double c, double d) => Seg(fx(a), b, fx(c), d);
  Pile pile(Kind k, double x, double y, int cols, int rows) => Pile(k, flip ? 100 - x - (cols - 1) * 3.1 - .7 : x, y, cols, rows);
  double floorAt(double x) => 125 - (x - low) * .25;
  final kinds = [Kind.ember, Kind.water, Kind.acorn, if (r.nextBool()) const [Kind.ember, Kind.water, Kind.acorn][r.nextInt(3)]]..shuffle(r);
  final step = 72 / kinds.length, cols = ((right - mid - 8) / 3.1).floor();
  final pins = <Seg>[], piles = <Pile>[];
  for (final (i, k) in kinds.indexed) {
    final y = 12 + step * (i + 1), rows = k == Kind.ember ? 1 : 3;
    pins.add(seg(mid + 1, y, right + 4, y));
    final n = k == Kind.ember ? min(cols, 5 + r.nextInt(4)) : cols;
    piles.add(pile(k, k == Kind.ember ? right - 6 - n * 3.1 : mid + 4, y - 3 - rows * 3.1, n, rows));
  }
  pins.add(seg(mid, floorAt(mid) - 3, mid, 82));
  return Level(
    walls: [
      seg(8, 10, 8, 119), seg(8, 119, low, 125), seg(low, 125, right, floorAt(right)), seg(right, 10, right, floorAt(right)),
      seg(8, 88, mid, 88), seg(mid, 10, mid, 88),
    ],
    pins: pins,
    piles: piles,
    hero: Point(fx(low), 115),
    beetles: [Point(fx(right - 11), floorAt(right - 11) - 7)],
    goal: 12,
    solution: const [],
  );
}

Level board(Random r) {
  final w = 40.0 + r.nextInt(5) * 7, left = (100 - w) / 2, right = left + w;
  final rows = 2 + r.nextInt(2), beetle = r.nextInt(3) == 0;
  final walls = <Seg>[], pins = <Seg>[], piles = <Pile>[];
  void chamber(double x1, double x2, double y, double h, bool toRight) {
    pins.add(toRight ? Seg(x1 + 1, y, x2 + 5, y) : Seg(x2 - 1, y, x1 - 5, y));
    final kind = const [Kind.acorn, Kind.acorn, Kind.water, Kind.water, Kind.ember][r.nextInt(5)];
    final cols = ((x2 - x1 - 7) / 3.1).floor();
    final deep = kind == Kind.ember ? 1 + r.nextInt(2) : 3 + r.nextInt(2);
    final n = min(deep, (h / 3.1).floor() - 2);
    piles.add(Pile(kind, x1 + 4, y - 3 - n * 3.1, cols, n));
  }

  final top = 14.0, bottom = beetle ? 82.0 : 88.0, step = (bottom - top) / rows;
  var splits = 0;
  for (var i = 0; i < rows; i++) {
    final y = top + step * (i + 1);
    if (splits < 1 && w > 44 && r.nextBool()) {
      splits++;
      final mid = left + w * const [.4, .5, .6][r.nextInt(3)];
      walls.add(Seg(mid, i == 0 ? 10 : y - step + 5, mid, y + 4));
      chamber(left, mid, y, step, false);
      chamber(mid, right, y, step, true);
    } else {
      chamber(left, right, y, step, r.nextBool());
    }
  }
  final heroLeft = r.nextBool();
  final heroX = beetle ? (heroLeft ? left + 10 : right - 10) : left + w * const [.3, .5, .7][r.nextInt(3)];
  final beetles = <Point<double>>[];
  double floorAt(double x) => 124 - (x - heroX).abs() * .24;
  walls
    ..add(Seg(left, 10, left, floorAt(left)))
    ..add(Seg(right, 10, right, floorAt(right)))
    ..add(Seg(left, floorAt(left), heroX, 124))
    ..add(Seg(heroX, 124, right, floorAt(right)));
  if (beetle) {
    final gx = heroX + (heroLeft ? 13 : -13), bx = heroLeft ? right - 9 : left + 9;
    pins.add(Seg(gx, floorAt(gx) - 3, gx, 97));
    walls.add(Seg(gx, 89, heroLeft ? left : right, 85));
    beetles.add(Point(bx, floorAt(bx) - 7));
  }
  final acorns = piles.where((p) => p.kind == Kind.acorn).fold(0, (n, p) => n + p.cols * p.rows);
  return Level(walls: walls, pins: pins, piles: piles, hero: Point(heroX, 116), beetles: beetles, goal: max(10, acorns ~/ 2), solution: const []);
}

Body copy(Body b) => Body(b.x, b.y, b.r, b.kind)
  ..px = b.px
  ..py = b.py;

/// Continues from a played board, so orders that start alike are simulated once.
Sim fork(Sim s) {
  final n = Sim(s.level)..collected = s.collected;
  n.outcome = s.outcome;
  n.grains
    ..clear()
    ..addAll(s.grains.map(copy));
  n.beetles
    ..clear()
    ..addAll(s.beetles.map(copy));
  n.hero
    ..x = s.hero.x
    ..y = s.hero.y
    ..px = s.hero.px
    ..py = s.hero.py;
  for (final (i, p) in s.pins.indexed) {
    n.pins[i]
      ..pulled = p.pulled
      ..out = p.out;
  }
  return n;
}

/// Runs until the board is decided, has come to rest, or [t] seconds have passed.
void rest(Sim s, double t) {
  var quiet = 0;
  for (var i = 0; i < t / Sim.dt && s.outcome == Outcome.playing && quiet < 30; i++) {
    s.step();
    final still = [...s.grains, ...s.beetles].every((b) => (b.x - b.px).abs() < .03 && (b.y - b.py).abs() < .03);
    quiet = still && s.pins.every((p) => !p.pulled || p.gone) ? quiet + 1 : 0;
  }
}

Sim play(Level l, List<int> order, double gap) {
  final s = Sim(l);
  void wait(double t) {
    for (var i = 0; i < t / Sim.dt && s.outcome == Outcome.playing; i++) {
      s.step();
    }
  }

  wait(1);
  for (final p in order) {
    s.pull(p);
    wait(gap);
  }
  wait(4);
  return s;
}

/// Prints a found board as Dart: find dump <seed> <win digits> <trap digits>
void dump(int seed, String win, String trap) {
  final l = boardFor(seed);
  String n(double v) => v.toStringAsFixed(1).replaceFirst(RegExp(r'\.0$'), '');
  String segs(List<Seg> v) => v.map((s) => 'Seg(${n(s.x1)}, ${n(s.y1)}, ${n(s.x2)}, ${n(s.y2)})').join(', ');
  String point(Point<double> p) => 'Point(${n(p.x)}, ${n(p.y)})';
  print('''  Level(
    walls: [${segs(l.walls)}],
    pins: [${segs(l.pins)}],
    piles: [${l.piles.map((p) => 'Pile(${p.kind}, ${n(p.x)}, ${n(p.y)}, ${p.cols}, ${p.rows})').join(', ')}],
    hero: ${point(l.hero)},${l.beetles.isEmpty ? '' : '\n    beetles: [${l.beetles.map(point).join(', ')}],'}
    goal: ${min(l.goal, 30)},
    solution: ${win.split('')},
    trap: ${trap.split('')},
  ),''');
}

void main(List<String> args) {
  if (args.first == 'dump') return dump(int.parse(args[1]), args[2], args[3]);
  final why = <String, int>{};
  void no(String r) => why[r] = (why[r] ?? 0) + 1;
  final clock = Stopwatch()..start(), limit = int.parse(args[1]);
  for (var seed = int.parse(args[0]); clock.elapsed.inSeconds < limit; seed++) {
    final l = boardFor(seed);
    final kinds = l.piles.map((p) => p.kind).toSet();
    if (!kinds.contains(Kind.acorn) || !kinds.contains(Kind.ember)) continue;
    if (l.pins.any((p) => p.x2 > 92 || p.x2 < 8)) continue;
    final wins = <List<int>>[];
    var lost = 0;
    List<int>? trap;
    void walk(Sim from, List<int> order) {
      for (var p = 0; p < l.pins.length; p++) {
        if (order.contains(p)) continue;
        final s = fork(from)..pull(p), o = [...order, p];
        rest(s, 5);
        if (s.outcome == Outcome.won) {
          wins.add(o);
        } else if (s.outcome != Outcome.playing || o.length == l.pins.length) {
          lost++;
          if (trap == null || o.length < trap!.length) trap = o;
        } else {
          walk(s, o);
        }
      }
    }

    final start = Sim(l);
    rest(start, 3);
    if (start.outcome != Outcome.playing) {
      no('starts broken');
      continue;
    }
    walk(start, []);
    if (wins.isEmpty) { no('unwinnable'); continue; }
    final mossy = l.piles.any((p) => p.kind == Kind.seed);
    if (trap == null || (mossy ? wins.any((o) => !o.contains(0)) : lost < wins.length * 2)) { no('too easy'); continue; }
    wins.sort((a, b) => a.length - b.length);
    // Every win must be the same length and hold up at other tapping speeds.
    final best = wins.where((o) => gaps.every((g) => play(l, o, g).outcome == Outcome.won)).firstOrNull;
    if (best == null || best.length < 2 || wins.first.length < best.length) { no('fragile or short'); continue; }
    if (!gaps.every((g) => play(l, trap!, g).outcome != Outcome.won)) { no('weak trap'); continue; }
    no('kept');
    print('$seed pins=${l.pins.length} win=$best trap=$trap wins=${wins.length} lost=$lost beetle=${l.beetles.length} ${l.piles.map((p) => p.kind.name[0]).join()} goal=${l.goal}');
  }  print('# $why');
}
