import 'package:shared_preferences/shared_preferences.dart';

class FavoritesStorage {
  static const _key = 'favorite_meal_ids';

  Future<Set<String>> loadIds() async {
    final prefs = await SharedPreferences.getInstance();
    return (prefs.getStringList(_key) ?? []).toSet();
  }

  Future<void> saveIds(Set<String> ids) async {
    final prefs = await SharedPreferences.getInstance();
    final success = await prefs.setStringList(_key, ids.toList());
    if (!success) throw Exception('Could not save favorites.');
  }
}
