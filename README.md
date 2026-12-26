# LenFlix

LenFlix es un proyecto de streaming con identidad propia, inspirado en patrones de navegación de plataformas de entretenimiento.

## Proyecto móvil Flutter
El código de Android/iOS está en [`flutter_app/`](./flutter_app/).

- Inicio cinematográfico con carruseles y portada destacada.
- Búsqueda y fichas de películas/series.
- Reproductor con controles y progreso.
- Mi lista e historial local por perfil.
- Firebase Authentication, perfiles y sincronización Firestore preparados para activarse con la configuración del propietario.
- Catálogo remoto y episodios de series desde Firestore.

Lee [`flutter_app/README.md`](./flutter_app/README.md) para instalar y configurar Firebase.

## Panel administrativo
El panel está en [`admin/`](./admin/). Permite gestionar películas, series, temporadas, episodios, imágenes, categorías y fuentes de reproducción autorizadas. Consulta [`admin/README.md`](./admin/README.md).

Para activar el acceso administrativo se requiere una cuenta Firebase con el custom claim `admin: true`. El procedimiento está en [`scripts/README.md`](./scripts/README.md).

## Catálogo automático
La tarea `LenFlix · Actualización automática del catálogo` consulta TMDB diariamente y actualiza fichas de películas y series en Firestore. Importa metadatos e imágenes, no películas ni streams. Para activarla configura los secretos `TMDB_READ_ACCESS_TOKEN` y `FIREBASE_SERVICE_ACCOUNT_JSON` en GitHub Actions siguiendo [`admin/README.md`](./admin/README.md).

## Contenido
El catálogo de demostración contiene fichas de ejemplo y un vídeo de Blender Foundation distribuido bajo CC BY 3.0. Añade únicamente contenido propio, de dominio público o autorizado para su distribución.

## Estado de la entrega
El código base y los flujos de compilación automatizada están en el repositorio. La publicación real requiere completar la configuración de Firebase, verificar permisos, ejecutar pruebas en dispositivos y firmar las aplicaciones para distribución. No se incluyen credenciales privadas.

## Configurar Firebase en las compilaciones
En GitHub: Settings → Secrets and variables → Actions → pestaña **Variables**. Crea `FIREBASE_API_KEY`, `FIREBASE_PROJECT_ID`, `FIREBASE_SENDER_ID`, `FIREBASE_WEB_APP_ID`, `FIREBASE_ANDROID_APP_ID` y `FIREBASE_IOS_APP_ID` con los valores de Firebase Console → Configuración del proyecto. Son valores públicos; la protección está en las reglas de Firestore. La cuenta de servicio y el token de TMDB van como **Secrets**, nunca como variables.

El panel usa los mismos valores en `admin/firebase-config.js`.

## Límites conocidos del reproductor
- HLS depende del soporte del navegador; pruébalo en los equipos que te interesen.
- La calidad manual aparece solo en listas maestras HLS con audio incluido.
- Los episodios usan una sola fuente.
