import 'package:flutter_test/flutter_test.dart';
import 'package:quillby/save.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('levels pay once, repairs cost acorns, and both survive a restart', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final save = Save(prefs);
    save.repair();
    expect(save.repaired, 0);
    save.win(0, 20);
    save.win(0, 20);
    expect(save.acorns, 20);
    save.repair();
    save.repair();
    final again = Save(prefs);
    expect((again.solved, again.acorns, again.repaired), (1, 5, 1));
  });
}
