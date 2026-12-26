import 'package:shared_preferences/shared_preferences.dart';

class WatchlistStore {
  static const _key = 'lenflix_watchlist_v1';

  Future<Set<String>> load() async {
    final prefs = await SharedPreferences.getInstance();
    return (prefs.getStringList(_key) ?? <String>[]).toSet();
  }

  Future<bool> contains(String id) async => (await load()).contains(id);

  Future<void> toggle(String id) async {
    final prefs = await SharedPreferences.getInstance();
    final ids = (prefs.getStringList(_key) ?? <String>[]).toSet();
    if (!ids.add(id)) ids.remove(id);
    await prefs.setStringList(_key, ids.toList());
  }
}
