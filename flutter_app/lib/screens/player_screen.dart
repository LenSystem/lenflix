import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:video_player/video_player.dart';
import '../models/media_item.dart';
import '../models/video_source.dart';
import '../services/fullscreen_stub.dart'
    if (dart.library.js_interop) '../services/fullscreen_web.dart';
import '../services/hls_variants.dart';
import '../services/watchlist_store.dart';

class PlayerScreen extends StatefulWidget {
  const PlayerScreen({super.key, required this.item});
  final MediaItem item;

  @override
  State<PlayerScreen> createState() => _PlayerScreenState();
}

class _PlayerScreenState extends State<PlayerScreen> {
  late VideoPlayerController _controller;
  final _store = WatchlistStore();
  bool _hasController = false;
  bool _ready = false;
  bool _showControls = true;
  bool _busy = false;
  String? _error;
  Timer? _hideTimer;
  Timer? _saveTimer;
  double _volume = 1;
  late final List<VideoSource> _sources = widget.item.sources.isNotEmpty
      ? widget.item.sources
      : [
          if (widget.item.videoUrl != null)
            VideoSource(name: 'Principal', url: widget.item.videoUrl!),
        ];
  int _sourceIndex = 0;
  List<VideoSource> _qualities = const [];
  String? _qualityUrl;
  int _resumeMs = 0;

  @override
  void initState() {
    super.initState();
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    _initialize();
  }

  Future<void> _initialize() async {
    final source = _qualityUrl ??
        (_sources.isEmpty ? null : _sources[_sourceIndex].url);
    if (source == null || source.trim().isEmpty) {
      if (mounted) setState(() => _error = 'Esta película todavía no tiene una fuente de reproducción configurada.');
      return;
    }

    _saveTimer?.cancel();
    if (_hasController) {
      _controller.removeListener(_onVideoChanged);
      await _controller.dispose();
    }

    final controller = VideoPlayerController.networkUrl(Uri.parse(source));
    _controller = controller;
    _hasController = true;
    if (mounted) {
      setState(() {
        _ready = false;
        _busy = false;
        _error = null;
      });
    }

    try {
      await controller.initialize();
      if (!mounted || controller != _controller) return;

      final saved = _resumeMs > 0
          ? _resumeMs
          : await _store.getProgress(widget.item.id);
      if (saved > 0 && saved < controller.value.duration.inMilliseconds - 3000) {
        await controller.seekTo(Duration(milliseconds: saved));
      }
      if (!mounted || controller != _controller) return;
      await controller.setVolume(_volume);
      controller.addListener(_onVideoChanged);
      setState(() => _ready = true);
      await controller.play();
      _scheduleHide();
      _saveTimer = Timer.periodic(
        const Duration(seconds: 5),
        (_) => _savePosition(),
      );
      if (_qualityUrl == null) {
        final url = _sources[_sourceIndex].url;
        final found = await loadHlsVariants(url);
        if (mounted && controller == _controller) {
          setState(() => _qualities = found);
        }
      }
    } catch (error) {
      if (mounted && controller == _controller) {
        // Si una fuente falla, se prueba automáticamente la siguiente.
        if (_qualityUrl != null) {
          _qualityUrl = null;
          await _initialize();
          return;
        }
        if (_sourceIndex < _sources.length - 1) {
          _sourceIndex++;
          await _initialize();
          return;
        }
        final detail = controller.value.errorDescription;
        setState(() {
          _error = detail == null || detail.isEmpty
              ? 'No se pudo abrir esta fuente externa. Comprueba que sea un enlace directo MP4 o HLS, que el servidor permita la reproducción y que el formato sea compatible.'
              : 'No se pudo reproducir esta fuente: $detail';
        });
      }
    }
  }

  void _onVideoChanged() {
    if (!mounted || !_hasController || !_controller.value.isInitialized) return;
    final value = _controller.value;
    if (value.hasError) {
      setState(() => _error = value.errorDescription ?? 'La fuente externa presentó un error de reproducción.');
    }
    if (value.isBuffering != _busy) setState(() => _busy = value.isBuffering);
    if (value.position >= value.duration && value.duration > Duration.zero) {
      _savePosition();
    }
  }

  Future<void> _savePosition() async {
    if (_hasController && _controller.value.isInitialized) {
      await _store.saveProgress(widget.item.id, _controller.value.position.inMilliseconds);
    }
  }

  Future<void> _switchTo({int? source, String? qualityUrl}) async {
    if (_hasController && _controller.value.isInitialized) {
      _resumeMs = _controller.value.position.inMilliseconds;
    }
    if (source != null) {
      _sourceIndex = source;
      _qualities = const [];
    }
    _qualityUrl = qualityUrl;
    await _initialize();
  }

  Future<void> _setVolume(double value) async {
    setState(() => _volume = value);
    await _controller.setVolume(value);
    _scheduleHide();
  }

  void _scheduleHide() {
    _hideTimer?.cancel();
    _hideTimer = Timer(const Duration(seconds: 4), () {
      if (mounted && _hasController && _controller.value.isPlaying) {
        setState(() => _showControls = false);
      }
    });
  }

  void _toggleControls() {
    setState(() => _showControls = !_showControls);
    if (_showControls) _scheduleHide();
  }

  Future<void> _seek(int seconds) async {
    if (!_hasController || !_controller.value.isInitialized) return;
    final next = _controller.value.position + Duration(seconds: seconds);
    final duration = _controller.value.duration;
    final bounded = next < Duration.zero
        ? Duration.zero
        : (next > duration ? duration : next);
    await _controller.seekTo(bounded);
    _scheduleHide();
  }

  @override
  void dispose() {
    _savePosition();
    _hideTimer?.cancel();
    _saveTimer?.cancel();
    if (_hasController) {
      _controller.removeListener(_onVideoChanged);
      _controller.dispose();
    }
    SystemChrome.setPreferredOrientations(DeviceOrientation.values);
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    super.dispose();
  }

  String _time(Duration value) {
    final h = value.inHours;
    final m = value.inMinutes.remainder(60).toString().padLeft(2, '0');
    final s = value.inSeconds.remainder(60).toString().padLeft(2, '0');
    return h > 0 ? '$h:$m:$s' : '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Center(
        child: _error != null
            ? _errorView()
            : !_ready
                ? const CircularProgressIndicator(color: Color(0xFFE50914))
                : GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: _toggleControls,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        Center(
                          child: AspectRatio(
                            aspectRatio: _controller.value.aspectRatio,
                            child: VideoPlayer(_controller),
                          ),
                        ),
                        if (_busy)
                          const CircularProgressIndicator(color: Color(0xFFE50914)),
                        if (_showControls) _controls(),
                      ],
                    ),
                  ),
      ),
    );
  }

  Widget _errorView() => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.wifi_off, size: 48, color: Colors.white70),
            const SizedBox(height: 12),
            Text(_error!, textAlign: TextAlign.center),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: _initialize,
              child: const Text('Volver a intentar'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Volver'),
            ),
          ],
        ),
      );

  Widget _controls() {
    final value = _controller.value;
    return Positioned.fill(
      child: Container(
        color: const Color(0x55000000),
        child: Column(
          children: [
            Align(
              alignment: Alignment.topLeft,
              child: IconButton(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.close, color: Colors.white, size: 30),
              ),
            ),
            const Spacer(),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButton(
                  onPressed: () => _seek(-10),
                  icon: const Icon(Icons.replay_10, color: Colors.white, size: 42),
                ),
                const SizedBox(width: 28),
                IconButton(
                  onPressed: () {
                    setState(() => value.isPlaying ? _controller.pause() : _controller.play());
                    _scheduleHide();
                  },
                  icon: Icon(
                    value.isPlaying ? Icons.pause_circle_filled : Icons.play_circle_fill,
                    color: Colors.white,
                    size: 62,
                  ),
                ),
                const SizedBox(width: 28),
                IconButton(
                  onPressed: () => _seek(10),
                  icon: const Icon(Icons.forward_10, color: Colors.white, size: 42),
                ),
              ],
            ),
            const Spacer(),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 14),
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          widget.item.title,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                      Text(
                        '${_time(value.position)} / ${_time(value.duration)}',
                        style: const TextStyle(fontSize: 12, color: Colors.white70),
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      IconButton(
                        tooltip: 'Silenciar',
                        onPressed: () => _setVolume(_volume == 0 ? 1 : 0),
                        icon: Icon(_volume == 0 ? Icons.volume_off : Icons.volume_up,
                            color: Colors.white),
                      ),
                      SizedBox(
                        width: 130,
                        child: Slider(value: _volume, onChanged: _setVolume),
                      ),
                      const Spacer(),
                      if (_qualities.length > 1)
                        PopupMenuButton<String>(
                          tooltip: 'Calidad',
                          icon: const Icon(Icons.high_quality, color: Colors.white),
                          onSelected: (url) => _switchTo(
                              qualityUrl: url.isEmpty ? null : url),
                          itemBuilder: (_) => [
                            const PopupMenuItem(value: '', child: Text('Automática')),
                            for (final q in _qualities)
                              PopupMenuItem(value: q.url, child: Text(q.name)),
                          ],
                        ),
                      if (_sources.length > 1)
                        PopupMenuButton<int>(
                          tooltip: 'Fuente',
                          icon: const Icon(Icons.dns, color: Colors.white),
                          onSelected: (i) => _switchTo(source: i),
                          itemBuilder: (_) => [
                            for (var i = 0; i < _sources.length; i++)
                              CheckedPopupMenuItem(
                                value: i,
                                checked: i == _sourceIndex,
                                child: Text(_sources[i].name),
                              ),
                          ],
                        ),
                      if (canToggleFullscreen)
                        const IconButton(
                          tooltip: 'Pantalla completa',
                          onPressed: toggleFullscreen,
                          icon: Icon(Icons.fullscreen, color: Colors.white),
                        ),
                    ],
                  ),
                  VideoProgressIndicator(
                    _controller,
                    allowScrubbing: true,
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    colors: const VideoProgressColors(
                      playedColor: Color(0xFFE50914),
                      bufferedColor: Colors.white38,
                      backgroundColor: Colors.white24,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
