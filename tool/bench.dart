// Simulation cost per 60 fps frame, and a fingerprint to compare results: dart run tool/bench.dart
import 'package:quillby/game/levels.dart';
import 'package:quillby/game/sim.dart';

void main() {
  for (final (i, l) in levels.indexed) {
    final s = Sim(l), w = Stopwatch()..start();
    var steps = 0;
    for (final p in [-1, ...l.solution]) {
      if (p >= 0) s.pull(p);
      for (var k = 0; k < 360 && s.outcome == Outcome.playing; k++, steps++) {
        s.step();
      }
    }
    final sum = s.grains.fold(0.0, (a, g) => a + g.x * 3 + g.y);
    print('${i + 1}: ${(w.elapsedMicroseconds / steps * 2 / 1000).toStringAsFixed(2)} ms/frame, ${s.outcome.name} ${s.collected}, ${sum.toStringAsFixed(6)}');
  }
}
