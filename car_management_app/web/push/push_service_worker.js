self.addEventListener('push', (event) => {
  const payload = event.data ? event.data.json() : {};
  const title = payload.title || 'RoadWorth';
  const defaultAppUrl = new URL('../', self.registration.scope).href;
  const targetUrl = payload.url || defaultAppUrl;

  event.waitUntil(
    self.registration.showNotification(title, {
      body: payload.body || '',
      icon: new URL('../icons/Icon-192.png', self.registration.scope).href,
      badge: new URL('../icons/Icon-192.png', self.registration.scope).href,
      tag: payload.tag || 'roadworth-reminder',
      data: { url: targetUrl },
    }),
  );
});

self.addEventListener('notificationclick', (event) => {
  event.notification.close();
  const targetUrl = event.notification.data?.url || self.registration.scope;

  event.waitUntil(
    (async () => {
      const clients = await self.clients.matchAll({
        type: 'window',
        includeUncontrolled: true,
      });
      for (const client of clients) {
        if (client.url.startsWith(new URL('../', self.registration.scope).href)) {
          await client.focus();
          return;
        }
      }
      await self.clients.openWindow(targetUrl);
    })(),
  );
});
