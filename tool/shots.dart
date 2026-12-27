// Paints boards to PNG for a visual check: flutter test tool/shots.dart
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quillby/game/levels.dart';
import 'package:quillby/game/painter.dart';
import 'package:quillby/game/sim.dart';
import 'package:quillby/home/home_screen.dart';

void main() {
  testWidgets('home', (tester) async {
    await tester.runAsync(() async {
      final rec = ui.PictureRecorder();
      final canvas = Canvas(rec);
      for (final (i, done) in const [0, 6, 12].indexed) {
        canvas.save();
        canvas.translate(i * 400, 0);
        canvas.clipRect(const Rect.fromLTWH(0, 0, 390, 844));
        TreePainter(done, const AlwaysStoppedAnimation(1)).paint(canvas, const Size(390, 844));
        canvas.restore();
      }
      final img = await rec.endRecording().toImage(1190, 844);
      final data = await img.toByteData(format: ui.ImageByteFormat.png);
      Directory('build').createSync();
      File('build/home.png').writeAsBytesSync(data!.buffer.asUint8List());
    });
  });
  testWidgets('shots', (tester) async {
    await tester.runAsync(() async {
      final rec = ui.PictureRecorder();
      final canvas = Canvas(rec);
      for (final (i, level) in levels.indexed) {
        for (var row = 0; row < 1; row++) {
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
          canvas.translate(i % 10 * 205, i ~/ 10 * 268);
          canvas.clipRect(const Rect.fromLTWH(0, 0, 200, 260));
          BoardPainter(sim, () => 1).paint(canvas, const Size(200, 260));
          canvas.restore();
        }
      }
      final img = await rec.endRecording().toImage(2050, 1072);
      final data = await img.toByteData(format: ui.ImageByteFormat.png);
      Directory('build').createSync();
      File('build/boards.png').writeAsBytesSync(data!.buffer.asUint8List());
    });
  });
}
