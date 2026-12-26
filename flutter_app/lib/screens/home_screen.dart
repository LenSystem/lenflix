import 'dart:async';
import 'package:flutter/material.dart';
import '../data/demo_catalog.dart';
import '../models/media_item.dart';
import '../services/watchlist_store.dart';
import '../services/catalog_repository.dart';
import 'account_screen.dart';
import 'detail_screen.dart';
import 'player_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.firebaseReady});
  final bool firebaseReady;
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _tab = 0;
  final _store = WatchlistStore();
  final _catalogRepository = CatalogRepository();
  List<MediaItem> _catalog = demoCatalog;
  Set<String> _saved = {};
  Map<String, int> _progress = {};
  String _query = '';
  late final TextEditingController _searchController;
  StreamSubscription<List<MediaItem>>? _catalogSubscription;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController();
    _refreshLocalData();
    _loadCatalog();
  }

  void _loadCatalog() {
    if (!widget.firebaseReady) return;
    _catalogSubscription?.cancel();
    _catalogSubscription = _catalogRepository.watchPublished().listen(
      (remote) {
        if (!mounted || remote.isEmpty) return;
        setState(() => _catalog = remote);
        _refreshLocalData();
      },
      onError: (_) {
        // Keep the bundled legal demo catalog if Firestore is unavailable.
      },
    );
  }

  Future<void> _refreshLocalData() async {
    final saved = await _store.load();
    final progress = await _store.loadProgress();
    if (mounted) setState(() { _saved = saved; _progress = progress; });
  }

  @override
  void dispose() {
    _catalogSubscription?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  List<MediaItem> get _filtered {
    final q = _query.trim().toLowerCase();
    if (q.isEmpty) return _catalog;
    return _catalog.where((m) =>
      m.title.toLowerCase().contains(q) ||
      m.genre.toLowerCase().contains(q) ||
      (q == 'series' && m.isSeries) ||
      m.cast.any((c) => c.toLowerCase().contains(q))
    ).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: IndexedStack(index: _tab, children: [
          _home(),
          _search(),
          _comingSoon(),
          _myList(),
          _profile(),
        ]),
      ),
      bottomNavigationBar: NavigationBar(
        height: 66,
        backgroundColor: const Color(0xFF101010),
        indicatorColor: const Color(0x33E50914),
        selectedIndex: _tab,
        onDestinationSelected: (v) => setState(() => _tab = v),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: 'Inicio'),
          NavigationDestination(icon: Icon(Icons.search), label: 'Buscar'),
          NavigationDestination(icon: Icon(Icons.upcoming_outlined), label: 'Próximamente'),
          NavigationDestination(icon: Icon(Icons.bookmark_border), selectedIcon: Icon(Icons.bookmark), label: 'Mi lista'),
          NavigationDestination(icon: Icon(Icons.person_outline), selectedIcon: Icon(Icons.person), label: 'Mi LenFlix'),
        ],
      ),
    );
  }

  Widget _home() => CustomScrollView(slivers: [
    SliverToBoxAdapter(child: _header()),
    SliverToBoxAdapter(child: _hero()),
    SliverToBoxAdapter(child: _genreChips()),
    if (_progress.isNotEmpty)
      SliverToBoxAdapter(child: _section('Continuar viendo', _catalog.where((m) => _progress.containsKey(m.id)).toList(), landscape: true)),
    SliverToBoxAdapter(child: _section('Tendencias', _catalog)),
    SliverToBoxAdapter(child: _section('Populares', _catalog.reversed.toList())),
    SliverToBoxAdapter(child: _section('Agregadas recientemente', _catalog)),
    for (final genre in ['Acción', 'Comedia', 'Terror', 'Ciencia ficción', 'Documentales', 'Series'])
      SliverToBoxAdapter(child: _section(genre, _catalog.where((m) =>
        m.genre.toLowerCase().contains(genre.toLowerCase()) ||
        (genre == 'Series' && m.isSeries)).toList())),
    const SliverToBoxAdapter(child: SizedBox(height: 24)),
  ]);

  Widget _header() => Padding(
    padding: const EdgeInsets.fromLTRB(18, 8, 18, 4),
    child: Row(children: [
      const Text('LenFlix', style: TextStyle(color: Color(0xFFE50914), fontSize: 29, fontWeight: FontWeight.w900, letterSpacing: -1.4)),
      const Spacer(),
      IconButton(onPressed: () => setState(() => _tab = 1), icon: const Icon(Icons.search, size: 27)),
      IconButton(onPressed: () => setState(() => _tab = 4), icon: const Icon(Icons.account_circle_outlined, size: 28)),
    ]),
  );

  Widget _hero() {
    final item = _catalog.firstWhere((item) => item.featured, orElse: () => _catalog.first);
    return LayoutBuilder(builder: (context, constraints) {
      final height = constraints.maxWidth > 700 ? 560.0 : 500.0;
      return SizedBox(
        height: height,
        child: Stack(fit: StackFit.expand, children: [
          Image.network(item.backdrop, fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => Container(color: const Color(0xFF242424))),
          const DecoratedBox(decoration: BoxDecoration(gradient: LinearGradient(
            begin: Alignment.topCenter, end: Alignment.bottomCenter,
            colors: [Color(0x22000000), Color(0xFF080808)], stops: [0.2, 1]))),
          Positioned(left: 22, right: 22, bottom: 25, child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('LENFLIX ORIGINAL · DESTACADO', style: TextStyle(color: Color(0xFFE50914), fontWeight: FontWeight.w900, letterSpacing: 1.7, fontSize: 11)),
              const SizedBox(height: 8),
              Text(item.title, style: const TextStyle(fontSize: 36, fontWeight: FontWeight.w900, height: 1.05)),
              const SizedBox(height: 9),
              Wrap(spacing: 9, children: [
                Text('${item.year}', style: const TextStyle(color: Colors.white70)),
                Text(item.duration, style: const TextStyle(color: Colors.white70)),
                Text(item.rating, style: const TextStyle(color: Colors.white70)),
              ]),
              const SizedBox(height: 9),
              Text(item.overview, maxLines: 3, overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 13, height: 1.45, color: Colors.white)),
              const SizedBox(height: 16),
              Row(children: [
                Expanded(child: FilledButton.icon(
                  onPressed: () => _play(item), icon: const Icon(Icons.play_arrow),
                  label: const Text('REPRODUCIR'),
                  style: FilledButton.styleFrom(backgroundColor: Colors.white, foregroundColor: Colors.black, padding: const EdgeInsets.symmetric(vertical: 13)))),
                const SizedBox(width: 10),
                Expanded(child: OutlinedButton.icon(
                  onPressed: () => _toggleSaved(item), icon: Icon(_saved.contains(item.id) ? Icons.check : Icons.add),
                  label: Text(_saved.contains(item.id) ? 'MI LISTA' : 'MI LISTA'),
                  style: OutlinedButton.styleFrom(foregroundColor: Colors.white, side: const BorderSide(color: Colors.white54), padding: const EdgeInsets.symmetric(vertical: 13)))),
              ]),
            ]),
          )),
        ]),
      );
    });
  }

  Widget _genreChips() => SizedBox(height: 52, child: ListView(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
    scrollDirection: Axis.horizontal,
    children: ['Explorar', 'Películas', 'Series', 'Documentales', 'Ciencia ficción'].map((label) =>
      Padding(padding: const EdgeInsets.only(right: 8), child: ActionChip(
        label: Text(label),
        backgroundColor: const Color(0xFF202020),
        side: const BorderSide(color: Colors.white24),
        onPressed: () { final q = label == 'Explorar' || label == 'Películas' ? '' : label; _searchController.text = q; setState(() { _tab = 1; _query = q; }); },
      ))).toList(),
  ));

  Widget _section(String title, List<MediaItem> items, {bool landscape = false}) {
    if (items.isEmpty) return const SizedBox.shrink();
    final cardWidth = landscape ? 210.0 : 132.0;
    final cardHeight = landscape ? 118.0 : 198.0;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Padding(padding: const EdgeInsets.fromLTRB(18, 19, 18, 10),
        child: Text(title, style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w800))),
      SizedBox(height: cardHeight + 27, child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 18),
        scrollDirection: Axis.horizontal,
        itemCount: items.length,
        separatorBuilder: (_, __) => const SizedBox(width: 10),
        itemBuilder: (_, i) {
          final item = items[i];
          return GestureDetector(
            onTap: () => _open(item),
            child: SizedBox(width: cardWidth, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              ClipRRect(borderRadius: BorderRadius.circular(7), child: SizedBox(
                width: cardWidth, height: cardHeight,
                child: Stack(fit: StackFit.expand, children: [
                  Image.network(landscape ? item.backdrop : item.poster, fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(color: const Color(0xFF292929), child: const Icon(Icons.movie, size: 34))),
                  if (_saved.contains(item.id)) const Positioned(right: 5, top: 5, child: Icon(Icons.bookmark, color: Color(0xFFE50914))),
                  if (landscape) Positioned(left: 6, top: 6, child: DecoratedBox(
                    decoration: BoxDecoration(color: Color(0xDDE50914), borderRadius: BorderRadius.all(Radius.circular(4))),
                    child: Padding(padding: EdgeInsets.symmetric(horizontal: 7, vertical: 4),
                      child: Text('CONTINUAR', style: TextStyle(fontSize: 8, fontWeight: FontWeight.w900, letterSpacing: .6))))),
                ]),
              )),
              const SizedBox(height: 5),
              Text(item.title, maxLines: 1, overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
            ])),
          );
        },
      )),
    ]);
  }

  Widget _search() => Padding(
    padding: const EdgeInsets.all(18),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Text('Buscar', style: TextStyle(fontSize: 29, fontWeight: FontWeight.w900)),
      const SizedBox(height: 14),
      TextField(controller: _searchController,
        onChanged: (v) => setState(() => _query = v),
        decoration: InputDecoration(hintText: 'Películas, series, actores o géneros',
          prefixIcon: const Icon(Icons.search), filled: true, fillColor: const Color(0xFF202020),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none))),
      const SizedBox(height: 16),
      Expanded(child: _filtered.isEmpty
        ? const Center(child: Text('No encontramos resultados.', style: TextStyle(color: Colors.white70)))
        : ListView(children: _filtered.map((m) => ListTile(
          contentPadding: const EdgeInsets.symmetric(vertical: 5),
          leading: ClipRRect(borderRadius: BorderRadius.circular(5), child: Image.network(m.poster, width: 54, fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => const Icon(Icons.movie))),
          title: Text(m.title), subtitle: Text('${m.year} · ${m.genre} · ${m.duration}'),
          trailing: const Icon(Icons.chevron_right), onTap: () => _open(m),
        )).toList())),
    ]),
  );

  Widget _myList() => Padding(padding: const EdgeInsets.all(18), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    const Text('Mi lista', style: TextStyle(fontSize: 29, fontWeight: FontWeight.w900)),
    const SizedBox(height: 14),
    Expanded(child: _saved.isEmpty ? const Center(child: Text('Todavía no has guardado títulos.'))
      : ListView(children: _catalog.where((m) => _saved.contains(m.id)).map((m) => ListTile(
        title: Text(m.title), subtitle: Text(m.genre),
        leading: ClipRRect(borderRadius: BorderRadius.circular(5), child: Image.network(m.poster, width: 50, fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => Container(width: 50, color: const Color(0xFF292929),
            child: const Icon(Icons.movie_outlined, color: Colors.white54)))),
        trailing: IconButton(icon: const Icon(Icons.remove_circle_outline), onPressed: () => _toggleSaved(m)),
        onTap: () => _open(m),
      )).toList())),
  ]));

  Widget _comingSoon() => const Center(child: Padding(padding: EdgeInsets.all(28),
    child: Column(mainAxisSize: MainAxisSize.min, children: [
      Icon(Icons.upcoming, size: 54, color: Color(0xFFE50914)),
      SizedBox(height: 12),
      Text('Próximamente', style: TextStyle(fontSize: 25, fontWeight: FontWeight.bold)),
      SizedBox(height: 8),
      Text('Los estrenos aparecerán aquí cuando se publiquen desde el catálogo de LenFlix.',
        textAlign: TextAlign.center, style: TextStyle(color: Colors.white70)),
    ])));

  Widget _profile() => AccountScreen(firebaseReady: widget.firebaseReady, onProfileChanged: _refreshLocalData);

  Future<void> _toggleSaved(MediaItem item) async {
    await _store.toggle(item.id);
    await _refreshLocalData();
    if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(_saved.contains(item.id) ? 'Agregado a Mi lista' : 'Eliminado de Mi lista')));
  }

  void _open(MediaItem item) => Navigator.push(context, MaterialPageRoute(builder: (_) =>
    DetailScreen(item: item, onPlay: _play, onSaved: _refreshLocalData, isSaved: _saved.contains(item.id))));

  void _play(MediaItem item) {
    if (item.videoUrl == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Este título todavía no tiene una fuente de reproducción autorizada.')));
      return;
    }
    Navigator.push(context, MaterialPageRoute(builder: (_) => PlayerScreen(item: item)))
      .then((_) => _refreshLocalData());
  }
}
