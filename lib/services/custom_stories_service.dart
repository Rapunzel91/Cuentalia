import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/story.dart';

class CustomStoriesService {
  static const _key = 'cuentalia_custom_stories';

  Future<List<Story>> loadCustomStories() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_key);
      if (raw == null || raw.isEmpty) return [];
      final list = jsonDecode(raw) as List<dynamic>;
      return list.map((e) => Story.fromJson(e as Map<String, dynamic>)).toList();
    } catch (_) { return []; }
  }

  Future<void> saveCustomStory(Story story) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final stories = await loadCustomStories();
      final idx = stories.indexWhere((s) => s.id == story.id);
      if (idx >= 0) { stories[idx] = story; } else { stories.add(story); }
      await prefs.setString(_key, jsonEncode(stories.map((s) => s.toJson()).toList()));
    } catch (_) {}
  }

  Future<void> deleteCustomStory(String id) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final stories = await loadCustomStories();
      stories.removeWhere((s) => s.id == id);
      await prefs.setString(_key, jsonEncode(stories.map((s) => s.toJson()).toList()));
    } catch (_) {}
  }
}
