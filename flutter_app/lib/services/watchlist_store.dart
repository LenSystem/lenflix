import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:shared_preferences/shared_preferences.dart';

class WatchlistStore {
  static const _key = 'lenflix_watchlist_v1';
  static const _progressKey = 'lenflix_progress_v1';

  Future<String?> _profilePath(SharedPreferences prefs) async {
    if (Firebase.apps.isEmpty) return null;
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return null;
    final profileId = prefs.getString('lenflix_active_profile_${user.uid}') ?? 'main';
    return 'users/${user.uid}/profiles/$profileId';
  }

  Future<String> _storageKey(SharedPreferences prefs, String base) async {
    final path = await _profilePath(prefs);
    return path == null ? base : '${base}_${path.replaceAll('/', '_')}';
  }

  Future<Set<String>> load() async {
    final prefs = await SharedPreferences.getInstance();
    final key = await _storageKey(prefs, _key);
    final ids = (prefs.getStringList(key) ?? <String>[]).toSet();
    final path = await _profilePath(prefs);
    if (path != null) {
      try {
        final docs = await FirebaseFirestore.instance.collection('$path/watchlist').get();
        ids.addAll(docs.docs.map((doc) => doc.id));
        await prefs.setStringList(key, ids.toList());
      } catch (_) {
        // Keep the locally saved list available during temporary network errors.
      }
    }
    return ids;
  }

  Future<void> toggle(String id) async {
    final prefs = await SharedPreferences.getInstance();
    final key = await _storageKey(prefs, _key);
    final ids = (prefs.getStringList(key) ?? <String>[]).toSet();
    final added = ids.add(id);
    if (!added) ids.remove(id);
    await prefs.setStringList(key, ids.toList());

    final path = await _profilePath(prefs);
    if (path != null) {
      try {
        final ref = FirebaseFirestore.instance.doc('$path/watchlist/$id');
        if (added) {
          await ref.set({'contentId': id, 'savedAt': FieldValue.serverTimestamp()});
        } else {
          await ref.delete();
        }
      } catch (_) {
        // Local changes remain available; sync can be retried when online.
      }
    }
  }

  Future<Map<String, int>> loadProgress() async {
    final prefs = await SharedPreferences.getInstance();
    final key = await _storageKey(prefs, _progressKey);
    final raw = prefs.getString(key);
    final result = <String, int>{};
    if (raw != null && raw.isNotEmpty) {
      for (final entry in raw.split('|')) {
        final pair = entry.split(':');
        if (pair.length == 2) {
          final value = int.tryParse(pair[1]);
          if (value != null && value > 0) result[pair[0]] = value;
        }
      }
    }
    final path = await _profilePath(prefs);
    if (path != null) {
      try {
        final docs = await FirebaseFirestore.instance.collection('$path/progress').get();
        for (final doc in docs.docs) {
          final value = doc.data()['positionMs'];
          if (value is int && value > 0) result[doc.id] = value;
        }
        final encoded = result.entries.map((e) => '${e.key}:${e.value}').join('|');
        await prefs.setString(key, encoded);
      } catch (_) {
        // Continue with local progress when cloud sync is unavailable.
      }
    }
    return result;
  }

  Future<void> saveProgress(String id, int positionMs) async {
    final prefs = await SharedPreferences.getInstance();
    final key = await _storageKey(prefs, _progressKey);
    final progress = await loadProgress();
    if (positionMs < 5000) {
      progress.remove(id);
    } else {
      progress[id] = positionMs;
    }
    final encoded = progress.entries.map((e) => '${e.key}:${e.value}').join('|');
    await prefs.setString(key, encoded);

    final path = await _profilePath(prefs);
    if (path != null) {
      try {
        final ref = FirebaseFirestore.instance.doc('$path/progress/$id');
        if (positionMs < 5000) {
          await ref.delete();
        } else {
          await ref.set({
            'contentId': id,
            'positionMs': positionMs,
            'updatedAt': FieldValue.serverTimestamp(),
          });
        }
      } catch (_) {
        // Local playback progress is retained if cloud sync fails.
      }
    }
  }

  Future<int> getProgress(String id) async => (await loadProgress())[id] ?? 0;
}
