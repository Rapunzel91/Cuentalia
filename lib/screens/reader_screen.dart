import 'dart:math' as math;
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/story.dart';
import '../services/ambient_sound_service.dart';
import '../services/library_service.dart';
import '../services/music_service.dart';
import '../services/narration_service.dart';
import '../services/video_cache.dart';
import '../theme/app_theme.dart';
import '../widgets/highlighted_text.dart';
import '../widgets/story_illustration.dart';

class ReaderScreen extends StatefulWidget {
  final Story story;
  final int initialPage;
  final bool soloMode;
  final String? selectedNarratorId;
  const ReaderScreen({super.key, required this.story, this.initialPage = 0, this.soloMode = false, this.selectedNarratorId});
  @override
  State<ReaderScreen> createState() => _ReaderScreenState();
}

class _ReaderScreenState extends State<ReaderScreen> with SingleTickerProviderStateMixin {
  late int _pageIndex;
  final _service = NarrationService();
  final _library = LibraryService();
  final _ambient = AmbientSoundService();
  final _music = MusicService();
  final _soundSettings = SoundSettingsService();
  String _ambientSound = 'off'; // off, birds, rain, wind
  final _player = AudioPlayer();
  final _flipPlayer = AudioPlayer();
  bool _isPlaying = false;
  bool _autoAdvance = true;
  String? _currentPath;
  String? _narratorName;
  double _musicVolume = 0.35;

  // Animación de pasar hoja
  late final AnimationController _flip;
  bool _isFlipping = false;
  int _fromPage = 0;
  int _toPage = 0;
  int _direction = 1; // 1 adelante, -1 atrás

  @override
  void initState() {
    super.initState();
    // Precargar los videos de la ardilla al abrir el lector también,
    // por si se entró directo sin pasar por opciones.
    if (widget.story.id == 'ardilla-semilla-magica') {
      VideoCache.preloadAll([
        'assets/animations/ardilla_page1.mp4',
        'assets/animations/ardilla_page2.mp4',
        'assets/animations/ardilla_page3.mp4',
        'assets/animations/ardilla_page4.mp4',
        'assets/animations/ardilla_page5.mp4',
        'assets/animations/ardilla_page6.mp4',
      ]);
    }
    _pageIndex = widget.initialPage.clamp(0, widget.story.pages.length - 1);
    _flip = AnimationController(vsync: this, duration: const Duration(milliseconds: 1100));
    _flip.addStatusListener((s) {
      if (s == AnimationStatus.completed && mounted) {
        setState(() {
          _pageIndex = _toPage;
          _isFlipping = false;
        });
        _library.saveProgress(widget.story.id, _pageIndex);
        _loadNarrationForCurrentPage();
      }
    });
    SystemChrome.setPreferredOrientations([DeviceOrientation.landscapeLeft, DeviceOrientation.landscapeRight]);
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    _player.onPlayerComplete.listen((_) {
      if (mounted) setState(() => _isPlaying = false);
      if (_autoAdvance) _next();
    });
    _library.saveProgress(widget.story.id, _pageIndex);
    _loadVolume();
    _startMusic();
    if (!widget.soloMode) _loadNarrationForCurrentPage();
  }

  Future<void> _loadVolume() async {
    final v = await _soundSettings.getMusicVolume();
    if (mounted) setState(() => _musicVolume = v);
  }

  Future<void> _startMusic() async {
    final enabled = await _soundSettings.isSoundEnabled();
    if (enabled) await _music.playLoop(_music.musicForStory(widget.story.id));
  }

  Future<void> _showVolumeDialog() async {
    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Volumen de la música'),
        content: StatefulBuilder(
          builder: (ctx, setLocal) => Column(mainAxisSize: MainAxisSize.min, children: [
            Slider(
              value: _musicVolume,
              min: 0, max: 1, divisions: 20,
              label: '${(_musicVolume * 100).round()}%',
              onChanged: (v) async {
                setLocal(() => _musicVolume = v);
                setState(() => _musicVolume = v);
                await _music.setVolume(v);
              },
            ),
            const Text('Cuando suena la voz grabada, la música baja sola para que se escuche clara.', style: TextStyle(fontSize: 13, color: AppColors.marronSuave)),
          ]),
        ),
        actions: [TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('Listo'))],
      ),
    );
  }

  @override
  void dispose() {
    _flip.dispose();
    _player.dispose();
    _flipPlayer.dispose();
    _ambient.dispose();
    _music.playLoop('music/menu.wav');
    SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp, DeviceOrientation.landscapeLeft, DeviceOrientation.landscapeRight]);
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    super.dispose();
  }

  int get _totalPages => widget.story.pages.length;
  int get _currentPage => _pageIndex + 1;

  Future<void> _loadNarrationForCurrentPage() async {
    if (widget.soloMode) { await _music.setDucked(false); return; }
    await _player.stop();
    final path = await _service.getRecordingPath(widget.story.id, _pageIndex, narratorId: widget.selectedNarratorId);
    final name = path != null ? await _service.getNarratorName(widget.story.id, _pageIndex, narratorId: widget.selectedNarratorId) : null;
    if (mounted) setState(() { _currentPath = path; _narratorName = name; _isPlaying = false; });
    if (path != null) {
      await _music.setDucked(true);
      await _player.play(DeviceFileSource(path));
      if (mounted) setState(() => _isPlaying = true);
    } else {
      await _music.setDucked(false);
    }
  }

  Future<void> _togglePlay() async {
    if (_currentPath == null) return;
    if (_isPlaying) {
      await _player.pause();
      await _music.setDucked(false);
      setState(() => _isPlaying = false);
    } else {
      final state = _player.state;
      await _music.setDucked(true);
      if (state == PlayerState.paused) {
        await _player.resume();
      } else {
        await _player.play(DeviceFileSource(_currentPath!));
      }
      setState(() => _isPlaying = true);
    }
  }

  Future<void> _repeat() async {
    if (_currentPath == null) return;
    await _player.stop();
    await _music.setDucked(true);
    await _player.play(DeviceFileSource(_currentPath!));
    setState(() => _isPlaying = true);
  }

  void _next() {
    if (_isFlipping) return;
    if (_pageIndex + 1 < widget.story.pages.length) {
      _fromPage = _pageIndex;
      _toPage = _pageIndex + 1;
      _direction = 1;
      setState(() => _isFlipping = true);
      _flipPlayer.play(AssetSource('sounds/page_turn.wav'), volume: 0.6);
      _flip.forward(from: 0);
    }
  }

  void _prev() {
    if (_isFlipping) return;
    if (_pageIndex > 0) {
      _fromPage = _pageIndex;
      _toPage = _pageIndex - 1;
      _direction = -1;
      setState(() => _isFlipping = true);
      _flipPlayer.play(AssetSource('sounds/page_turn.wav'), volume: 0.6);
      _flip.forward(from: 0);
    }
  }

  Widget _spread(StoryPage page, int displayIndex) {
    return Row(children: [
      Expanded(
        child: Container(
          decoration: const BoxDecoration(
            image: DecorationImage(
              image: AssetImage('assets/images/text_background.jpg'),
              fit: BoxFit.cover,
            ),
          ),
          child: Container(
            color: AppColors.papel.withOpacity(0.22),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Expanded(
                  child: SingleChildScrollView(
                    child: HighlightedText(
                      text: page.text,
                      targetLetter: widget.story.highlightLetter,
                      style: const TextStyle(fontFamily: 'Baloo2', fontWeight: FontWeight.w700, fontSize: 22, height: 1.5, color: AppColors.marronTexto),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Row(children: [
                  Text('Página ${displayIndex + 1}', style: const TextStyle(fontSize: 12, color: AppColors.marronSuave)),
                  if (_narratorName != null) ...[
                    const SizedBox(width: 8),
                    Text('Voz: $_narratorName', style: const TextStyle(fontSize: 12, color: AppColors.marronSuave)),
                  ],
                ]),
              ]),
            ),
          ),
        ),
      ),
      Container(width: 2, color: AppColors.marronSuave.withOpacity(0.25)),
      Expanded(
        child: ClipRRect(
          borderRadius: const BorderRadius.horizontal(right: Radius.circular(20)),
          child: StoryIllustration(story: widget.story, page: page),
        ),
      ),
    ]);
  }

  Widget _buildFlip() {
    return AnimatedBuilder(
      animation: _flip,
      builder: (context, _) {
        final t = Curves.easeInOutCubic.transform(_flip.value);
        final StoryPage page;
        final double angleY;
        final int displayIndex;
        if (t < 0.5) {
          page = widget.story.pages[_fromPage];
          displayIndex = _fromPage;
          angleY = _direction * (t * 2) * (math.pi / 2);
        } else {
          page = widget.story.pages[_toPage];
          displayIndex = _toPage;
          angleY = _direction * (1 - (t - 0.5) * 2) * (math.pi / 2) * -1;
        }
        // Movimiento orgánico de papel: leve balanceo y flexión vertical
        final bend = math.sin(math.pi * t);
        final angleZ = _direction * 0.02 * bend;
        final scaleY = 1 - 0.025 * bend;
        final matrix = Matrix4.identity()
          ..setEntry(3, 2, 0.0015)
          ..rotateY(angleY)
          ..rotateZ(angleZ)
          ..scale(1.0, scaleY, 1.0);
        final shadowOpacity = 0.22 * bend;
        return Stack(fit: StackFit.expand, children: [
          Transform(
            alignment: Alignment.center,
            transform: matrix,
            child: Container(
              decoration: BoxDecoration(
                color: AppColors.papel,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [BoxShadow(color: Colors.black.withOpacity(shadowOpacity), blurRadius: 18, offset: const Offset(0, 5))],
              ),
              child: _spread(page, displayIndex),
            ),
          ),
        ]);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final page = widget.story.pages[_pageIndex];
    final progress = _currentPage / _totalPages;

    return Scaffold(
      backgroundColor: AppColors.crema,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              child: Row(children: [
                IconButton(icon: const Icon(Icons.close, color: AppColors.marronTexto), tooltip: 'Salir del cuento', onPressed: () => Navigator.of(context).pop()),
                Expanded(child: Text(widget.story.title, textAlign: TextAlign.center, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.marronTexto))),
                Text('Pág. $_currentPage de $_totalPages', style: const TextStyle(color: AppColors.marronSuave)),
              ]),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                child: GestureDetector(
                  onHorizontalDragEnd: (details) {
                    final v = details.primaryVelocity ?? 0;
                    if (v < -200) { _next(); } else if (v > 200) { _prev(); }
                  },
                  child: Container(
                    decoration: BoxDecoration(color: AppColors.papel, borderRadius: BorderRadius.circular(20), boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 10, offset: Offset(0, 4))]),
                    child: _isFlipping ? _buildFlip() : _spread(page, _pageIndex),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(children: [
                IconButton(iconSize: 36, icon: const Icon(Icons.arrow_back_ios, color: AppColors.marronTexto), tooltip: 'Página anterior', onPressed: _pageIndex > 0 ? _prev : null),
                IconButton(iconSize: 36, icon: Icon(_isPlaying ? Icons.pause_circle : Icons.play_circle, color: AppColors.marronTexto), tooltip: _isPlaying ? 'Pausar narración' : 'Reproducir narración', onPressed: _currentPath != null ? _togglePlay : null),
                IconButton(iconSize: 32, icon: const Icon(Icons.replay, color: AppColors.marronTexto), tooltip: 'Repetir narración', onPressed: _currentPath != null ? _repeat : null),
                IconButton(iconSize: 28, icon: const Icon(Icons.volume_up, color: AppColors.marronTexto), tooltip: 'Volumen de la música', onPressed: _showVolumeDialog),
                Expanded(
                  child: Column(children: [
                    ClipRRect(borderRadius: BorderRadius.circular(8), child: LinearProgressIndicator(value: progress, minHeight: 8, backgroundColor: AppColors.amarilloMantequilla, valueColor: const AlwaysStoppedAnimation(AppColors.dorado))),
                    const SizedBox(height: 4),
                    Text(_currentPath == null ? 'Sin narración grabada en esta página' : 'Narración con voz familiar', style: const TextStyle(fontSize: 11, color: AppColors.marronSuave)),
                  ]),
                ),
                DropdownButton<String>(
                  value: _ambientSound,
                  underline: const SizedBox(),
                  items: const [
                    DropdownMenuItem(value: 'off', child: Text('Sin sonido', style: TextStyle(fontSize: 12))),
                    DropdownMenuItem(value: 'birds', child: Text('Pajaritos', style: TextStyle(fontSize: 12))),
                    DropdownMenuItem(value: 'rain', child: Text('Lluvia', style: TextStyle(fontSize: 12))),
                    DropdownMenuItem(value: 'wind', child: Text('Viento', style: TextStyle(fontSize: 12))),
                  ],
                  onChanged: (v) async {
                    if (v == null) return;
                    setState(() => _ambientSound = v);
                    if (v == 'off') { await _ambient.stop(); } else { await _ambient.play('sounds/$v.wav'); }
                  },
                ),
                Row(children: [
                  const Text('Auto', style: TextStyle(fontSize: 12, color: AppColors.marronSuave)),
                  Switch(value: _autoAdvance, onChanged: (v) => setState(() => _autoAdvance = v)),
                ]),
                IconButton(iconSize: 36, icon: const Icon(Icons.arrow_forward_ios, color: AppColors.marronTexto), tooltip: 'Página siguiente', onPressed: _pageIndex + 1 < widget.story.pages.length ? _next : null),
              ]),
            ),
          ],
        ),
      ),
    );
  }
}
