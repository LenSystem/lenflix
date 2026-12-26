import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:video_player/video_player.dart';
import '../models/media_item.dart';

class PlayerScreen extends StatefulWidget {
  const PlayerScreen({super.key, required this.item});
  final MediaItem item;
  @override
  State<PlayerScreen> createState() => _PlayerScreenState();
}
class _PlayerScreenState extends State<PlayerScreen> {
  late final VideoPlayerController _controller;
  bool _ready = false;
  String? _error;
  @override
  void initState() {
    super.initState();
    SystemChrome.setPreferredOrientations([DeviceOrientation.landscapeLeft, DeviceOrientation.landscapeRight]);
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    _controller = VideoPlayerController.networkUrl(Uri.parse(widget.item.videoUrl!))
      ..initialize().then((_) { if (mounted) setState(() => _ready = true); }).catchError((Object e) { if (mounted) setState(() => _error = 'No se pudo cargar el vídeo. Comprueba tu conexión e inténtalo de nuevo.'); });
  }
  @override
  void dispose() {
    _controller.dispose();
    SystemChrome.setPreferredOrientations(DeviceOrientation.values);
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    super.dispose();
  }
  void _seek(int seconds) {
    final p = _controller.value.position + Duration(seconds: seconds);
    _controller.seekTo(p < Duration.zero ? Duration.zero : p);
  }
  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: Colors.black,
    body: Center(child: _error != null ? Column(mainAxisSize: MainAxisSize.min, children: [const Icon(Icons.wifi_off, size: 45), const SizedBox(height: 12), Text(_error!, textAlign: TextAlign.center), TextButton(onPressed: () { setState(() { _error = null; _ready = false; }); _controller.initialize().then((_) { if (mounted) setState(() => _ready = true); }).catchError((_) { if (mounted) setState(() => _error = 'No se pudo cargar el vídeo.'); }); }, child: const Text('Reintentar')]) : !_ready ? const CircularProgressIndicator(color: Color(0xFFE50914)) : GestureDetector(
      onTap: () => setState(() {}),
      child: Stack(alignment: Alignment.center, children: [
        AspectRatio(aspectRatio: _controller.value.aspectRatio, child: VideoPlayer(_controller)),
        Positioned(top: 12, left: 12, child: IconButton(onPressed: () => Navigator.pop(context), icon: const Icon(Icons.close))),
        Positioned(bottom: 10, left: 18, right: 18, child: Column(children: [
          Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            IconButton(onPressed: () => _seek(-10), icon: const Icon(Icons.replay_10, size: 36)),
            IconButton(onPressed: () => setState(() => _controller.value.isPlaying ? _controller.pause() : _controller.play()), icon: Icon(_controller.value.isPlaying ? Icons.pause_circle : Icons.play_circle, size: 54)),
            IconButton(onPressed: () => _seek(10), icon: const Icon(Icons.forward_10, size: 36)),
          ]),
          VideoProgressIndicator(_controller, allowScrubbing: true, colors: const VideoProgressColors(playedColor: Color(0xFFE50914), bufferedColor: Colors.white38, backgroundColor: Colors.white24)),
          const SizedBox(height: 5),
          Row(children: [Expanded(child: Text(widget.item.title, style: const TextStyle(fontWeight: FontWeight.bold))), Text('${_controller.value.position.inMinutes}:${(_controller.value.position.inSeconds % 60).toString().padLeft(2, '0')}')]),
        ])),
      ]),
    )),
  );
}
