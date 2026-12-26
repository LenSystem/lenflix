import 'package:web/web.dart' as web;

const canToggleFullscreen = true;

void toggleFullscreen() {
  try {
    if (web.document.fullscreenElement == null) {
      web.document.documentElement?.requestFullscreen();
    } else {
      web.document.exitFullscreen();
    }
  } catch (_) {
    // Safari en iPhone no permite pantalla completa de la página.
  }
}
