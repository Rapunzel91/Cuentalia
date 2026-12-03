import 'package:flutter/material.dart';
import '../data/stories_data.dart';
import '../services/custom_stories_service.dart';
import '../services/narration_service.dart';
import '../theme/app_theme.dart';
import 'create_story_screen.dart';
import 'narrators_screen.dart';
import 'recording_screen.dart';

class AdultsAreaScreen extends StatefulWidget {
  const AdultsAreaScreen({super.key});
  @override
  State<AdultsAreaScreen> createState() => _AdultsAreaScreenState();
}

class _AdultsAreaScreenState extends State<AdultsAreaScreen> {
  final _customService = CustomStoriesService();
  final _narrationService = NarrationService();
  List<String> _customTitles = [];

  @override
  void initState() { super.initState(); _load(); }

  Future<void> _load() async {
    final custom = await _customService.loadCustomStories();
    if (mounted) setState(() => _customTitles = custom.map((s) => s.title).toList());
  }

  Future<void> _deleteCustomStory(String title) async {
    final custom = await _customService.loadCustomStories();
    final story = custom.firstWhere((s) => s.title == title);
    await _customService.deleteCustomStory(story.id);
    await _load();
    if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Cuento "$title" eliminado.')));
  }

  Future<void> _showRecordings() async {
    // Lista simple de grabaciones guardadas por cuento/página
    final buffer = StringBuffer();
    for (final s in initialStories) {
      for (var i = 0; i < s.pages.length; i++) {
        final path = await _narrationService.getRecordingPath(s.id, i);
        if (path != null) {
          final name = await _narrationService.getNarratorName(s.id, i);
          buffer.writeln('${s.title} · Pág. ${i + 1} · Voz: ${name ?? "Sin nombre"}');
        }
      }
    }
    if (!mounted) return;
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Grabaciones guardadas'),
        content: SingleChildScrollView(child: Text(buffer.toString().isEmpty ? 'Aún no hay grabaciones guardadas.' : buffer.toString())),
        actions: [TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Cerrar'))],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Área de adultos')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text('Solo para adultos. Aquí se administran narradores, grabaciones y cuentos personalizados.', style: TextStyle(color: AppColors.marronSuave)),
          const SizedBox(height: 16),
          Card(child: ListTile(leading: const Icon(Icons.record_voice_over, color: AppColors.dorado), title: const Text('Narradores'), subtitle: const Text('Crear y eliminar perfiles de voz'), trailing: const Icon(Icons.arrow_forward_ios), onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const NarratorsScreen())))),
          Card(child: ListTile(leading: const Icon(Icons.mic, color: AppColors.dorado), title: const Text('Grabar narración'), subtitle: const Text('Grabar voz real por página'), trailing: const Icon(Icons.arrow_forward_ios), onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const RecordingScreen())))),
          Card(child: ListTile(leading: const Icon(Icons.edit_note, color: AppColors.dorado), title: const Text('Crear cuento personalizado'), subtitle: const Text('Plantillas, personajes, escenarios e imágenes propias'), trailing: const Icon(Icons.arrow_forward_ios), onTap: () async { await Navigator.of(context).push(MaterialPageRoute(builder: (_) => const CreateStoryScreen())); _load(); })),
          Card(child: ListTile(leading: const Icon(Icons.audiotrack, color: AppColors.dorado), title: const Text('Ver grabaciones'), subtitle: const Text('Qué páginas ya tienen voz guardada'), trailing: const Icon(Icons.arrow_forward_ios), onTap: _showRecordings)),
          const SizedBox(height: 16),
          const Text('Mis cuentos personalizados', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.marronTexto)),
          const SizedBox(height: 8),
          if (_customTitles.isEmpty)
            const Text('Aún no hay cuentos personalizados.', style: TextStyle(color: AppColors.marronSuave))
          else
            ..._customTitles.map((title) => Card(
                  child: ListTile(
                    title: Text(title),
                    trailing: IconButton(icon: const Icon(Icons.delete_outline), tooltip: 'Eliminar cuento', onPressed: () => _deleteCustomStory(title)),
                  ),
                )),
          const SizedBox(height: 24),
          const Card(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Text(
                'Privacidad y seguridad:\n• Sin chat ni redes sociales.\n• Sin enlaces externos ni compras para el niño.\n• El micrófono solo se usa al grabar.\n• Las grabaciones e imágenes se guardan privadas en este dispositivo.\n• La app funciona sin internet.',
                style: TextStyle(fontSize: 13, color: AppColors.marronSuave),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
