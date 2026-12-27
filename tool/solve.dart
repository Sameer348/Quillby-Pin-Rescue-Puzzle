// Plays every pin order of the given levels (all by default): dart run tool/solve.dart 3 4
import 'package:quillby/game/levels.dart';
import 'package:quillby/game/sim.dart';

Iterable<List<int>> orders(List<int> left) sync* {
  yield [];
  for (final p in left) {
    for (final rest in orders([...left]..remove(p))) {
      yield [p, ...rest];
    }
  }
}

void show(Sim sim) {
  final g = List.generate(44, (_) => List.filled(50, ' '));
  void put(double x, double y, String c) {
    if (x >= 0 && x < 100 && y >= 0 && y < 132) g[y ~/ 3][x ~/ 2] = c;
  }

  for (final (s, r) in sim.solids) {
    for (var k = 0.0; k <= 1; k += .01) {
      put(s.x1 + (s.x2 - s.x1) * k, s.y1 + (s.y2 - s.y1) * k, r == Sim.wallR ? '#' : '=');
    }
  }
  for (final b in sim.grains) {
    put(b.x, b.y, 'aweosm'[b.kind!.index]);
  }
  for (final b in sim.beetles) {
    put(b.x, b.y, 'B');
  }
  put(sim.hero.x, sim.hero.y, 'Q');
  print(g.map((r) => r.join()).join('\n'));
}

void main(List<String> args) {
  final pick = args.isEmpty ? [for (var i = 1; i <= levels.length; i++) i] : args.map(int.parse).toList();
  for (final n in pick) {
    final level = levels[n - 1];
    void wait(Sim s, double t) {
      for (var i = 0; i < t / Sim.dt; i++) {
        s.step();
      }
    }

    final results = <String>[];
    for (final o in orders([for (var i = 0; i < level.pins.length; i++) i])) {
      final sim = Sim(level);
      wait(sim, 1);
      for (final p in o) {
        sim.pull(p);
        wait(sim, 4);
      }
      wait(sim, 4);
      results.add('$o ${sim.outcome.name} ${sim.collected}/${level.goal}');
      if (o.join() == level.solution.join() && sim.outcome != Outcome.won) show(sim);
    }
    print('LEVEL $n\n${results.join('\n')}');
  }
}
