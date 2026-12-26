# LenFlix Admin

Panel web para gestionar el catálogo de LenFlix con Firebase Authentication, Cloud Firestore y Cloud Storage.

## Configuración única
1. Crea/usa el mismo proyecto Firebase que utilizará la aplicación móvil.
2. Registra una aplicación web en Firebase Console.
3. Copia los valores de configuración web en `firebase-config.js`.
4. Activa Authentication con Correo/Contraseña, Firestore y Storage.
5. Publica `../flutter_app/firestore.rules` y `../flutter_app/storage.rules`.
6. Autoriza la cuenta administradora mediante el procedimiento de `../scripts/grant-admin.mjs`.
7. Sirve esta carpeta desde Firebase Hosting o un servidor HTTPS estático. No abras el HTML como archivo local (`file://`).

## Funciones
- Inicio de sesión Firebase.
- Rechazo de cuentas sin el custom claim `admin: true`.
- Alta, edición y eliminación de películas/series.
- Metadatos, categorías, reparto, idiomas, subtítulos y enlaces de reproducción.
- Subida de portadas e imágenes de fondo a Firebase Storage.
- Marcado de contenido destacado y publicado.
- Creación de temporadas y episodios con descripción, duración, imagen y URL autorizada.

## Importante
Los enlaces de reproducción deben ser de contenido propio, de dominio público o con autorización de distribución. El panel no obtiene ni desbloquea películas comerciales.
La configuración de Firebase del panel es pública por diseño, pero la seguridad depende de las reglas y del control de acceso del servidor. Nunca publiques archivos de cuenta de servicio.


## Fuentes externas de reproducción

En el campo **URL externa autorizada del vídeo** pega una dirección HTTPS directa a un archivo MP4 compatible o a un manifiesto HLS (.m3u8). La app consulta Firestore en tiempo real, por lo que publicar, editar o cambiar la fuente de un título se refleja en el catálogo sin reconstruir la aplicación.

Requisitos del servidor de vídeo:
- Debe permitir la reproducción y distribución del contenido desde LenFlix.
- Debe responder por HTTPS y entregar el archivo/manifiesto directamente, no una página HTML de un reproductor.
- Para LenFlix Web, debe permitir CORS desde el dominio donde se aloja LenFlix.
- Para MP4, se recomienda vídeo H.264 y audio AAC; el servidor debe admitir solicitudes de rango (HTTP Range) para búsqueda y avance.
- La URL debe ser accesible para el reproductor sin iniciar sesión en una web externa ni superar DRM. El cliente actual no envía cabeceras de autenticación personalizadas.
- HLS depende del soporte del navegador/dispositivo. En iPhone suele estar disponible de forma nativa; algunos navegadores de escritorio pueden requerir un reproductor HLS adicional.

No pegues enlaces de páginas de Netflix, HBO u otros servicios protegidos: no son URLs directas de vídeo y su DRM no se puede reproducir dentro de LenFlix. Usa integraciones oficiales autorizadas o enlaces de contenido que tengas derecho a distribuir.


## Catálogo automático de estrenos y series

LenFlix incluye una tarea programada que consulta diariamente la API oficial de TMDB y sincroniza películas en cartelera, próximos estrenos, populares, series en emisión y series populares con Firestore. Importa fichas y metadatos (título, sinopsis, año, género, puntuación y arte gráfico); **no descarga ni proporciona archivos de vídeo**. Los registros nuevos aparecen como fichas de catálogo sin reproducción hasta que se añada una fuente autorizada desde el panel.

### Activación (una sola vez)

1. Solicita tu API Read Access Token en [TMDB](https://www.themoviedb.org/settings/api). Consulta la [documentación oficial](https://developer.themoviedb.org/docs/authentication-application).
2. En GitHub abre el repositorio LenSystem/lenflix → Settings → Secrets and variables → Actions → New repository secret.
3. Crea el secreto `TMDB_READ_ACCESS_TOKEN` con el token de lectura de TMDB.
4. Crea el secreto `FIREBASE_SERVICE_ACCOUNT_JSON` con el contenido completo del JSON de una cuenta de servicio del mismo proyecto Firebase que usa LenFlix. Esa cuenta debe poder escribir en Firestore.
5. Abre Actions → “LenFlix · Actualización automática del catálogo” → Run workflow para la primera sincronización. Después se ejecuta diariamente a las 08:23 UTC.

No guardes ninguno de esos secretos en archivos del repositorio ni en el código de la app. Si no se configuran ambos secretos, la tarea se detendrá con un error claro y no modificará el catálogo.

TMDB exige atribución visible y no certifica ni respalda LenFlix. Su API gratuita es para usos no comerciales; para uso comercial hay que gestionar una licencia con TMDB. Este producto utiliza la API de TMDB, pero no está respaldado ni certificado por TMDB.

### Qué se actualiza y qué no

- Se actualizan automáticamente fichas y metadatos de películas y series desde TMDB.
- Los datos manuales de reproducción, publicación y destacados existentes se conservan.
- Los títulos nuevos se publican como fichas de catálogo, pero no tienen vídeo asignado.
- Para reproducir dentro de LenFlix, el administrador debe añadir una URL directa MP4/HLS de contenido propio, de dominio público o licenciado. Una página de Netflix/HBO o el registro de una película en TMDB no es un archivo de vídeo ni concede derechos de reproducción.
