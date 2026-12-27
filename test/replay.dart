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

/// Replays a quarter of the levels, so the four parts can run side by side.
void replayLevels(int part) {
  for (final (i, level) in levels.indexed) {
    if (i % 4 != part) continue;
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
        expect(play(level, trap).outcome, isNot(Outcome.won));
      });
    }
  }
}
