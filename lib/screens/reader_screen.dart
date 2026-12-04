import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/story.dart';
import '../services/ambient_sound_service.dart';
import '../services/library_service.dart';
import '../services/music_service.dart';
import '../services/narration_service.dart';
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

class _ReaderScreenState extends State<ReaderScreen> {
  late int _pageIndex;
  final _service = NarrationService();
  final _library = LibraryService();
  final _ambient = AmbientSoundService();
  final _music = MusicService();
  final _soundSettings = SoundSettingsService();
  String _ambientSound = 'off'; // off, birds, rain, wind
  final _player = AudioPlayer();
  bool _isPlaying = false;
  bool _autoAdvance = true;
  String? _currentPath;
  String? _narratorName;

  @override
  void initState() {
    super.initState();
    _pageIndex = widget.initialPage.clamp(0, widget.story.pages.length - 1);
    SystemChrome.setPreferredOrientations([DeviceOrientation.landscapeLeft, DeviceOrientation.landscapeRight]);
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    _player.onPlayerComplete.listen((_) {
      if (mounted) setState(() => _isPlaying = false);
      if (_autoAdvance) _next();
    });
    _library.saveProgress(widget.story.id, _pageIndex);
    _startMusic();
    if (!widget.soloMode) _loadNarrationForCurrentPage();
  }

  Future<void> _startMusic() async {
    final enabled = await _soundSettings.isSoundEnabled();
    if (enabled) await _music.playLoop(_music.musicForStory(widget.story.id));
  }

  @override
  void dispose() {
    _player.dispose();
    _ambient.dispose();
    _music.dispose();
    SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp, DeviceOrientation.landscapeLeft, DeviceOrientation.landscapeRight]);
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    super.dispose();
  }

  int get _totalSpreads => (widget.story.pages.length / 2).ceil();
  int get _currentSpread => (_pageIndex ~/ 2) + 1;

  Future<void> _loadNarrationForCurrentPage() async {
    if (widget.soloMode) return;
    await _player.stop();
    final path = await _service.getRecordingPath(widget.story.id, _pageIndex, narratorId: widget.selectedNarratorId);
    final name = path != null ? await _service.getNarratorName(widget.story.id, _pageIndex, narratorId: widget.selectedNarratorId) : null;
    if (mounted) setState(() { _currentPath = path; _narratorName = name; _isPlaying = false; });
    if (path != null) {
      await _player.play(DeviceFileSource(path));
      if (mounted) setState(() => _isPlaying = true);
    }
  }

  Future<void> _togglePlay() async {
    if (_currentPath == null) return;
    if (_isPlaying) {
      await _player.pause();
      setState(() => _isPlaying = false);
    } else {
      // Si terminó, reproducir desde el inicio; si estaba pausado, reanudar
      final state = _player.state;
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
    await _player.play(DeviceFileSource(_currentPath!));
    setState(() => _isPlaying = true);
  }

  void _next() {
    if (_pageIndex + 2 < widget.story.pages.length) {
      setState(() => _pageIndex += 2);
      _library.saveProgress(widget.story.id, _pageIndex);
      _loadNarrationForCurrentPage();
    } else if (_pageIndex + 1 < widget.story.pages.length) {
      setState(() => _pageIndex += 1);
      _library.saveProgress(widget.story.id, _pageIndex);
      _loadNarrationForCurrentPage();
    }
  }

  void _prev() {
    if (_pageIndex - 2 >= 0) {
      setState(() => _pageIndex -= 2);
      _library.saveProgress(widget.story.id, _pageIndex);
      _loadNarrationForCurrentPage();
    } else if (_pageIndex > 0) {
      setState(() => _pageIndex = 0);
      _library.saveProgress(widget.story.id, _pageIndex);
      _loadNarrationForCurrentPage();
    }
  }

  @override
  Widget build(BuildContext context) {
    final leftPage = widget.story.pages[_pageIndex];
    final hasRight = _pageIndex + 1 < widget.story.pages.length;
    final rightPage = hasRight ? widget.story.pages[_pageIndex + 1] : null;
    final progress = _currentSpread / _totalSpreads;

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
                Text('Pág. $_currentSpread de $_totalSpreads', style: const TextStyle(color: AppColors.marronSuave)),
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
                  child: Row(children: [
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          HighlightedText(text: leftPage.text, targetLetter: widget.story.highlightLetter, style: const TextStyle(fontSize: 20, height: 1.5, color: AppColors.marronTexto)),
                          const Spacer(),
                          Row(children: [
                            Text('Página ${_pageIndex + 1}', style: const TextStyle(fontSize: 12, color: AppColors.marronSuave)),
                            if (_narratorName != null) ...[
                              const SizedBox(width: 8),
                              Text('Voz: $_narratorName', style: const TextStyle(fontSize: 12, color: AppColors.marronSuave)),
                            ],
                          ]),
                        ]),
                      ),
                    ),
                    Container(width: 2, color: AppColors.marronSuave.withOpacity(0.25)),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: rightPage != null ? StoryIllustration(story: widget.story, page: rightPage) : const Center(child: Text('Fin del cuento', style: TextStyle(fontSize: 18, color: AppColors.marronSuave))),
                      ),
                    ),
                  ]),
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
                IconButton(iconSize: 36, icon: const Icon(Icons.arrow_forward_ios, color: AppColors.marronTexto), tooltip: 'Página siguiente', onPressed: hasRight ? _next : null),
              ]),
            ),
          ],
        ),
      ),
    );
  }
}
