import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

// Video en loop para una página, con imagen estática como respaldo.
// Si el video no carga, se muestra la imagen de la página.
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
    _controller.initialize().then((_) {
      if (!mounted) return;
      setState(() => _ready = true);
      _controller.setLooping(true);
      _controller.setVolume(0);
      _controller.play();
    }).catchError((_) {
      if (mounted) setState(() => _failed = true);
    });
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
