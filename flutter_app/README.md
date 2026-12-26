# LenFlix — aplicación Flutter

Este directorio contiene el proyecto móvil Flutter/Dart para Android, iOS y (si se habilita) web.

## Requisitos
- Flutter estable y Dart incluidos en Flutter.
- Android Studio para compilar Android.
- macOS + Xcode para compilar iOS (no es posible generar un IPA firmado desde Windows/Linux).
- Conexión a internet para cargar el catálogo de prueba y los vídeos.

## Ejecutar
```bash
cd flutter_app
flutter pub get
flutter run
```

## Catálogo y vídeo de prueba
El catálogo actual está marcado como demostración. Big Buck Bunny es una obra de Blender Foundation publicada bajo CC BY 3.0. Antes de distribuir cualquier otro contenido, verifica y conserva su licencia y atribución. No se incluyen películas comerciales ni enlaces de streaming no autorizados.

## Estado de esta etapa
Implementado en el cliente: identidad LenFlix, inicio con carruseles, navegación inferior, búsqueda local, fichas de títulos, Mi lista persistente en el dispositivo y reproductor de vídeo de red con controles básicos y modo horizontal.

Pendiente de integración y pruebas antes de producción: Firebase Authentication, perfiles múltiples, Firestore y reglas de seguridad, sincronización entre dispositivos, almacenamiento de portadas, progreso sincronizado, catálogo administrable y panel web, temporadas/episodios, selección de audio/subtítulos/calidad (depende de las pistas ofrecidas por cada stream), descargas con derechos y compilaciones firmadas.

## Backend Firebase (siguiente etapa)
1. Crea un proyecto en Firebase Console.
2. Instala FlutterFire CLI y ejecuta `flutterfire configure` dentro de `flutter_app`.
3. Activa Authentication (correo/contraseña), Cloud Firestore y Storage.
4. Añade las reglas de seguridad y los índices antes de publicar.
5. No subas archivos de claves privadas ni credenciales de servicio al repositorio.

La app de esta primera entrega funciona sin credenciales Firebase; Mi lista se guarda localmente y todavía no se sincroniza.
