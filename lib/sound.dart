import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'save.dart';

/// Sound, music and vibration. A device without working audio still plays the game.
class Sound with WidgetsBindingObserver {
  Sound(this._save);
  final Save _save;
  final _pools = <String, AudioPool>{};
  final _lastPlayed = <String, DateTime>{};
  AudioPlayer? _music;
  bool _away = false, _playing = false;

  Future<void> init() async {
    WidgetsBinding.instance.addObserver(this);
    try {
      await AudioPlayer.global.setAudioContext(
        AudioContextConfig(respectSilence: true, focus: AudioContextConfigFocus.mixWithOthers).build(),
      );
      for (final n in const ['pull', 'acorn', 'hiss', 'grow', 'tap', 'win', 'lose', 'repair']) {
        _pools[n] = await AudioPool.createFromAsset(path: 'audio/$n.wav', maxPlayers: 2);
      }
      final music = AudioPlayer();
      await music.setReleaseMode(ReleaseMode.loop);
      await music.setSource(AssetSource('audio/music.m4a'));
      await music.setVolume(.35);
      _music = music;
      _save.addListener(_refresh);
      await _refresh();
    } on Object catch (e) {
      debugPrint('Audio is off: $e');
    }
  }

  void play(String name) {
    final now = DateTime.now(), last = _lastPlayed[name];
    // Dozens of acorns can land in one frame; a few ticks sound better than a buzz.
    if (!_save.sounds || _away || (last != null && now.difference(last).inMilliseconds < 60)) return;
    _lastPlayed[name] = now;
    _pools[name]?.start(volume: .7).ignore();
  }

  void buzz({bool strong = false}) {
    if (_save.buzz) (strong ? HapticFeedback.mediumImpact() : HapticFeedback.selectionClick()).ignore();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _away = state != AppLifecycleState.resumed;
    _refresh().ignore();
  }

  Future<void> _refresh() async {
    final want = _save.music && !_away;
    if (want == _playing) return;
    _playing = want;
    await (want ? _music?.resume() : _music?.pause());
  }
}
