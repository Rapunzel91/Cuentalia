// Modelos de datos de Cuentalia
class StoryPage {
  final String text;
  final String illustrationKey;
  final String sceneEmoji;
  final String? customImagePath; // imagen importada por el adulto, Etapa 6
  final String? assetImagePath; // ilustración incluida en la app (assets)
  const StoryPage({required this.text, required this.illustrationKey, required this.sceneEmoji, this.customImagePath, this.assetImagePath});

  StoryPage copyWith({String? text, String? illustrationKey, String? sceneEmoji, String? customImagePath, String? assetImagePath}) {
    return StoryPage(
      text: text ?? this.text,
      illustrationKey: illustrationKey ?? this.illustrationKey,
      sceneEmoji: sceneEmoji ?? this.sceneEmoji,
      customImagePath: customImagePath ?? this.customImagePath,
      assetImagePath: assetImagePath ?? this.assetImagePath,
    );
  }

  Map<String, dynamic> toJson() => {'text': text, 'illustrationKey': illustrationKey, 'sceneEmoji': sceneEmoji, 'customImagePath': customImagePath, 'assetImagePath': assetImagePath};
  factory StoryPage.fromJson(Map<String, dynamic> j) => StoryPage(
        text: j['text'] as String? ?? '',
        illustrationKey: j['illustrationKey'] as String? ?? 'bosque',
        sceneEmoji: j['sceneEmoji'] as String? ?? '🌳',
        customImagePath: j['customImagePath'] as String?,
        assetImagePath: j['assetImagePath'] as String?,
      );
}

class Story {
  final String id;
  final String title;
  final String description;
  final String category;
  final int ageMin;
  final int ageMax;
  final int durationMinutes;
  final List<StoryPage> pages;
  final ColorSeed colorSeed;
  final String? highlightLetter;
  final bool isCustom;
  final String? coverAssetPath;
  const Story({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.ageMin,
    required this.ageMax,
    required this.durationMinutes,
    required this.pages,
    required this.colorSeed,
    this.highlightLetter,
    this.isCustom = false,
    this.coverAssetPath,
  });
  int get pageCount => pages.length;

  Map<String, dynamic> toJson() => {
        'id': id, 'title': title, 'description': description, 'category': category,
        'ageMin': ageMin, 'ageMax': ageMax, 'durationMinutes': durationMinutes,
        'pages': pages.map((p) => p.toJson()).toList(),
        'colorSeed': colorSeed.index, 'highlightLetter': highlightLetter, 'isCustom': isCustom, 'coverAssetPath': coverAssetPath,
      };
  factory Story.fromJson(Map<String, dynamic> j) => Story(
        id: j['id'] as String,
        title: j['title'] as String? ?? 'Sin título',
        description: j['description'] as String? ?? '',
        category: j['category'] as String? ?? 'Personalizado',
        ageMin: j['ageMin'] as int? ?? 3,
        ageMax: j['ageMax'] as int? ?? 7,
        durationMinutes: j['durationMinutes'] as int? ?? 5,
        pages: (j['pages'] as List<dynamic>? ?? []).map((e) => StoryPage.fromJson(e as Map<String, dynamic>)).toList(),
        colorSeed: ColorSeed.values[j['colorSeed'] as int? ?? 0],
        highlightLetter: j['highlightLetter'] as String?,
        isCustom: j['isCustom'] as bool? ?? true,
        coverAssetPath: j['coverAssetPath'] as String?,
      );
}

enum ColorSeed { conejo, mariposas, globos, zorrito, tortuga }
