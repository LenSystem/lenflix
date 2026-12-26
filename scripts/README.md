# Herramienta segura para asignar el primer administrador

Ejecuta esta herramienta solamente en un equipo de confianza y con permisos de propietario del proyecto Firebase.

1. Descarga una clave de cuenta de servicio desde Firebase Console > Configuración del proyecto > Cuentas de servicio. Guárdala fuera del repositorio.
2. Instala Node.js y ejecuta `npm install` en esta carpeta.
3. Configura la variable `GOOGLE_APPLICATION_CREDENTIALS` para apuntar al archivo JSON descargado.
4. Busca el UID del usuario en Firebase Authentication.
5. Ejecuta `npm run grant-admin -- UID_DEL_USUARIO`.
6. Cierra sesión y vuelve a entrar en LenFlix Admin.

Nunca subas el JSON de la cuenta de servicio a GitHub, al panel web ni a la aplicación móvil. El panel comprueba el custom claim `admin: true`; Firestore y Storage también lo exigen en sus reglas.
