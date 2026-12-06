import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

// Video en loop para una página, con imagen estática como respaldo.
// El video ya viene recortado (sin el primer segundo feo) y se reproduce
// en cuanto aparece la página, no solo al volver a ella.
class VideoIllustration extends StatefulWidget {
  final String videoAsset;
  final String fallbackAsset;
  final double? height;
  const VideoIllustration({super.key, required this.videoAsset, required this.fallbackAsset, this.height});

  @override
  State<VideoIllustration> createState() => _VideoIllustrationState();
}

class _VideoIllustrationState extends State<VideoIllustration> {
  late final VideoPlayerController _controller;
  bool _ready = false;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _controller = VideoPlayerController.asset(widget.videoAsset);
    _init();
  }

  Future<void> _init() async {
    try {
      await _controller.initialize();
      if (!mounted) return;
      await _controller.setLooping(true);
      await _controller.setVolume(0);
      await _controller.seekTo(Duration.zero);
      await _controller.play();
      if (mounted) setState(() => _ready = true);
      // Asegurar reproducción en cuanto aparece la página: si el
      // reproductor se pausó durante la transición de entrada, reanudar.
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        if (!mounted) return;
        if (!_controller.value.isPlaying) {
          try { await _controller.play(); } catch (_) {}
        }
      });
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    }
  }

  @override
  void didUpdateWidget(covariant VideoIllustration oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_ready && !_controller.value.isPlaying) {
      _controller.play();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_failed || !_ready) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Image.asset(widget.fallbackAsset, height: widget.height, fit: BoxFit.cover, width: double.infinity),
      );
    }
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: SizedBox(
        height: widget.height,
        width: double.infinity,
        child: FittedBox(fit: BoxFit.cover, child: SizedBox(width: _controller.value.size.width, height: _controller.value.size.height, child: VideoPlayer(_controller))),
      ),
    );
  }
}
