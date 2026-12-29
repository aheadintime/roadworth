class WebPushService {
  const WebPushService();

  bool get isSupported => false;

  Future<Map<String, dynamic>?> getSubscription() async => null;

  Future<Map<String, dynamic>> subscribe(String publicKey) =>
      Future.error(UnsupportedError('Web push is only supported in browsers.'));

  Future<void> unsubscribe() =>
      Future.error(UnsupportedError('Web push is only supported in browsers.'));
}
