import 'package:flutter_test/flutter_test.dart';
import 'package:quillby/game/levels.dart';
import 'package:quillby/game/sim.dart';

Sim play(Level level, List<int> order, {double frame = 1 / 60}) {
  final sim = Sim(level);
  void run(double seconds) {
    for (var t = 0.0; t < seconds && sim.outcome == Outcome.playing; t += frame) {
      sim.advance(frame);
    }
  }

  run(1);
  for (final pin in order) {
    sim.pull(pin);
    run(4);
  }
  run(8);
  return sim;
}

void main() {
  test('every pin ring is on the board and can be tapped', () {
    for (final (i, level) in levels.indexed) {
      for (final p in level.pins) {
        final d = Pin(p).length;
        final x = p.x2 + (p.x2 - p.x1) / d * 3.2, y = p.y2 + (p.y2 - p.y1) / d * 3.2;
        expect(x > 4 && x < 96 && y > 4 && y < 126, isTrue, reason: 'level ${i + 1} ring at $x, $y');
      }
    }
  });
  test('level 4 is won by growing moss', () {
    final sim = play(levels[3], levels[3].solution);
    expect(sim.grains.where((g) => g.kind == Kind.moss).length, greaterThan(1));
  });
  for (final (i, level) in levels.indexed) {
    test('level ${i + 1}: nothing happens before a pull', () {
      final sim = play(level, []);
      expect(sim.outcome, Outcome.playing);
      expect(sim.collected, 0);
    });
    test('level ${i + 1}: the solution wins at 30, 60 and 120 fps', () {
      for (final fps in [30, 60, 120]) {
        final sim = play(level, level.solution, frame: 1 / fps);
        expect(sim.outcome, Outcome.won, reason: '$fps fps, collected ${sim.collected}/${level.goal}');
      }
    });
    test('level ${i + 1}: every pin of the solution is needed', () {
      for (final skip in level.solution) {
        final order = [...level.solution]..remove(skip);
        expect(play(level, order).outcome, isNot(Outcome.won), reason: 'won without pin $skip');
      }
    });
    if (level.trap case final trap?) {
      test('level ${i + 1}: the trap order fails', () {
        expect(play(level, trap).outcome, isNot(anyOf(Outcome.won, Outcome.playing)));
      });
    }
  }
}
