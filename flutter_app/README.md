# LenFlix — aplicación Flutter

Proyecto móvil Flutter/Dart para Android e iOS. La interfaz usa una identidad propia: fondo negro, rojo LenFlix, tipografía moderna, portada destacada, carruseles horizontales y navegación inferior.

## Ejecutar en un equipo con Flutter
```bash
cd flutter_app
flutter pub get
flutter run
```

## Lo implementado en el cliente
- Inicio cinematográfico y navegación inferior.
- Carruseles horizontales y fichas de títulos.
- Búsqueda local por título, género y reparto.
- Mi lista persistente en el dispositivo.
- Reproductor de red con pausa, reanudación, salto de 10 segundos, barra de progreso, pantalla horizontal, carga y error.
- Guardado local del punto de reproducción y restauración al volver a abrir un título.
- Diseño adaptable del área destacada a pantallas más anchas.

## Catálogo de demostración y derechos
Big Buck Bunny es una obra de Blender Foundation distribuida bajo CC BY 3.0. El resto de las fichas son ejemplos de catálogo sin fuente de vídeo. No se deben añadir enlaces de películas comerciales sin autorización. El reproductor no inventa fuentes para los títulos sin vídeo.

## Estado que aún requiere servicios externos y pruebas
No está terminado el backend de producción: Firebase Authentication, registro y recuperación de contraseña, perfiles múltiples, Firestore, Storage, sincronización entre dispositivos, catálogo remoto y panel administrativo. Tampoco están implementadas descargas ni selección de audio/subtítulos/calidad. La reproducción depende de las pistas que ofrezca cada stream.

## Conectar Firebase
1. Crea un proyecto en Firebase Console.
2. Instala FlutterFire CLI y ejecuta `flutterfire configure` dentro de `flutter_app`.
3. Añade las configuraciones nativas generadas para Android e iOS.
4. Activa Authentication, Cloud Firestore y Storage.
5. Configura las reglas de seguridad incluidas como punto de partida y revisa los permisos antes de publicar.
6. No subas claves privadas ni credenciales de servicio al repositorio.

## Compilación
- Android: `flutter build apk --release` o `flutter build appbundle --release`.
- iOS: requiere macOS y Xcode; ejecuta `flutter build ios --release` y configura firma/perfil de distribución.

Esta revisión todavía no se ha compilado ni probado en dispositivos porque el entorno de edición no dispone de Flutter/Dart ni de las credenciales Firebase. No se debe considerar lista para publicar hasta completar esas comprobaciones.
\n## Cuentas y perfiles Firebase\nEl cliente ya incluye pantallas de registro, inicio de sesión, recuperación de contraseña y selector de perfiles cuando Firebase está conectado. Para activarlo:\n\n1. Crea un proyecto en Firebase Console y registra las apps Android e iOS con los identificadores de paquete que elijas.\n2. Instala FlutterFire CLI y ejecuta `flutterfire configure` desde `flutter_app`. Añade los archivos nativos de configuración que genera Firebase (no compartas credenciales privadas).\n3. En Firebase Authentication activa el proveedor Correo/Contraseña.\n4. Crea Firestore y publica `firestore.rules`.\n5. Reinicia la aplicación. Sin configuración Firebase, la aplicación permanece en modo local y las cuentas no estarán disponibles.\n\nLa sincronización de lista/progreso y la asignación segura de administradores aún requieren completar la siguiente fase de backend.\n