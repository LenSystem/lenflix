import 'video_source.dart';

class MediaItem {
  const MediaItem({
    required this.id,
    required this.title,
    required this.overview,
    required this.poster,
    required this.backdrop,
    required this.genre,
    required this.year,
    required this.duration,
    required this.rating,
    this.videoUrl,
    this.sources = const [],
    this.isSeries = false,
    this.featured = false,
    this.cast = const [],
    this.languages = const [],
    this.subtitles = const [],
  });

  final String id;
  final String title;
  final String overview;
  final String poster;
  final String backdrop;
  final String genre;
  final int year;
  final String duration;
  final String rating;
  /// Null means no authorized playback source has been configured.
  final String? videoUrl;
  final List<VideoSource> sources;
  final bool isSeries;
  final bool featured;
  final List<String> cast;
  final List<String> languages;
  final List<String> subtitles;

  factory MediaItem.fromMap(String id, Map<String, dynamic> data) {
    List<String> strings(String key) =>
        (data[key] as List<dynamic>? ?? const []).whereType<String>().toList();
    return MediaItem(
      id: id,
      title: data['title'] as String? ?? 'Sin título',
      overview: data['description'] as String? ?? '',
      poster: data['posterUrl'] as String? ?? '',
      backdrop: data['backdropUrl'] as String? ?? '',
      genre: data['genre'] as String? ?? 'Sin género',
      year: data['year'] as int? ?? 0,
      duration: data['duration'] as String? ?? 'Por definir',
      rating: data['rating'] as String? ?? 'Sin clasificación',
      videoUrl: VideoSource.ordered(data['playbackUrl'] as String?, data['sources'])
          .map((s) => s.url)
          .firstOrNull,
      sources: VideoSource.ordered(data['playbackUrl'] as String?, data['sources']),
      isSeries: data['type'] == 'series',
      featured: data['featured'] == true,
      cast: strings('cast'),
      languages: strings('languages'),
      subtitles: strings('subtitles'),
    );
  }

  /// Indica si la ficha pertenece a una categoría de la interfaz (en plural o singular).
  bool inCategory(String category) {
    final value = category.toLowerCase();
    if (value == 'series' && isSeries) return true;
    return genre.toLowerCase().contains(value == 'documentales' ? 'documental' : value);
  }

  String episodeId(int season, int episode) => '${id}__s${season}_e$episode';

  /// También reconoce el progreso guardado en cualquiera de sus episodios.
  bool hasProgress(Iterable<String> keys) =>
      keys.any((key) => key == id || key.startsWith('${id}__'));

  MediaItem copyWith({String? id, String? title, String? duration, String? videoUrl}) => MediaItem(
    id: id ?? this.id,
    title: title ?? this.title,
    overview: overview,
    poster: poster,
    backdrop: backdrop,
    genre: genre,
    year: year,
    duration: duration ?? this.duration,
    rating: rating,
    videoUrl: videoUrl ?? this.videoUrl,
    // Un episodio trae su propio enlace: no hereda las fuentes de la serie.
    sources: videoUrl == null ? sources : const [],
    isSeries: isSeries,
    featured: featured,
    cast: cast,
    languages: languages,
    subtitles: subtitles,
  );
}
