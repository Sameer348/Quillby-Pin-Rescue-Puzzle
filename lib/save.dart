import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'home/repairs.dart';

/// Progress, kept only on this device.
class Save extends ChangeNotifier {
  Save(this._prefs)
    : solved = _prefs.getInt('solved')?.clamp(0, 9999) ?? 0,
      acorns = _prefs.getInt('acorns')?.clamp(0, 999999) ?? 0,
      repaired = _prefs.getInt('repaired')?.clamp(0, repairs.length) ?? 0,
      music = _prefs.getBool('music') ?? true,
      sounds = _prefs.getBool('sounds') ?? true,
      buzz = _prefs.getBool('buzz') ?? true;
  final SharedPreferences _prefs;

  int solved, acorns, repaired;
  bool music, sounds, buzz;

  void setSound({bool? music, bool? sounds, bool? buzz}) {
    this.music = music ?? this.music;
    this.sounds = sounds ?? this.sounds;
    this.buzz = buzz ?? this.buzz;
    _write();
  }

  /// Replays are free practice: a level pays out only the first time.
  static const reward = 15;

  void win(int index) {
    if (index != solved) return;
    solved++;
    acorns += reward;
    _write();
  }

  bool get canRepair => repaired < repairs.length && acorns >= repairs[repaired].cost;

  void repair() {
    if (!canRepair) return;
    acorns -= repairs[repaired].cost;
    repaired++;
    _write();
  }

  /// Erases the game, but keeps the sound settings.
  void reset() {
    solved = acorns = repaired = 0;
    _write();
  }

  void _write() {
    _prefs.setInt('solved', solved);
    _prefs.setInt('acorns', acorns);
    _prefs.setInt('repaired', repaired);
    _prefs.setBool('music', music);
    _prefs.setBool('sounds', sounds);
    _prefs.setBool('buzz', buzz);
    notifyListeners();
  }
}
