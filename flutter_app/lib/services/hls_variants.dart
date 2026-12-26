import 'package:http/http.dart' as http;
import '../models/video_source.dart';

/// Calidades declaradas en una lista maestra HLS.
List<VideoSource> parseHlsVariants(String manifest, Uri base) {
  // Con audio en pista aparte, abrir una variante sola dejaría el vídeo mudo.
  final separateAudio = manifest.split('\n').any((l) =>
      l.startsWith('#EXT-X-MEDIA:') && l.contains('TYPE=AUDIO') && l.contains('URI='));
  if (separateAudio) return const [];
  final lines = manifest.split('\n').map((l) => l.trim()).toList();
  final found = <String, VideoSource>{};
  for (var i = 0; i < lines.length - 1; i++) {
    if (!lines[i].startsWith('#EXT-X-STREAM-INF')) continue;
    final height = RegExp(r'RESOLUTION=\d+x(\d+)').firstMatch(lines[i])?.group(1);
    final uri = lines[i + 1];
    if (height == null || uri.isEmpty || uri.startsWith('#')) continue;
    found['${height}p'] =
        VideoSource(name: '${height}p', url: base.resolve(uri).toString());
  }
  return found.values.toList();
}

Future<List<VideoSource>> loadHlsVariants(String url) async {
  final uri = Uri.parse(url);
  if (!uri.path.toLowerCase().endsWith('.m3u8')) return const [];
  try {
    final response = await http.get(uri).timeout(const Duration(seconds: 8));
    if (response.statusCode != 200) return const [];
    return parseHlsVariants(response.body, uri);
  } catch (_) {
    return const [];
  }
}
