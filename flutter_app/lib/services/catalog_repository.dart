import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/media_item.dart';

class EpisodeData {
  const EpisodeData({
    required this.number,
    required this.title,
    required this.description,
    required this.duration,
    required this.imageUrl,
    this.videoUrl,
  });

  final int number;
  final String title;
  final String description;
  final String duration;
  final String imageUrl;
  final String? videoUrl;
}

class SeasonData {
  const SeasonData({required this.number, required this.episodes});
  final int number;
  final List<EpisodeData> episodes;
}

class CatalogRepository {
  /// Escucha el catálogo publicado en tiempo real. Los cambios hechos desde
  /// el panel administrativo se reflejan sin publicar una nueva versión.
  Stream<List<MediaItem>> watchPublished() {
    return FirebaseFirestore.instance
        .collection('catalog')
        .where('published', isEqualTo: true)
        .snapshots()
        .map((snapshot) {
      final items = snapshot.docs
          .where((doc) => doc.data()['published'] == true)
          .map((doc) => MediaItem.fromMap(doc.id, doc.data()))
          .toList();
      items.sort((a, b) {
        if (a.featured != b.featured) return a.featured ? -1 : 1;
        return b.year.compareTo(a.year);
      });
      return items;
    });
  }

  Future<List<MediaItem>> loadPublished() async {
    final snapshot = await FirebaseFirestore.instance
        .collection('catalog')
        .where('published', isEqualTo: true)
        .get();
    final items = snapshot.docs
        .where((doc) => doc.data()['published'] == true)
        .map((doc) => MediaItem.fromMap(doc.id, doc.data()))
        .toList();
    items.sort((a, b) {
      if (a.featured != b.featured) return a.featured ? -1 : 1;
      return b.year.compareTo(a.year);
    });
    return items;
  }

  Future<List<SeasonData>> loadSeasons(String contentId) async {
    final seasonSnapshot = await FirebaseFirestore.instance
        .collection('catalog').doc(contentId).collection('seasons').get();
    final seasons = <SeasonData>[];
    for (final season in seasonSnapshot.docs) {
      final number = int.tryParse(season.id) ?? (season.data()['number'] as int? ?? 0);
      final episodeSnapshot = await season.reference.collection('episodes').get();
      final episodes = episodeSnapshot.docs.map((doc) {
        final data = doc.data();
        return EpisodeData(
          number: data['number'] as int? ?? int.tryParse(doc.id) ?? 0,
          title: data['title'] as String? ?? 'Episodio',
          description: data['description'] as String? ?? '',
          duration: data['duration'] as String? ?? '',
          imageUrl: data['imageUrl'] as String? ?? '',
          videoUrl: data['playbackUrl'] as String?,
        );
      }).toList()..sort((a, b) => a.number.compareTo(b.number));
      seasons.add(SeasonData(number: number, episodes: episodes));
    }
    seasons.sort((a, b) => a.number.compareTo(b.number));
    return seasons;
  }
}
