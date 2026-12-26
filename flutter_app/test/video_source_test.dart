import 'package:flutter_test/flutter_test.dart';
import 'package:lenflix/models/video_source.dart';
import 'package:lenflix/services/hls_variants.dart';

void main() {
  test('la fuente principal va primero y las inactivas se omiten', () {
    final sources = VideoSource.ordered('https://a.test/2.mp4', [
      {'name': 'Uno', 'url': 'https://a.test/1.mp4'},
      {'name': 'Dos', 'url': 'https://a.test/2.mp4'},
      {'name': 'Caída', 'url': 'https://a.test/3.mp4', 'active': false},
    ]);

    expect(sources.map((s) => s.name), ['Dos', 'Uno']);
  });

  test('un título sin fuentes queda sin reproducción', () {
    expect(VideoSource.ordered(null, null), isEmpty);
  });

  test('lee las calidades de una lista maestra HLS', () {
    final found = parseHlsVariants(
      '#EXTM3U\n#EXT-X-STREAM-INF:BANDWIDTH=1,RESOLUTION=1280x720\nhd/index.m3u8\n',
      Uri.parse('https://a.test/video/master.m3u8'),
    );

    expect(found.single.name, '720p');
    expect(found.single.url, 'https://a.test/video/hd/index.m3u8');
  });
}
