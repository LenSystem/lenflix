// Reemplaza al service worker de la web HTML anterior: borra su caché y se retira.
self.addEventListener('install', () => self.skipWaiting());
self.addEventListener('activate', (event) => event.waitUntil((async () => {
  const keys = await caches.keys();
  await Promise.all(keys.filter((k) => k.startsWith('lenflix-')).map((k) => caches.delete(k)));
  await self.registration.unregister();
  const windows = await self.clients.matchAll({ type: 'window' });
  windows.forEach((client) => client.navigate(client.url));
})()));
