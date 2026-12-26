import 'package:flutter/material.dart';
import '../data/demo_catalog.dart';
import '../models/media_item.dart';
import '../services/watchlist_store.dart';
import 'detail_screen.dart';
import 'player_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _tab = 0;
  final _store = WatchlistStore();
  Set<String> _saved = {};
  String _query = '';

  @override
  void initState() {
    super.initState();
    _loadSaved();
  }

  Future<void> _loadSaved() async {
    final value = await _store.load();
    if (mounted) setState(() => _saved = value);
  }

  List<MediaItem> get _filtered {
    final q = _query.trim().toLowerCase();
    if (q.isEmpty) return demoCatalog;
    return demoCatalog.where((m) =>
      m.title.toLowerCase().contains(q) ||
      m.genre.toLowerCase().contains(q) ||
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
    SliverToBoxAdapter(child: _section('Tendencias', demoCatalog)),
    SliverToBoxAdapter(child: _section('Populares', demoCatalog.reversed.toList())),
    SliverToBoxAdapter(child: _section('Agregadas recientemente', demoCatalog)),
    for (final genre in ['Acción', 'Comedia', 'Terror', 'Ciencia ficción', 'Documentales', 'Series'])
      SliverToBoxAdapter(child: _section(genre, demoCatalog.where((m) => m.genre.toLowerCase().contains(genre.toLowerCase()) || (genre == 'Series' && m.isSeries)).toList())),
    const SliverToBoxAdapter(child: SizedBox(height: 24)),
  ]);

  Widget _header() => Padding(
    padding: const EdgeInsets.fromLTRB(18, 12, 18, 8),
    child: Row(children: [
      const Text('LenFlix', style: TextStyle(color: Color(0xFFE50914), fontSize: 27, fontWeight: FontWeight.w900, letterSpacing: -1.2)),
      const Spacer(),
      IconButton(onPressed: () => setState(() => _tab = 1), icon: const Icon(Icons.search, size: 27)),
      IconButton(onPressed: () => setState(() => _tab = 4), icon: const Icon(Icons.account_circle_outlined, size: 27)),
    ]),
  );

  Widget _hero() {
    final item = demoCatalog.first;
    return SizedBox(
      height: 470,
      child: Stack(fit: StackFit.expand, children: [
        Image.network(item.backdrop, fit: BoxFit.cover, errorBuilder: (_, __, ___) => Container(color: const Color(0xFF242424))),
        const DecoratedBox(decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0x22000000), Color(0xFF080808)], stops: [0.25, 1]))),
        Positioned(left: 22, right: 22, bottom: 28, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('PELÍCULA DESTACADA', style: TextStyle(color: Color(0xFFE50914), fontWeight: FontWeight.bold, letterSpacing: 2)),
          const SizedBox(height: 8),
          Text(item.title, style: const TextStyle(fontSize: 35, fontWeight: FontWeight.w900)),
          const SizedBox(height: 8),
          Text(item.overview, maxLines: 3, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 13, height: 1.4)),
          const SizedBox(height: 16),
          Row(children: [
            Expanded(child: FilledButton.icon(onPressed: () => _play(item), icon: const Icon(Icons.play_arrow), label: const Text('REPRODUCIR'), style: FilledButton.styleFrom(backgroundColor: Colors.white, foregroundColor: Colors.black))),
            const SizedBox(width: 10),
            Expanded(child: OutlinedButton.icon(onPressed: () => _open(item), icon: const Icon(Icons.info_outline), label: const Text('MÁS INFO'))),
          ]),
        ])),
      ]),
    );
  }

  Widget _section(String title, List<MediaItem> items) {
    if (items.isEmpty) return const SizedBox.shrink();
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Padding(padding: const EdgeInsets.fromLTRB(18, 20, 18, 10), child: Text(title, style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w800))),
      SizedBox(height: 176, child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 18),
        scrollDirection: Axis.horizontal,
        itemCount: items.length,
        separatorBuilder: (_, __) => const SizedBox(width: 10),
        itemBuilder: (_, i) => GestureDetector(
          onTap: () => _open(items[i]),
          child: ClipRRect(borderRadius: BorderRadius.circular(8), child: SizedBox(width: 116, child: Stack(fit: StackFit.expand, children: [
            Image.network(items[i].poster, fit: BoxFit.cover, errorBuilder: (_, __, ___) => Container(color: const Color(0xFF292929), child: const Icon(Icons.movie, size: 34))),
            Positioned(left: 6, right: 6, bottom: 7, child: Text(items[i].title, maxLines: 2, style: const TextStyle(fontWeight: FontWeight.bold, shadows: [Shadow(color: Colors.black, blurRadius: 6)]))),
            if (_saved.contains(items[i].id)) const Positioned(right: 5, top: 5, child: Icon(Icons.bookmark, color: Color(0xFFE50914))),
          ]))),
        ),
      )),
    ]);
  }

  Widget _search() => Padding(
    padding: const EdgeInsets.all(18),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Text('Buscar', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w900)),
      const SizedBox(height: 14),
      TextField(onChanged: (v) => setState(() => _query = v), decoration: InputDecoration(hintText: 'Películas, series, actores o géneros', prefixIcon: const Icon(Icons.search), filled: true, fillColor: const Color(0xFF202020), border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none))),
      const SizedBox(height: 16),
      Expanded(child: ListView(children: _filtered.map((m) => ListTile(
        contentPadding: const EdgeInsets.symmetric(vertical: 5),
        leading: ClipRRect(borderRadius: BorderRadius.circular(5), child: Image.network(m.poster, width: 54, fit: BoxFit.cover, errorBuilder: (_, __, ___) => const Icon(Icons.movie))),
        title: Text(m.title), subtitle: Text('${m.year} · ${m.genre} · ${m.duration}'),
        trailing: const Icon(Icons.play_circle_outline),
        onTap: () => _open(m),
      )).toList())),
    ]),
  );

  Widget _myList() => Padding(padding: const EdgeInsets.all(18), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    const Text('Mi lista', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w900)),
    const SizedBox(height: 14),
    Expanded(child: _saved.isEmpty ? const Center(child: Text('Todavía no has guardado títulos.')) : ListView(children: demoCatalog.where((m) => _saved.contains(m.id)).map((m) => ListTile(title: Text(m.title), subtitle: Text(m.genre), leading: Image.network(m.poster, width: 50, fit: BoxFit.cover), onTap: () => _open(m))).toList())),
  ]));

  Widget _comingSoon() => const Center(child: Padding(padding: EdgeInsets.all(28), child: Column(mainAxisSize: MainAxisSize.min, children: [Icon(Icons.upcoming, size: 54, color: Color(0xFFE50914)), SizedBox(height: 12), Text('Próximamente', style: TextStyle(fontSize: 25, fontWeight: FontWeight.bold)), SizedBox(height: 8), Text('Aquí aparecerán los próximos estrenos que se publiquen en el catálogo.', textAlign: TextAlign.center, style: TextStyle(color: Colors.white70))])));

  Widget _profile() => const Center(child: Column(mainAxisSize: MainAxisSize.min, children: [Icon(Icons.account_circle, size: 70, color: Color(0xFFE50914)), SizedBox(height: 12), Text('Mi LenFlix', style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold)), SizedBox(height: 6), Text('Perfil local de demostración', style: TextStyle(color: Colors.white70)), SizedBox(height: 18), Text('Las cuentas y perfiles sincronizados se conectarán al backend en la siguiente etapa.', textAlign: TextAlign.center)]));
  
  void _open(MediaItem item) => Navigator.push(context, MaterialPageRoute(builder: (_) => DetailScreen(item: item, onPlay: () => _play(item), onSaved: _loadSaved, isSaved: _saved.contains(item.id))));
  void _play(MediaItem item) {\n    if (item.videoUrl == null) {\n      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Este título todavía no tiene una fuente de reproducción autorizada.')));\n      return;\n    }\n    Navigator.push(context, MaterialPageRoute(builder: (_) => PlayerScreen(item: item)));\n  }
}
