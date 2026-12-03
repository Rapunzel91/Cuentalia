import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import '../data/templates_data.dart';
import '../models/story.dart';
import '../services/custom_stories_service.dart';
import '../theme/app_theme.dart';
import 'reader_screen.dart';

class CreateStoryScreen extends StatefulWidget {
  final Story? existing;
  const CreateStoryScreen({super.key, this.existing});
  @override
  State<CreateStoryScreen> createState() => _CreateStoryScreenState();
}

class _CreateStoryScreenState extends State<CreateStoryScreen> {
  final _service = CustomStoriesService();
  final _picker = ImagePicker();
  final _titleController = TextEditingController();
  StoryTemplate _template = storyTemplates.first;
  Map<String, String> _character = characters.first;
  Map<String, String> _scene = scenes.first;
  List<TextEditingController> _pageControllers = [];
  List<String?> _pageImages = [];

  @override
  void initState() {
    super.initState();
    if (widget.existing != null) {
      final s = widget.existing!;
      _titleController.text = s.title;
      _pageControllers = s.pages.map((p) => TextEditingController(text: p.text)).toList();
      _pageImages = s.pages.map((p) => p.customImagePath).toList();
      // personaje/escena se guardan en el emoji de la primera página si coincide
      if (s.pages.isNotEmpty) {
        final e = s.pages.first.sceneEmoji;
        for (final c in characters) { if (c['emoji'] == e) _character = c; }
        for (final sc in scenes) { if (sc['emoji'] == e) _scene = sc; }
      }
    } else {
      _applyTemplate(_template);
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    for (final c in _pageControllers) { c.dispose(); }
    super.dispose();
  }

  void _applyTemplate(StoryTemplate t) {
    for (final c in _pageControllers) { c.dispose(); }
    setState(() {
      _template = t;
      _pageControllers = t.initialPages.map((txt) => TextEditingController(text: txt)).toList();
      _pageImages = List.filled(t.initialPages.length, null);
      if (_titleController.text.isEmpty) _titleController.text = 'Mi cuento de ${t.name.toLowerCase()}';
    });
  }

  void _addPage() {
    setState(() {
      _pageControllers.add(TextEditingController(text: 'Escribe aquí el texto de la nueva página.'));
      _pageImages.add(null);
    });
  }

  void _deletePage(int i) {
    if (_pageControllers.length <= 1) return;
    setState(() {
      _pageControllers[i].dispose();
      _pageControllers.removeAt(i);
      _pageImages.removeAt(i);
    });
  }

  Future<void> _pickImage(int i) async {
    final picked = await _picker.pickImage(source: ImageSource.gallery, imageQuality: 85);
    if (picked == null) return;
    final base = await getApplicationDocumentsDirectory();
    final dir = Directory('${base.path}/custom_images');
    if (!await dir.exists()) await dir.create(recursive: true);
    final destPath = '${dir.path}/${DateTime.now().millisecondsSinceEpoch}_p$i.jpg';
    await File(picked.path).copy(destPath);
    setState(() => _pageImages[i] = destPath);
  }

  Story _buildStory() {
    final pages = List.generate(_pageControllers.length, (i) {
      return StoryPage(
        text: _pageControllers[i].text.trim().isEmpty ? 'Página ${i + 1}' : _pageControllers[i].text.trim(),
        illustrationKey: _scene['name'] ?? 'bosque',
        sceneEmoji: _scene['emoji'] ?? '🌳',
        customImagePath: _pageImages[i],
      );
    });
    return Story(
      id: widget.existing?.id ?? 'custom_${DateTime.now().millisecondsSinceEpoch}',
      title: _titleController.text.trim().isEmpty ? 'Mi cuento' : _titleController.text.trim(),
      description: 'Cuento personalizado con ${_character['name']} en ${_scene['name']}.',
      category: 'Personalizado',
      ageMin: 3, ageMax: 7, durationMinutes: 5,
      pages: pages,
      colorSeed: ColorSeed.conejo,
      isCustom: true,
    );
  }

  Future<void> _save() async {
    final story = _buildStory();
    await _service.saveCustomStory(story);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Cuento guardado en Mis cuentos.')));
    Navigator.of(context).pop(true);
  }

  Future<void> _preview() async {
    final story = _buildStory();
    await Navigator.of(context).push(MaterialPageRoute(builder: (_) => ReaderScreen(story: story)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.existing == null ? 'Crear cuento' : 'Editar cuento')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text('Paso 1: elige una plantilla', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.marronTexto)),
          const SizedBox(height: 8),
          DropdownButtonFormField<StoryTemplate>(
            value: _template,
            decoration: const InputDecoration(labelText: 'Plantilla', border: OutlineInputBorder()),
            items: storyTemplates.map((t) => DropdownMenuItem(value: t, child: Text(t.name))).toList(),
            onChanged: (v) { if (v != null) _applyTemplate(v); },
          ),
          const SizedBox(height: 16),
          const Text('Paso 2: elige personaje', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.marronTexto)),
          const SizedBox(height: 8),
          Wrap(spacing: 8, runSpacing: 8, children: characters.map((c) {
            final selected = c['emoji'] == _character['emoji'];
            return ChoiceChip(label: Text('${c['emoji']} ${c['name']}'), selected: selected, selectedColor: AppColors.amarilloMantequilla, onSelected: (_) => setState(() => _character = c));
          }).toList()),
          const SizedBox(height: 16),
          const Text('Paso 3: elige escenario', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.marronTexto)),
          const SizedBox(height: 8),
          Wrap(spacing: 8, runSpacing: 8, children: scenes.map((s) {
            final selected = s['emoji'] == _scene['emoji'];
            return ChoiceChip(label: Text('${s['emoji']} ${s['name']}'), selected: selected, selectedColor: AppColors.verdeMenta, onSelected: (_) => setState(() => _scene = s));
          }).toList()),
          const SizedBox(height: 16),
          const Text('Paso 4: título y páginas', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.marronTexto)),
          const SizedBox(height: 8),
          TextField(controller: _titleController, decoration: const InputDecoration(labelText: 'Título del cuento', border: OutlineInputBorder())),
          const SizedBox(height: 16),
          ...List.generate(_pageControllers.length, (i) => Card(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Row(children: [
                      Text('Página ${i + 1}', style: const TextStyle(fontWeight: FontWeight.bold)),
                      const Spacer(),
                      IconButton(icon: const Icon(Icons.image_outlined), tooltip: 'Importar imagen', onPressed: () => _pickImage(i)),
                      IconButton(icon: const Icon(Icons.delete_outline), tooltip: 'Eliminar página', onPressed: _pageControllers.length > 1 ? () => _deletePage(i) : null),
                    ]),
                    if (_pageImages[i] != null) ...[
                      const SizedBox(height: 8),
                      ClipRRect(borderRadius: BorderRadius.circular(12), child: Image.file(File(_pageImages[i]!), height: 120, width: double.infinity, fit: BoxFit.cover)),
                      const SizedBox(height: 8),
                    ],
                    TextField(controller: _pageControllers[i], maxLines: 3, decoration: const InputDecoration(labelText: 'Texto de la página', border: OutlineInputBorder())),
                  ]),
                ),
              )),
          const SizedBox(height: 8),
          OutlinedButton.icon(icon: const Icon(Icons.add), label: const Text('Agregar página'), onPressed: _addPage),
          const SizedBox(height: 20),
          Row(children: [
            Expanded(child: OutlinedButton.icon(icon: const Icon(Icons.visibility), label: const Text('Previsualizar'), onPressed: _preview)),
            const SizedBox(width: 12),
            Expanded(child: ElevatedButton.icon(icon: const Icon(Icons.save), label: const Text('Guardar'), onPressed: _save)),
          ]),
          const SizedBox(height: 12),
          const Text('Consejo: después de guardar, puedes grabar la narración página por página en “Grabar narración”.', style: TextStyle(fontSize: 13, color: AppColors.marronSuave)),
        ],
      ),
    );
  }
}
