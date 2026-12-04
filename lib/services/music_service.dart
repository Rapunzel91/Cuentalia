import 'package:audioplayers/audioplayers.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SoundSettingsService {
  static const _key = 'cuentalia_sound_enabled';
  static const _volumeKey = 'cuentalia_music_volume';
  Future<bool> isSoundEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_key) ?? true;
  }
  Future<void> setSoundEnabled(bool v) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_key, v);
  }
  Future<double> getMusicVolume() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getDouble(_volumeKey) ?? 0.35;
  }
  Future<void> setMusicVolume(double v) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble(_volumeKey, v.clamp(0.0, 1.0));
  }
}

class MusicService {
  // Singleton: una sola música suena a la vez. Antes cada pantalla
  // creaba su propio reproductor y la música del menú seguía sonando
  // encima de la del cuento.
  static final MusicService _instance = MusicService._internal();
  factory MusicService() => _instance;
  MusicService._internal();

  static final AudioPlayer _player = AudioPlayer();
  String? _current;
  double _volume = 0.35;
  bool _ducked = false;

  double get _effectiveVolume => _ducked ? _volume * 0.22 : _volume;

  Future<void> loadVolume() async {
    _volume = await SoundSettingsService().getMusicVolume();
    try { await _player.setVolume(_effectiveVolume); } catch (_) {}
  }

  Future<void> setVolume(double v) async {
    _volume = v.clamp(0.0, 1.0);
    await SoundSettingsService().setMusicVolume(_volume);
    try { await _player.setVolume(_effectiveVolume); } catch (_) {}
  }

  Future<void> setDucked(bool ducked) async {
    if (_ducked == ducked) return;
    _ducked = ducked;
    try { await _player.setVolume(_effectiveVolume); } catch (_) {}
  }

  Future<void> playLoop(String assetPath) async {
    try {
      await loadVolume();
      if (_current == assetPath) {
        final s = _player.state;
        if (s == PlayerState.playing) return;
      }
      await _player.stop();
      await _player.setReleaseMode(ReleaseMode.loop);
      await _player.setVolume(_effectiveVolume);
      await _player.play(AssetSource(assetPath));
      _current = assetPath;
    } catch (_) {}
  }
  Future<void> stop() async {
    try { await _player.stop(); } catch (_) {}
    _current = null;
  }
  Future<void> dispose() async {
    // Singleton: no liberar el reproductor compartido al salir de una pantalla.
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
