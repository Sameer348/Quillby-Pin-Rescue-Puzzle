// Captioned store screenshots taken from the real screens: flutter test tool/screens_test.dart
// ignore_for_file: invalid_use_of_visible_for_testing_member
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quillby/game/levels.dart';
import 'package:quillby/game/play_screen.dart';
import 'package:quillby/home/home_screen.dart';
import 'package:quillby/save.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Level number, pins pulled before the picture, and seconds after the last pull.
const shots = <(String, String, int, List<int>, double)>[
  ('1_pull', 'Pull the right pin first', 1, [0], .55),
  ('2_cool', 'Cool the hot embers', 2, [0], .75),
  ('3_moss', 'Grow moss to block the way', 5, [0, 1], .7),
  ('4_beetle', 'Outsmart the beetles', 8, [], 1),
  ('5_home', 'Rebuild a cozy tree home', 0, [], 1),
  ('6_think', '40 puzzles, no ads', 36, [], 1),
  ('check_home', 'Not for the store', -1, [], 1),
];

void main() {
  for (final (device, size, ratio) in const [('phone', Size(360, 640), 3.0), ('iphone_6_9', Size(440, 956), 3.0), ('ipad_13', Size(1032, 1376), 2.0)]) {
    for (final (name, caption, level, pulls, after) in shots) {
      testWidgets('$device $name', (tester) async {
        await tester.runAsync(() async {
          final root = File(Platform.resolvedExecutable).parent.path;
          final fonts = '${root.split('/bin/cache').first}/bin/cache/artifacts/material_fonts';
          Future<ByteData> read(String p) async => ByteData.sublistView(await File(p).readAsBytes());
          await (FontLoader('Roboto')..addFont(read('$fonts/Roboto-Regular.ttf'))..addFont(read('$fonts/Roboto-Medium.ttf'))).load();
          await (FontLoader('MaterialIcons')..addFont(read('$fonts/MaterialIcons-Regular.otf'))).load();
          await (FontLoader('Title')..addFont(read('/System/Library/Fonts/Supplemental/Georgia Bold.ttf'))).load();
        });
        tester.view
          ..physicalSize = size * ratio
          ..devicePixelRatio = ratio;
        addTearDown(tester.view.reset);
        SharedPreferences.setMockInitialValues(level < 0 ? {'solved': 8, 'acorns': 0, 'repaired': 4} : {'solved': 40, 'acorns': 0, 'repaired': 12});
        final save = Save(await SharedPreferences.getInstance());
        final key = GlobalKey();
        final head = size.height * .17;
        await tester.pumpWidget(
          RepaintBoundary(
            key: key,
            child: MaterialApp(
              debugShowCheckedModeBanner: false,
              theme: ThemeData(
                fontFamily: 'Roboto',
                colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFFD9A336), brightness: Brightness.dark, surface: const Color(0xFF26140F)),
                filledButtonTheme: FilledButtonThemeData(
                  style: FilledButton.styleFrom(minimumSize: const Size(160, 52), backgroundColor: const Color(0xFF3B7340), foregroundColor: Colors.white),
                ),
              ),
              home: Material(
                color: const Color(0xFF1F5A63),
                child: Column(
                  children: [
                    SizedBox(
                      height: head,
                      child: Center(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          child: Text(
                            caption,
                            textAlign: TextAlign.center,
                            style: TextStyle(fontFamily: 'Title', fontSize: size.width * .078, height: 1.15, color: const Color(0xFFFFE9C8)),
                          ),
                        ),
                      ),
                    ),
                    Expanded(
                      child: ClipRRect(
                        borderRadius: const BorderRadius.vertical(top: Radius.circular(26)),
                        child: level <= 0 ? HomeScreen(save: save) : PlayScreen(index: level - 1, onWon: (_) {}),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
        Future<void> run(double seconds) async {
          for (var i = 0; i < seconds * 60; i++) {
            await tester.pump(const Duration(microseconds: 16667));
          }
        }

        await run(1);
        for (final (i, pin) in pulls.indexed) {
          final board = tester.getRect(find.byKey(const Key('board'))), p = levels[level - 1].pins[pin];
          await tester.tapAt(board.topLeft + Offset(p.x2, p.y2) * (board.width / 100));
          await run(i == pulls.length - 1 ? after : 3);
        }
        expect(tester.takeException(), isNull);
        await tester.runAsync(() async {
          final img = await (key.currentContext!.findRenderObject()! as RenderRepaintBoundary).toImage(pixelRatio: ratio);
          final png = await img.toByteData(format: ui.ImageByteFormat.png);
          File(level < 0 ? 'build/$device-$name.png' : 'store/screenshots/$device/$name.png')
            ..parent.createSync(recursive: true)
            ..writeAsBytesSync(png!.buffer.asUint8List());
        });
      });
    }
  }
}
