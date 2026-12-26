import 'package:shared_preferences/shared_preferences.dart';

class WatchlistStore {
  static const _key = 'lenflix_watchlist_v1';
  static const _progressKey = 'lenflix_progress_v1';

  Future<Set<String>> load() async {
    final prefs = await SharedPreferences.getInstance();
    return (prefs.getStringList(_key) ?? <String>[]).toSet();
  }

  Future<void> toggle(String id) async {
    final prefs = await SharedPreferences.getInstance();
    final ids = (prefs.getStringList(_key) ?? <String>[]).toSet();
    if (!ids.add(id)) ids.remove(id);
    await prefs.setStringList(_key, ids.toList());
  }

  Future<Map<String, int>> loadProgress() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_progressKey);
    if (raw == null || raw.isEmpty) return {};
    final result = <String, int>{};
    for (final entry in raw.split('|')) {
      final pair = entry.split(':');
      if (pair.length == 2) {
        final value = int.tryParse(pair[1]);
        if (value != null && value > 0) result[pair[0]] = value;
      }
    }
    return result;
  }

  Future<void> saveProgress(String id, int positionMs) async {
    final prefs = await SharedPreferences.getInstance();
    final progress = await loadProgress();
    if (positionMs < 5000) {
      progress.remove(id);
    } else {
      progress[id] = positionMs;
    }
    final encoded = progress.entries.map((e) => '${e.key}:${e.value}').join('|');
    await prefs.setString(_progressKey, encoded);
  }

  Future<int> getProgress(String id) async => (await loadProgress())[id] ?? 0;
}
