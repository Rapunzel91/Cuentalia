import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import '../services/video_cache.dart';
import '../theme/app_theme.dart';

// Video en loop para una página.
// NUNCA muestra la imagen estática mientras carga: eso era el parpadeo
// feo al abrir el cuento o al pasar de hoja (estática un instante y
// luego el video). Mientras el video no está listo se ve solo el
// color papel del libro, y el video ya viene precargado desde la
// pantalla de opciones, así que casi nunca se ve ni eso.
// La imagen estática solo aparece si el video realmente no carga.
class VideoIllustration extends StatefulWidget {
  final String videoAsset;
  final String fallbackAsset;
  final double? height;
  const VideoIllustration({super.key, required this.videoAsset, required this.fallbackAsset, this.height});

  @override
  State<VideoIllustration> createState() => _VideoIllustrationState();
}

class _VideoIllustrationState extends State<VideoIllustration> {
  VideoPlayerController? _controller;
  bool _ready = false;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    final cached = VideoCache.get(widget.videoAsset);
    if (cached != null && cached.value.isInitialized) {
      _controller = cached;
      if (!cached.value.isPlaying) cached.play();
      if (mounted) setState(() => _ready = true);
      return;
    }
    try {
      await VideoCache.preload(widget.videoAsset);
      if (!mounted) return;
      final c = VideoCache.get(widget.videoAsset);
      if (c != null && c.value.isInitialized) {
        _controller = c;
        if (!c.value.isPlaying) c.play();
        setState(() => _ready = true);
      } else {
        setState(() => _failed = true);
      }
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    }
  }

  @override
  void didUpdateWidget(covariant VideoIllustration oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_ready && _controller != null && !_controller!.value.isPlaying) {
      _controller!.play();
    }
  }

  @override
  void dispose() {
    // No liberar el controlador: es compartido y precargado, y
    // liberarlo obligaría a reinicializar (y al parpadeo) al volver.
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_failed) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Image.asset(widget.fallbackAsset, height: widget.height, fit: BoxFit.cover, width: double.infinity),
      );
    }
    if (!_ready || _controller == null) {
      // Sin imagen estática aquí: solo el papel del libro mientras
      // el video termina de arrancar (que con la precarga es casi nada).
      return Container(color: AppColors.papel, height: widget.height, width: double.infinity);
    }
    final c = _controller!;
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: SizedBox(
        height: widget.height,
        width: double.infinity,
        child: FittedBox(fit: BoxFit.cover, child: SizedBox(width: c.value.size.width, height: c.value.size.height, child: VideoPlayer(c))),
      ),
    );
  }
}
