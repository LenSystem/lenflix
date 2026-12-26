import admin from 'firebase-admin';

const uid = process.argv[2];
if (!uid) {
  console.error('Uso: node grant-admin.mjs FIREBASE_AUTH_UID');
  process.exit(1);
}

admin.initializeApp({ credential: admin.credential.applicationDefault() });
const auth = admin.auth();
const user = await auth.getUser(uid);
await auth.setCustomUserClaims(uid, { ...(user.customClaims ?? {}), admin: true });
console.log(`Permiso de administrador asignado a ${user.email ?? uid}. Cierra sesión y vuelve a entrar para renovar el token.`);
await admin.app().delete();
