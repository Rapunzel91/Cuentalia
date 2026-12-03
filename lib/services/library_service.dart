import 'package:shared_preferences/shared_preferences.dart';

// Etapa 5: favoritos y progreso de lectura, guardados localmente (offline).
class LibraryService {
  static const _favoritesKey = 'cuentalia_favorites';
  static const _progressPrefix = 'cuentalia_progress_';
  static const _lastStoryKey = 'cuentalia_last_story';
  static const _lastPageKey = 'cuentalia_last_page';

  Future<Set<String>> getFavorites() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getStringList(_favoritesKey)?.toSet() ?? {};
    } catch (_) {
      return {};
    }
  }

  Future<void> toggleFavorite(String storyId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final favs = prefs.getStringList(_favoritesKey)?.toSet() ?? {};
      if (favs.contains(storyId)) {
        favs.remove(storyId);
      } else {
        favs.add(storyId);
      }
      await prefs.setStringList(_favoritesKey, favs.toList());
    } catch (_) {}
  }

  Future<int> getProgress(String storyId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getInt('$_progressPrefix$storyId') ?? 0;
    } catch (_) {
      return 0;
    }
  }

  Future<void> saveProgress(String storyId, int pageIndex) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt('$_progressPrefix$storyId', pageIndex);
      await prefs.setString(_lastStoryKey, storyId);
      await prefs.setInt(_lastPageKey, pageIndex);
    } catch (_) {}
  }

  Future<String?> getLastStoryId() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getString(_lastStoryKey);
    } catch (_) {
      return null;
    }
  }

  Future<int> getLastPage() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getInt(_lastPageKey) ?? 0;
    } catch (_) {
      return 0;
    }
  }
}
