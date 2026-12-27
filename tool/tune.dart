// Win margin of a level under slightly different pull times: dart run tool/tune.dart 4
import 'package:quillby/game/levels.dart';
import 'package:quillby/game/sim.dart';

void main(List<String> args) {
  final level = levels[int.parse(args[0]) - 1];
  for (final order in [level.solution, ?level.trap]) {
    final out = <String>[];
    for (var k = 0; k < 6; k++) {
      final sim = Sim(level);
      void wait(double t) {
        for (var i = 0; i < t / Sim.dt; i++) {
          sim.step();
        }
      }

      wait(1 + k * .13);
      for (final p in order) {
        sim.pull(p);
        wait(3 + k * .21);
      }
      wait(6);
      out.add('${sim.outcome.name}:${sim.collected}');
    }
    print('$order $out');
  }
}
