class VideoSource {
  const VideoSource({required this.name, required this.url});
  final String name;
  final String url;

  /// La fuente principal (playbackUrl) va primero; las inactivas se omiten.
  static List<VideoSource> ordered(String? primary, Object? raw) {
    final result = <VideoSource>[];
    final seen = <String>{};
    void add(Object? name, Object? url) {
      if (url is! String || url.trim().isEmpty || !seen.add(url.trim())) return;
      final label = name is String && name.trim().isNotEmpty
          ? name.trim()
          : 'Fuente ${result.length + 1}';
      result.add(VideoSource(name: label, url: url.trim()));
    }

    final entries = raw is List ? raw.whereType<Map>().toList() : <Map>[];
    for (final e in entries) {
      if (e['url'] == primary && e['active'] != false) add(e['name'], e['url']);
    }
    if (result.isEmpty) add('Principal', primary);
    for (final e in entries) {
      if (e['active'] != false) add(e['name'], e['url']);
    }
    return result;
  }
}
