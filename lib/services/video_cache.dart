import 'package:video_player/video_player.dart';

// Caché de videos: un solo controlador por video, ya inicializado y
// reproduciéndose en loop, que se reutiliza en cada página.
// Así al abrir el cuento o al pasar de hoja no hay que volver a
// inicializar el video, y no aparece la imagen estática ni un instante.
class VideoCache {
  static final Map<String, VideoPlayerController> _controllers = {};
  static final Map<String, Future<void>> _initializing = {};

  static VideoPlayerController? get(String asset) => _controllers[asset];

  static bool isReady(String asset) {
    final c = _controllers[asset];
    return c != null && c.value.isInitialized;
  }

  static Future<void> preload(String asset) {
    final existing = _controllers[asset];
    if (existing != null && existing.value.isInitialized) {
      existing.play();
      return Future.value();
    }
    if (_initializing.containsKey(asset)) return _initializing[asset]!;
    final controller = VideoPlayerController.asset(asset);
    _controllers[asset] = controller;
    final fut = controller.initialize().then((_) async {
      await controller.setLooping(true);
      await controller.setVolume(0);
      await controller.seekTo(Duration.zero);
      await controller.play();
    }).catchError((_) {});
    _initializing[asset] = fut;
    return fut;
  }

  static Future<void> preloadAll(List<String> assets) async {
    for (final a in assets) {
      // Precargar sin bloquear: cada uno en su turno.
      await preload(a);
    }
  }
}
