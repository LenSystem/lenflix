import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:video_player/video_player.dart';
import '../models/media_item.dart';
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
    final source = widget.item.videoUrl;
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

      final saved = await _store.getProgress(widget.item.id);
      if (saved > 0 && saved < controller.value.duration.inMilliseconds - 3000) {
        await controller.seekTo(Duration(milliseconds: saved));
      }
      controller.addListener(_onVideoChanged);
      setState(() => _ready = true);
      await controller.play();
      _scheduleHide();
      _saveTimer = Timer.periodic(
        const Duration(seconds: 5),
        (_) => _savePosition(),
      );
    } catch (error) {
      if (mounted && controller == _controller) {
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
