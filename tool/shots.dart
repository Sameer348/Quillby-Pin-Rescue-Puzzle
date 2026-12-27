// Paints boards to PNG for a visual check: flutter test tool/shots.dart
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quillby/game/levels.dart';
import 'package:quillby/game/painter.dart';
import 'package:quillby/game/sim.dart';

void main() {
  testWidgets('shots', (tester) async {
    await tester.runAsync(() async {
      final rec = ui.PictureRecorder();
      final canvas = Canvas(rec);
      for (final (i, level) in levels.indexed) {
        for (var row = 0; row < 2; row++) {
          final sim = Sim(level);
          void wait(double s) {
            for (var k = 0; k < s / Sim.dt; k++) {
              sim.step();
            }
          }

          wait(1);
          if (row == 1) {
            for (final p in level.solution.take(level.solution.length - 1)) {
              sim.pull(p);
              wait(3);
            }
            sim.pull(level.solution.last);
            wait(.7);
          }
          canvas.save();
          canvas.translate(i * 410, row * 530);
          canvas.clipRect(const Rect.fromLTWH(0, 0, 400, 520));
          BoardPainter(sim, () => 1).paint(canvas, const Size(400, 520));
          canvas.restore();
        }
      }
      final img = await rec.endRecording().toImage(levels.length * 410, 1060);
      final data = await img.toByteData(format: ui.ImageByteFormat.png);
      Directory('build').createSync();
      File('build/boards.png').writeAsBytesSync(data!.buffer.asUint8List());
    });
  });
}
