import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum Sfx { tap, correct, wrong, count, go, finish, levelup, flip }

/// 효과음·배경음악·진동 관리. 실패해도 앱이 멈추지 않도록 모든 재생은 조용히 무시한다.
class Sound {
  Sound._();
  static final Sound I = Sound._();

  SharedPreferences? _p;
  bool sfxOn = true;
  bool musicOn = true;
  bool hapticOn = true;

  final _music = AudioPlayer();
  final _pool = List.generate(4, (_) => AudioPlayer());
  int _next = 0;
  bool _musicStarted = false;
  bool _inGame = false;

  static const _musicVol = 0.32;
  static const _musicVolInGame = 0.12;

  Future<void> init() async {
    _p = await SharedPreferences.getInstance();
    sfxOn = _p!.getBool('sfxOn') ?? true;
    musicOn = _p!.getBool('musicOn') ?? true;
    hapticOn = _p!.getBool('hapticOn') ?? true;
    try {
      await _music.setReleaseMode(ReleaseMode.loop);
      for (final p in _pool) {
        await p.setReleaseMode(ReleaseMode.stop);
      }
    } catch (_) {}
  }

  /// 브라우저는 사용자가 한 번 화면을 눌러야 소리를 낼 수 있어서, 첫 터치 때 부른다.
  Future<void> userInteracted() async {
    if (_musicStarted || !musicOn) return;
    _musicStarted = true;
    try {
      await _music.play(AssetSource('sounds/bgm.wav'),
          volume: _inGame ? _musicVolInGame : _musicVol);
    } catch (_) {
      _musicStarted = false;
    }
  }

  void play(Sfx s, {double volume = 0.8}) {
    if (!sfxOn) return;
    final p = _pool[_next];
    _next = (_next + 1) % _pool.length;
    p.stop().then((_) => p.play(AssetSource('sounds/${s.name}.wav'),
        volume: volume)).catchError((_) {});
  }

  void feedback(bool ok) {
    play(ok ? Sfx.correct : Sfx.wrong, volume: ok ? 0.7 : 0.6);
    if (!hapticOn) return;
    if (ok) {
      HapticFeedback.lightImpact();
    } else {
      HapticFeedback.heavyImpact();
    }
  }

  void setInGame(bool v) {
    _inGame = v;
    if (_musicStarted) {
      _music.setVolume(v ? _musicVolInGame : _musicVol).catchError((_) {});
    }
  }

  Future<void> setMusic(bool v) async {
    musicOn = v;
    await _p?.setBool('musicOn', v);
    if (!v) {
      _musicStarted = false;
      await _music.stop().catchError((_) {});
    } else {
      await userInteracted();
    }
  }

  Future<void> setSfx(bool v) async {
    sfxOn = v;
    await _p?.setBool('sfxOn', v);
    if (v) play(Sfx.correct);
  }

  Future<void> setHaptic(bool v) async {
    hapticOn = v;
    await _p?.setBool('hapticOn', v);
  }
}
