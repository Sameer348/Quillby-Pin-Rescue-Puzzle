import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quillby/game/play_screen.dart';

Future<void> run(WidgetTester tester, double seconds) async {
  for (var i = 0; i < seconds * 30; i++) {
    await tester.pump(const Duration(milliseconds: 33));
  }
}

Future<void> tapWorld(WidgetTester tester, double x, double y) async {
  final box = tester.getRect(find.byKey(const Key('board')));
  await tester.tapAt(box.topLeft + Offset(x, y) * (box.width / 100));
}

void main() {
  testWidgets('tapping a ring wins level 1 and opens level 2', (tester) async {
    final wins = <int>[];
    await tester.pumpWidget(MaterialApp(home: PlayScreen(index: 0, onWon: wins.add)));
    await run(tester, 1);
    await tapWorld(tester, 81, 60);
    await run(tester, 5);
    expect(find.text('Acorns saved!'), findsOneWidget);
    expect(wins, [0]);
    await tester.tap(find.text('Next level'));
    await tester.pump();
    expect(find.text('Level 2'), findsOneWidget);
    expect(find.text('0 / 15'), findsOneWidget);
  });

  testWidgets('a wrong pull loses and retry starts the same level clean', (tester) async {
    await tester.pumpWidget(MaterialApp(home: PlayScreen(index: 1, onWon: (_) => fail('must not win'))));
    await run(tester, 1);
    await tapWorld(tester, 81, 86);
    await run(tester, 4);
    expect(find.text('Too hot!'), findsOneWidget);
    await tester.tap(find.text('Try again'));
    await tester.pump();
    expect(find.text('Level 2'), findsOneWidget);
    expect(find.text('Too hot!'), findsNothing);
  });

  testWidgets('a screen reader can pull a pin', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(MaterialApp(home: PlayScreen(index: 0, onWon: (_) {})));
    await run(tester, 1);
    tester.semantics.tap(find.semantics.byLabel('Pull pin 1'));
    await run(tester, 5);
    expect(find.text('Acorns saved!'), findsOneWidget);
    handle.dispose();
  });

  test('the app carries no personal or web links', () {
    for (final f in Directory('lib').listSync(recursive: true).whereType<File>()) {
      expect(f.readAsStringSync().toLowerCase(), isNot(anyOf(contains('github'), contains('sameer'), contains('http'))), reason: f.path);
    }
  });
}
