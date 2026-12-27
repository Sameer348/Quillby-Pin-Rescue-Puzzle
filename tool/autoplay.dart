// The game plays itself on a device and logs frame times: flutter run --profile -t tool/autoplay.dart
// Lines go to tmp/autoplay.txt in the app's container. The player's own save is left alone.
// ignore_for_file: invalid_use_of_visible_for_testing_member
import 'dart:async';
import 'dart:io';
import 'dart:ui';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:quillby/game/levels.dart';
import 'package:quillby/main.dart';
import 'package:quillby/save.dart';
import 'package:quillby/sound.dart';
import 'package:shared_preferences/shared_preferences.dart';

final _log = File('${Directory.systemTemp.path}/autoplay.txt');
void say(String line) => _log.writeAsStringSync('$line\n', mode: FileMode.append, flush: true);

Future<void> wait(int ms) => Future<void>.delayed(Duration(milliseconds: ms));

Rect? find(bool Function(Widget) test) {
  Rect? hit;
  void walk(Element e) {
    final box = test(e.widget) ? e.findRenderObject() : null;
    if (box is RenderBox && box.attached) hit = box.localToGlobal(Offset.zero) & box.size; // the last match is on top
    e.visitChildren(walk);
  }

  WidgetsBinding.instance.rootElement!.visitChildren(walk);
  return hit;
}

Rect? text(String s) => find((w) => w is Text && (w.data ?? '').startsWith(s));

var _pointer = 100;
Future<void> tapAt(Offset o) async {
  final p = _pointer++;
  GestureBinding.instance.handlePointerEvent(PointerDownEvent(pointer: p, position: o));
  await wait(40);
  GestureBinding.instance.handlePointerEvent(PointerUpEvent(pointer: p, position: o));
}

Future<bool> tap(String label, {int seconds = 6}) async {
  for (var n = 0; n < seconds * 5; n++) {
    if (text(label) case final r?) {
      await tapAt(r.center);
      await wait(700);
      return true;
    }
    await wait(200);
  }
  say('ERROR missing: $label');
  return false;
}

final _times = <FrameTiming>[];
void report(String what) {
  if (_times.isEmpty) return;
  double at(int Function(FrameTiming) f, double q) => ((_times.map(f).toList()..sort())[(q * (_times.length - 1)).round()]) / 1000;
  int build(FrameTiming f) => f.buildDuration.inMicroseconds;
  int raster(FrameTiming f) => f.rasterDuration.inMicroseconds;
  say('$what: ${_times.length} frames, build p50 ${at(build, .5)} p99 ${at(build, .99)} ms, raster p50 ${at(raster, .5)} p99 ${at(raster, .99)} ms');
  _times.clear();
}

Future<void> play(int level, List<int> order, String expected) async {
  await wait(1200);
  for (final i in order) {
    final board = find((w) => w.key == const Key('board'))!, p = levels[level].pins[i];
    await tapAt(board.topLeft + Offset(p.x2, p.y2) * (board.width / 100));
    await wait(3000);
  }
  for (var n = 0; n < 40 && text(expected) == null; n++) {
    await wait(200);
  }
  say('${text(expected) == null ? 'ERROR no' : 'ok'} "$expected" on level ${level + 1}');
  await wait(900);
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  _log.writeAsStringSync('');
  FlutterError.onError = (d) => say('ERROR ${d.exceptionAsString()}');
  PlatformDispatcher.instance.onError = (e, s) {
    say('ERROR $e\n$s');
    return true;
  };
  SharedPreferences.setMockInitialValues({});
  final save = Save(await SharedPreferences.getInstance()), sound = Sound(save);
  WidgetsBinding.instance.addTimingsCallback(_times.addAll);
  runApp(QuillbyApp(save: save, sound: sound));
  unawaited(sound.init());
  await wait(4000);
  report('home');
  await tap('Play level 1');
  for (var i = 0; i < 8; i++) {
    if (i == 1) {
      await play(i, levels[i].trap!, 'Not enough acorns');
      await tap('Try again');
    }
    await play(i, levels[i].solution, 'Acorns saved!');
    report('level ${i + 1}');
    if (i < 7) await tap('Next level');
  }
  WidgetsBinding.instance.rootElement!.visitChildren((e) {
    void walk(Element e) => e is StatefulElement && e.state is NavigatorState ? (e.state as NavigatorState).popUntil((r) => r.isFirst) : e.visitChildren(walk);
    walk(e);
  });
  await wait(1200);
  for (final r in ['Patch the roof', 'Round front door', 'Hearth and chimney', 'Patchwork bed']) {
    await tap(r);
    await wait(1200);
  }
  say('${save.solved == 8 && save.repaired == 4 && save.acorns == 0 ? 'ok' : 'ERROR'} save: ${save.solved} solved, ${save.repaired} repaired, ${save.acorns} acorns');
  report('home repaired');
  say('AUTOPLAY done');
}
