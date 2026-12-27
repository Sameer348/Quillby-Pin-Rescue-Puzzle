import 'package:flutter_test/flutter_test.dart';
import 'package:quillby/game/levels.dart';
import 'package:quillby/home/repairs.dart';
import 'package:quillby/save.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('the levels pay for exactly the whole home', () {
    expect(repairs.fold(0, (sum, r) => sum + r.cost), levels.length * Save.reward);
  });
  test('levels pay once, repairs cost acorns, and both survive a restart', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final save = Save(prefs);
    save.repair();
    expect(save.repaired, 0);
    save.win(0);
    save.win(0);
    expect(save.acorns, 15);
    save.repair();
    save.repair();
    final again = Save(prefs);
    expect((again.solved, again.acorns, again.repaired), (1, 0, 1));
  });
}
