import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'home/repairs.dart';

/// Progress, kept only on this device.
class Save extends ChangeNotifier {
  Save(this._prefs)
    : solved = _prefs.getInt('solved')?.clamp(0, 9999) ?? 0,
      acorns = _prefs.getInt('acorns')?.clamp(0, 999999) ?? 0,
      repaired = _prefs.getInt('repaired')?.clamp(0, repairs.length) ?? 0;
  final SharedPreferences _prefs;

  int solved, acorns, repaired;

  /// Replays are free practice: a level pays out only the first time.
  void win(int index, int found) {
    if (index != solved) return;
    solved++;
    acorns += found;
    _write();
  }

  bool get canRepair => repaired < repairs.length && acorns >= repairs[repaired].cost;

  void repair() {
    if (!canRepair) return;
    acorns -= repairs[repaired].cost;
    repaired++;
    _write();
  }

  void _write() {
    _prefs.setInt('solved', solved);
    _prefs.setInt('acorns', acorns);
    _prefs.setInt('repaired', repaired);
    notifyListeners();
  }
}
