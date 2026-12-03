import 'package:audioplayers/audioplayers.dart';

// Sonidos ambientales opcionales - Etapa 7
// Volumen independiente, activable/desactivable, sin competir con la narración.
class AmbientSoundService {
  final AudioPlayer _player = AudioPlayer();
  String? _current;

  Future<void> play(String assetPath) async {
    if (_current == assetPath) return;
    _current = assetPath;
    await _player.stop();
    await _player.setReleaseMode(ReleaseMode.loop);
    await _player.setVolume(0.25);
    await _player.play(AssetSource(assetPath));
  }

  Future<void> stop() async {
    _current = null;
    await _player.stop();
  }

  Future<void> dispose() async {
    await _player.dispose();
  }
}
