import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quillby/main.dart';
import 'package:quillby/save.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('repair, settings, legal pages and reset work on a small phone with large text', (tester) async {
    tester.view
      ..physicalSize = const Size(320, 568)
      ..devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 1.5;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    SharedPreferences.setMockInitialValues({'solved': 2, 'acorns': 18});
    final save = Save(await SharedPreferences.getInstance());
    Future<void> settle() async {
      for (var i = 0; i < 12; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
    }

    await tester.pumpWidget(QuillbyApp(save: save));
    await tester.tap(find.textContaining('Patch the roof'));
    await settle();
    expect((save.repaired, save.acorns), (1, 3));
    await tester.tap(find.byTooltip('Levels'));
    await settle();
    await tester.tap(find.text('4'));
    await settle();
    expect(find.text('Level 4'), findsNothing, reason: 'level 4 is still locked');
    await tester.tap(find.text('2'));
    await settle();
    expect(find.text('Level 2'), findsOneWidget);
    await tester.tap(find.byTooltip('Back').last);
    await settle();
    expect(find.text('Levels'), findsNothing, reason: 'back from a level leads home');
    await tester.tap(find.byTooltip('Settings'));
    await settle();
    await tester.tap(find.text('Privacy Policy'));
    await settle();
    expect(find.textContaining('does not collect'), findsOneWidget);
    await tester.pageBack();
    await settle();
    await tester.scrollUntilVisible(find.text('Reset progress'), 100, scrollable: find.byType(Scrollable).first);
    await tester.tap(find.text('Reset progress'));
    await settle();
    await tester.tap(find.text('Erase'));
    await settle();
    expect((save.solved, save.repaired, save.acorns), (0, 0, 0));
    expect(tester.takeException(), isNull);
  });
}
