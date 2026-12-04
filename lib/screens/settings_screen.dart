import 'package:flutter/material.dart';
import '../services/music_service.dart';
import '../theme/app_theme.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});
  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _sound = SoundSettingsService();
  final _music = MusicService();
  bool _enabled = true;
  bool _loading = true;

  @override
  void initState() { super.initState(); _load(); }

  Future<void> _load() async {
    final v = await _sound.isSoundEnabled();
    if (mounted) setState(() { _enabled = v; _loading = false; });
  }

  Future<void> _toggle(bool v) async {
    await _sound.setSoundEnabled(v);
    setState(() => _enabled = v);
    if (v) { await _music.playLoop('music/menu.wav'); } else { await _music.stop(); }
  }

  @override
  void dispose() { _music.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Ajustes')),
      body: _loading ? const Center(child: CircularProgressIndicator()) : ListView(padding: const EdgeInsets.all(20), children: [
        Card(child: SwitchListTile(title: const Text('Sonido y música'), subtitle: const Text('Activa o desactiva la melodía suave del menú y la música de fondo de cada cuento.'), value: _enabled, onChanged: _toggle)),
        const SizedBox(height: 16),
        const Text('Cada cuento tiene su propia melodía suave de unos 30 segundos que se repite en loop, distinta en cada cuento.', style: TextStyle(color: AppColors.marronSuave)),
        const SizedBox(height: 12),
        const Text('La música es suave, clásica y pensada para no distraer la lectura ni competir con la voz familiar.', style: TextStyle(color: AppColors.marronSuave)),
      ]),
    );
  }
}
