class MediaItem {
  const MediaItem({required this.id,required this.title,required this.overview,required this.poster,required this.backdrop,required this.genre,required this.year,required this.duration,required this.rating,this.videoUrl,this.isSeries=false,this.cast=const []});
  final String id,title,overview,poster,backdrop,genre,duration,rating;
  final int year;
  /// Null means no authorized playback source has been configured.
  final String? videoUrl;
  final bool isSeries;
  final List<String> cast;
}
