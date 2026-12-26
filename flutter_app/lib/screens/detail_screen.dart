import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import '../models/media_item.dart';
import '../services/catalog_repository.dart';
import '../services/watchlist_store.dart';

class DetailScreen extends StatefulWidget {
  const DetailScreen({
    super.key,
    required this.item,
    required this.onPlay,
    required this.onSaved,
    required this.isSaved,
  });
  final MediaItem item;
  final ValueChanged<MediaItem> onPlay;
  final VoidCallback onSaved;
  final bool isSaved;

  @override
  State<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen> {
  bool _saved = false;
  final _store = WatchlistStore();
  final _catalog = CatalogRepository();

  @override
  void initState() {
    super.initState();
    _saved = widget.isSaved;
  }

  Future<void> _toggle() async {
    await _store.toggle(widget.item.id);
    if (!mounted) return;
    setState(() => _saved = !_saved);
    widget.onSaved();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(_saved ? 'Agregado a Mi lista' : 'Eliminado de Mi lista')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final m = widget.item;
    return Scaffold(
      body: CustomScrollView(slivers: [
        SliverAppBar(
          expandedHeight: 340,
          pinned: true,
          backgroundColor: const Color(0xFF080808),
          flexibleSpace: FlexibleSpaceBar(background: Stack(fit: StackFit.expand, children: [
            Image.network(m.backdrop, fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(color: Colors.black)),
            const DecoratedBox(decoration: BoxDecoration(gradient: LinearGradient(
              begin: Alignment.topCenter, end: Alignment.bottomCenter,
              colors: [Colors.transparent, Color(0xFF080808)]))),
          ])),
        ),
        SliverToBoxAdapter(child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(m.title, style: const TextStyle(fontSize: 30, fontWeight: FontWeight.w900)),
            const SizedBox(height: 8),
            Text('${m.year}  ·  ${m.duration}  ·  ${m.rating}',
              style: const TextStyle(color: Colors.white70)),
            const SizedBox(height: 8),
            Text(m.genre, style: const TextStyle(color: Color(0xFFE50914), fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            Row(children: [
              Expanded(child: FilledButton.icon(
                onPressed: m.videoUrl == null ? null : () => widget.onPlay(m),
                icon: const Icon(Icons.play_arrow),
                label: Text(m.videoUrl == null ? 'NO DISPONIBLE' : 'REPRODUCIR'),
                style: FilledButton.styleFrom(backgroundColor: Colors.white, foregroundColor: Colors.black))),
              const SizedBox(width: 10),
              OutlinedButton.icon(
                onPressed: _toggle,
                icon: Icon(_saved ? Icons.check : Icons.add),
                label: Text(_saved ? 'En mi lista' : 'Mi lista')),
            ]),
            const SizedBox(height: 22),
            Text(m.overview, style: const TextStyle(fontSize: 15, height: 1.55)),
            const SizedBox(height: 18),
            const Text('Detalles', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
            const SizedBox(height: 8),
            Text(
              'Género: ${m.genre}\nAño: ${m.year}\nDuración: ${m.duration}\nClasificación: ${m.rating}\nAudio: ${m.languages.isEmpty ? 'Según el vídeo' : m.languages.join(', ')}\nSubtítulos: ${m.subtitles.isEmpty ? 'Según el vídeo' : m.subtitles.join(', ')}',
              style: const TextStyle(color: Colors.white70, height: 1.7)),
            if (m.isSeries) ...[
              const SizedBox(height: 24),
              const Text('Episodios', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20)),
              const SizedBox(height: 8),
              if (Firebase.apps.isEmpty)
                const Text('Conecta Firebase para cargar las temporadas de esta serie.',
                  style: TextStyle(color: Colors.white60))
              else
                FutureBuilder<List<SeasonData>>(
                  future: _catalog.loadSeasons(m.id),
                  builder: (context, snapshot) {
                    if (snapshot.hasError) return const Text('No se pudieron cargar los episodios.');
                    if (!snapshot.hasData) return const Center(
                      child: Padding(padding: EdgeInsets.all(16),
                        child: CircularProgressIndicator(color: Color(0xFFE50914))));
                    if (snapshot.data!.isEmpty) return const Text(
                      'Esta serie todavía no tiene episodios publicados.',
                      style: TextStyle(color: Colors.white60));
                    return Column(children: snapshot.data!.map((season) => ExpansionTile(
                      title: Text('Temporada ${season.number}'),
                      children: season.episodes.map((episode) => ListTile(
                        contentPadding: const EdgeInsets.symmetric(horizontal: 8),
                        leading: episode.imageUrl.isEmpty
                          ? const Icon(Icons.play_circle_outline, color: Color(0xFFE50914))
                          : Image.network(episode.imageUrl, width: 82, fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) => const Icon(Icons.play_circle_outline)),
                        title: Text('${episode.number}. ${episode.title}'),
                        subtitle: Text('${episode.duration} · ${episode.description}',
                          maxLines: 2, overflow: TextOverflow.ellipsis),
                        trailing: const Icon(Icons.play_arrow),
                        onTap: episode.videoUrl == null ? null : () => widget.onPlay(m.copyWith(
                          id: m.episodeId(season.number, episode.number),
                          title: episode.title, duration: episode.duration, videoUrl: episode.videoUrl)),
                      )).toList(),
                    )).toList());
                  },
                ),
            ],
            const SizedBox(height: 18),
            const Text('Recomendaciones relacionadas', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
            const SizedBox(height: 8),
            const Text('Las recomendaciones aparecerán a medida que crezca el catálogo.',
              style: TextStyle(color: Colors.white60)),
          ]),
        )),
      ]),
    );
  }
}
