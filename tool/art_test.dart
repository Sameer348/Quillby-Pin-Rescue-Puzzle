// Paints the icon and feature graphic from the game's own art: flutter test tool/art_test.dart
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quillby/game/painter.dart';
import 'package:quillby/game/sim.dart';
import 'package:quillby/home/home_screen.dart';

Future<void> save(String path, int w, int h, void Function(Canvas) paint) async {
  final rec = ui.PictureRecorder();
  paint(Canvas(rec));
  final img = await rec.endRecording().toImage(w, h);
  final png = await img.toByteData(format: ui.ImageByteFormat.png);
  File(path)
    ..parent.createSync(recursive: true)
    ..writeAsBytesSync(png!.buffer.asUint8List());
}

/// 100 x 100: Quillby under a brass pin, in the hollow of his tree.
void icon(Canvas c, {bool back = true, bool front = true}) {
  const all = Rect.fromLTWH(0, 0, 100, 100);
  if (back) {
    c.drawRect(all, Paint()..shader = const RadialGradient(center: Alignment(-.3, -.4), radius: 1.1, colors: [Color(0xFF58B7B0), Color(0xFF2A7580), Color(0xFF123F50)]).createShader(all));
  }
  if (!front) return;
  Paint line(int v, double w) => Paint()..color = Color(v)..style = PaintingStyle.stroke..strokeWidth = w..strokeCap = StrokeCap.round;
  paintQuillby(c, const Offset(47, 60), 21, 1, Outcome.playing);
  for (final (col, w, o) in const [(0xFF5C340E, 8.5, 0.0), (0xFFD9A336, 6.0, 0.0), (0xFFFFF0BE, 1.4, -1.4)]) {
    c.drawLine(Offset(21, 25 + o), Offset(63, 25 + o), line(col, w));
  }
  c.drawCircle(const Offset(72, 25), 7.5, line(0xFF5C340E, 7));
  c.drawCircle(const Offset(72, 25), 7.5, line(0xFFD9A336, 4.6));
  c.drawArc(Rect.fromCircle(center: const Offset(72, 25), radius: 7.9), 3.1, 1.6, false, line(0xFFFFF0BE, 1.3));
}

void main() {
  testWidgets('art', (tester) async {
    await tester.runAsync(() async {
      final font = File('/System/Library/Fonts/Supplemental/Georgia Bold.ttf');
      await (FontLoader('Title')..addFont(font.readAsBytes().then((b) => ByteData.sublistView(b)))).load();
      void scaled(Canvas c, double k, void Function() f) {
        c.save();
        c.scale(k);
        f();
        c.restore();
      }

      await save('store/icon_1024.png', 1024, 1024, (c) => scaled(c, 10.24, () => icon(c)));
      await save('store/play_icon_512.png', 512, 512, (c) => scaled(c, 5.12, () => icon(c)));
      await save('docs/icon.png', 192, 192, (c) => scaled(c, 1.92, () => icon(c)));
      for (final (dir, k) in const [('mdpi', 1.0), ('hdpi', 1.5), ('xhdpi', 2.0), ('xxhdpi', 3.0), ('xxxhdpi', 4.0)]) {
        final res = 'android/app/src/main/res/mipmap-$dir', legacy = (48 * k).round(), layer = (108 * k).round();
        await save('$res/ic_launcher.png', legacy, legacy, (c) => scaled(c, legacy / 100, () => icon(c)));
        await save('$res/ic_launcher_background.png', layer, layer, (c) => scaled(c, layer / 100, () => icon(c, front: false)));
        await save('$res/ic_launcher_foreground.png', layer, layer, (c) {
          c.translate(layer * .17, layer * .17);
          scaled(c, layer * .66 / 100, () => icon(c, back: false));
        });
      }
      for (final f in Directory('ios/Runner/Assets.xcassets/AppIcon.appiconset').listSync().whereType<File>()) {
        final m = RegExp(r'([\d.]+)x[\d.]+@(\d)x\.png$').firstMatch(f.path);
        if (m == null) continue;
        final n = (double.parse(m[1]!) * int.parse(m[2]!)).round();
        await save(f.path, n, n, (c) => scaled(c, n / 100, () => icon(c)));
      }
      for (final path in ['store/feature_graphic_1024x500.png', 'docs/feature.png']) {
        await save(path, 1024, 500, (c) {
          c.save();
          c.translate(500, -190);
          TreePainter(12, const AlwaysStoppedAnimation(1), foot: 180).paint(c, const Size(524, 1000));
          c.restore();
          const shade = Rect.fromLTWH(0, 0, 1024, 500);
          c.drawRect(shade, Paint()..shader = const LinearGradient(colors: [Color(0xFF26140F), Color(0xF026140F), Color(0x0026140F)], stops: [0, .42, .62]).createShader(shade));
          paintQuillby(c, const Offset(160, 385), 58, 1, Outcome.won);
          void text(String s, double size, Offset at, Color color) => (TextPainter(
            text: TextSpan(text: s, style: TextStyle(fontFamily: 'Title', fontSize: size, color: color, height: 1.1)),
            textDirection: TextDirection.ltr,
          )..layout()).paint(c, at);
          text('Quillby', 104, const Offset(72, 62), const Color(0xFFFFE9C8));
          text('Pull the pins.\nSave the acorns.', 38, const Offset(78, 190), const Color(0xFFF2C75C));
        });
      }
    });
  });
}
