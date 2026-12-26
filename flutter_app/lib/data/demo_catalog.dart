import '../models/media_item.dart';

/// Solo Big Buck Bunny tiene un stream de demostración configurado.
/// Obra de Blender Foundation distribuida bajo licencia CC BY 3.0.
/// Los demás títulos son fichas de catálogo sin vídeo, no enlaces inventados.
const demoVideo='https://storage.googleapis.com/gtv-videos-bucket/sample/BigBuckBunny.mp4';
const demoCatalog=<MediaItem>[
 MediaItem(id:'bbb',title:'Big Buck Bunny',overview:'Un conejo gigante y tranquilo disfruta de un día soleado hasta que tres pequeños roedores deciden interrumpir su paz. Cortometraje de Blender Foundation, publicado bajo Creative Commons Attribution 3.0.',poster:'https://images.unsplash.com/photo-1518709268805-4e9042af9f23?w=600',backdrop:'https://images.unsplash.com/photo-1470252649378-9c29740c9fa8?w=1600',genre:'Animación',year:2008,duration:'10 min',rating:'Todo público',videoUrl:demoVideo,cast:['Blender Foundation']),
 MediaItem(id:'sci-fi-placeholder',title:'Horizonte estelar',overview:'Ficha de ejemplo de ciencia ficción. No hay vídeo disponible hasta que se agregue una fuente con derechos de distribución.',poster:'https://images.unsplash.com/photo-1534796636912-3b95b3ab5986?w=600',backdrop:'https://images.unsplash.com/photo-1462331940025-496dfbfc7564?w=1600',genre:'Ciencia ficción',year:2025,duration:'Por definir',rating:'Por definir'),
 MediaItem(id:'adventure-placeholder',title:'La gran aventura',overview:'Ficha de ejemplo de aventura. No incluye vídeo; se habilitará al configurar una fuente autorizada.',poster:'https://images.unsplash.com/photo-1518709268805-4e9042af9f23?w=600',backdrop:'https://images.unsplash.com/photo-1519608487953-e999c86e7455?w=1600',genre:'Aventura',year:2025,duration:'Por definir',rating:'Por definir'),
 MediaItem(id:'doc-placeholder',title:'Planeta vivo',overview:'Ficha de ejemplo documental. No incluye vídeo; se habilitará al configurar una fuente autorizada.',poster:'https://images.unsplash.com/photo-1470252649378-9c29740c9fa8?w=600',backdrop:'https://images.unsplash.com/photo-1441974231531-c6227db76b6e?w=1600',genre:'Documental',year:2025,duration:'Por definir',rating:'Por definir'),
];
