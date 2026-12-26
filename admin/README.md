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
