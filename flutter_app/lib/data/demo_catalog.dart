import '../models/media_item.dart';

/// Catálogo de películas abiertas con fuentes completas y licencias indicadas.
/// Big Buck Bunny: Blender Foundation, CC BY 3.0.
/// Elephants Dream: Blender Foundation / Netherlands Media Art Institute, CC BY 3.0.
const demoCatalog = <MediaItem>[
  MediaItem(
    id: 'bbb',
    title: 'Big Buck Bunny',
    overview:
        'Cortometraje completo de Blender Foundation. Un conejo gigante disfruta de un día tranquilo hasta que tres roedores interrumpen su paz. Licencia Creative Commons Atribución 3.0. Crédito: © Blender Foundation.',
    poster:
        'https://images.unsplash.com/photo-1518709268805-4e9042af9f23?w=600',
    backdrop:
        'https://images.unsplash.com/photo-1470252649378-9c29740c9fa8?w=1600',
    genre: 'Animación · Comedia',
    year: 2008,
    duration: '10 min',
    rating: 'Todo público',
    videoUrl:
        'https://storage.googleapis.com/gtv-videos-bucket/sample/BigBuckBunny.mp4',
    cast: ['Blender Foundation'],
  ),
  MediaItem(
    id: 'elephants-dream',
    title: 'Elephants Dream',
    overview:
        'Película completa de animación sobre Proog y Emo, dos personajes que exploran una máquina inmensa y surrealista. Licencia Creative Commons Atribución 3.0. Crédito: Blender Foundation / Netherlands Media Art Institute.',
    poster: 'https://vpro.openbeelden.nl/images/599457/s8_proog.jpeg',
    backdrop:
        'https://vpro.openbeelden.nl/images/599457/s8_proog.jpeg',
    genre: 'Animación · Ciencia ficción',
    year: 2006,
    duration: '10 min 53 s',
    rating: 'Todo público',
    videoUrl: 'https://vpro.openbeelden.nl/files/92/104101.ed_hd.mp4',
    cast: ['Blender Foundation', 'Netherlands Media Art Institute'],
  ),
];
