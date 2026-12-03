import 'package:flutter/material.dart';
import '../models/narrator.dart';
import '../services/narration_service.dart';
import '../theme/app_theme.dart';

class NarratorsScreen extends StatefulWidget {
  const NarratorsScreen({super.key});
  @override
  State<NarratorsScreen> createState() => _NarratorsScreenState();
}

class _NarratorsScreenState extends State<NarratorsScreen> {
  final _service = NarrationService();
  final _controller = TextEditingController();
  List<Narrator> _narrators = [];
  bool _loading = true;

  @override
  void initState() { super.initState(); _load(); }
  @override
  void dispose() { _controller.dispose(); super.dispose(); }

  Future<void> _load() async {
    final list = await _service.getNarrators();
    if (mounted) setState(() { _narrators = list; _loading = false; });
  }

  Future<void> _add() async {
    final name = _controller.text.trim();
    if (name.isEmpty) return;
    await _service.addNarrator(name);
    _controller.clear();
    await _load();
  }

  Future<void> _delete(Narrator n) async {
    await _service.deleteNarrator(n.id);
    await _load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Narradores')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                const Text('Crea perfiles para Mamá, Papá, Abuela, etc. Cada cuento podrá grabarse con la voz de cada narrador, página por página.',
                    style: TextStyle(color: AppColors.marronSuave)),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _controller,
                        decoration: const InputDecoration(
                          labelText: 'Nombre del narrador',
                          hintText: 'Ej. Mamá',
                          border: OutlineInputBorder(),
                        ),
                        onSubmitted: (_) => _add(),
                      ),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton(onPressed: _add, child: const Text('Agregar')),
                  ],
                ),
                const SizedBox(height: 20),
                if (_narrators.isEmpty)
                  const Text('Aún no hay narradores. Agrega el primero arriba.', style: TextStyle(color: AppColors.marronSuave)),
                ..._narrators.map((n) => Card(
                      child: ListTile(
                        leading: const Icon(Icons.record_voice_over, color: AppColors.dorado),
                        title: Text(n.name),
                        trailing: IconButton(
                          icon: const Icon(Icons.delete_outline),
                          tooltip: 'Eliminar narrador',
                          onPressed: () => _delete(n),
                        ),
                      ),
                    )),
              ],
            ),
    );
  }
}
