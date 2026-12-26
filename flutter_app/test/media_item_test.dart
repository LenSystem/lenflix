import 'package:flutter_test/flutter_test.dart';
import 'package:lenflix/models/media_item.dart';

void main() {
  test('construye una ficha desde los datos del catálogo', () {
    final item = MediaItem.fromMap('demo-1', {
      'title': 'Historia de prueba',
      'description': 'Sinopsis de prueba',
      'posterUrl': 'https://example.com/poster.jpg',
      'backdropUrl': 'https://example.com/backdrop.jpg',
      'genre': 'Aventura',
      'year': 2024,
      'duration': '90 min',
      'rating': 'Todo público',
      'type': 'series',
      'featured': true,
      'cast': ['Actor Uno', 'Actriz Dos'],
      'languages': ['Español'],
      'subtitles': ['Español', 'Inglés'],
      'published': true,
    });

    expect(item.id, 'demo-1');
    expect(item.title, 'Historia de prueba');
    expect(item.isSeries, isTrue);
    expect(item.featured, isTrue);
    expect(item.videoUrl, isNull);
    expect(item.cast, ['Actor Uno', 'Actriz Dos']);
    expect(item.languages, ['Español']);
    expect(item.subtitles, ['Español', 'Inglés']);
  });

  test('no inventa una fuente de reproducción si no existe', () {
    final item = MediaItem.fromMap('sin-video', {
      'title': 'Ficha sin vídeo',
      'type': 'movie',
    });

    expect(item.videoUrl, isNull);
    expect(item.poster, isEmpty);
    expect(item.year, 0);
  });
}
