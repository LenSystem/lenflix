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
    required this.videoUrl,
    this.isSeries = false,
    this.cast = const [],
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
  final String videoUrl;
  final bool isSeries;
  final List<String> cast;
}
