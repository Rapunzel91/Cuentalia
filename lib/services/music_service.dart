import 'package:audioplayers/audioplayers.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SoundSettingsService {
  static const _key = 'cuentalia_sound_enabled';
  Future<bool> isSoundEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_key) ?? true;
  }
  Future<void> setSoundEnabled(bool v) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_key, v);
  }
}

class MusicService {
  final AudioPlayer _player = AudioPlayer();
  String? _current;
  Future<void> playLoop(String assetPath) async {
    try {
      if (_current == assetPath) {
        final s = _player.state;
        if (s == PlayerState.playing) return;
      }
      await _player.stop();
      await _player.setReleaseMode(ReleaseMode.loop);
      await _player.setVolume(0.35);
      await _player.play(AssetSource(assetPath));
      _current = assetPath;
    } catch (_) {}
  }
  Future<void> stop() async {
    try { await _player.stop(); } catch (_) {}
    _current = null;
  }
  Future<void> dispose() async {
    try { await _player.dispose(); } catch (_) {}
  }
  String musicForStory(String storyId) {
    switch (storyId) {
      case 'ardilla-semilla-magica': return 'music/ardilla.wav';
      case 'conejito': return 'music/conejito.wav';
      case 'ana': return 'music/ana.wav';
      case 'osito': return 'music/osito.wav';
      case 'zorrito': return 'music/zorrito.wav';
      case 'tortuga': return 'music/tortuga.wav';
      default: return 'music/menu.wav';
    }
  }
}
