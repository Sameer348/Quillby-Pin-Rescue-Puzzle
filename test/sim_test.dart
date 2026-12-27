import 'package:flutter_test/flutter_test.dart';
import 'package:quillby/game/levels.dart';
import 'package:quillby/game/sim.dart';

import 'replay.dart';

void main() {
  test('Quillby stands on the floor in every level', () {
    for (final (i, level) in levels.indexed) {
      final sim = Sim(level);
      for (var k = 0; k < 240; k++) {
        sim.step();
      }
      final y = sim.hero.y;
      for (var k = 0; k < 60; k++) {
        sim.step();
        expect((sim.hero.y - y).abs(), lessThan(.2), reason: 'level ${i + 1} hovers');
      }
      expect(y, greaterThan(108), reason: 'level ${i + 1} floats at $y');
    }
  });
  test('every pin ring is on the board and can be tapped', () {
    for (final (i, level) in levels.indexed) {
      for (final p in level.pins) {
        final d = Pin(p).length;
        final x = p.x2 + (p.x2 - p.x1) / d * 3.2, y = p.y2 + (p.y2 - p.y1) / d * 3.2;
        expect(x > 4 && x < 96 && y > 4 && y < 126, isTrue, reason: 'level ${i + 1} ring at $x, $y');
      }
    }
  });
  test('level 5 is won by growing moss', () {
    final sim = play(levels[4], levels[4].solution);
    expect(sim.grains.where((g) => g.kind == Kind.moss).length, greaterThan(1));
  });
}
