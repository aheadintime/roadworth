(() => {
  const workerPath = new URL('push/push_service_worker.js', document.baseURI);
  const workerScope = new URL('push/', document.baseURI).pathname;

  const getRegistration = async () => {
    if (!('serviceWorker' in navigator) || !('PushManager' in window)) {
      throw new Error('This browser does not support web push.');
    }
    return navigator.serviceWorker.register(workerPath, {
      scope: workerScope,
    });
  };

  const decodeApplicationServerKey = (value) => {
    const padding = '='.repeat((4 - (value.length % 4)) % 4);
    const base64 = (value + padding).replace(/-/g, '+').replace(/_/g, '/');
    const raw = atob(base64);
    return Uint8Array.from(raw, (character) => character.charCodeAt(0));
  };

  window.RoadWorthPush = {
    isSupported: () =>
      'serviceWorker' in navigator &&
      'PushManager' in window &&
      'Notification' in window,
    getSubscription: async () => {
      const registration = await getRegistration();
      const subscription = await registration.pushManager.getSubscription();
      return subscription ? JSON.stringify(subscription.toJSON()) : '';
    },
    subscribe: async (publicKey) => {
      const permission =
        Notification.permission === 'granted'
          ? 'granted'
          : await Notification.requestPermission();
      if (permission !== 'granted') {
        throw new Error('Browser notification permission was not granted.');
      }

      const registration = await getRegistration();
      const existing = await registration.pushManager.getSubscription();
      const subscription =
        existing ??
        (await registration.pushManager.subscribe({
          userVisibleOnly: true,
          applicationServerKey: decodeApplicationServerKey(publicKey),
        }));
      return JSON.stringify(subscription.toJSON());
    },
    unsubscribe: async () => {
      const registration = await getRegistration();
      const subscription = await registration.pushManager.getSubscription();
      if (subscription) {
        await subscription.unsubscribe();
      }
    },
  };
})();
