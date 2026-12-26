import '../models/media_item.dart';

/// Material de prueba con licencia Creative Commons o de dominio público.
/// Big Buck Bunny es una obra de Blender Foundation distribuida bajo CC BY 3.0.
const demoVideo = 'https://storage.googleapis.com/gtv-videos-bucket/sample/BigBuckBunny.mp4';

const demoCatalog = <MediaItem>[
  MediaItem(
    id: 'bbb', title: 'Big Buck Bunny',
    overview: 'Un conejo gigante y tranquilo disfruta de un día soleado hasta que tres pequeños roedores deciden interrumpir su paz. Cortometraje de animación de Blender Foundation, publicado bajo licencia Creative Commons Attribution 3.0.',
    poster: 'https://images.unsplash.com/photo-1518709268805-4e9042af9f23?w=600',
    backdrop: 'https://images.unsplash.com/photo-1470252649378-9c29740c9fa8?w=1600',
    genre: 'Animación', year: 2008, duration: '10 min', rating: 'Todo público',
    videoUrl: demoVideo, cast: ['Blender Foundation'],
  ),
  MediaItem(
    id: 'tears', title: 'Tears of Steel',
    overview: 'Cortometraje de ciencia ficción experimental producido por Blender Foundation. Una muestra audiovisual para probar la experiencia de LenFlix.',
    poster: 'https://images.unsplash.com/photo-1534796636912-3b95b3ab5986?w=600',
    backdrop: 'https://images.unsplash.com/photo-1462331940025-496dfbfc7564?w=1600',
    genre: 'Ciencia ficción', year: 2012, duration: '12 min', rating: 'Todo público',
    videoUrl: 'https://storage.googleapis.com/gtv-videos-bucket/sample/ForBiggerEscapes.mp4',
  ),
  MediaItem(
    id: 'sintel', title: 'Sintel',
    overview: 'Una joven emprende un viaje extraordinario en busca de un pequeño dragón. Cortometraje de animación de Blender Foundation.',
    poster: 'https://images.unsplash.com/photo-1518709268805-4e9042af9f23?w=600',
    backdrop: 'https://images.unsplash.com/photo-1519608487953-e999c86e7455?w=1600',
    genre: 'Aventura', year: 2010, duration: '15 min', rating: 'Todo público',
    videoUrl: demoVideo,
  ),
  MediaItem(
    id: 'nature', title: 'Nuestro planeta',
    overview: 'Una colección de paisajes y escenas naturales para explorar el mundo desde casa. Contenido ilustrativo de catálogo.',
    poster: 'https://images.unsplash.com/photo-1470252649378-9c29740c9fa8?w=600',
    backdrop: 'https://images.unsplash.com/photo-1441974231531-c6227db76b6e?w=1600',
    genre: 'Documental', year: 2024, duration: '42 min', rating: 'Todo público',
    videoUrl: demoVideo,
  ),
];
