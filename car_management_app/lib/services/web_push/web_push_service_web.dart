import 'dart:convert';
import 'dart:js_interop';

@JS('RoadWorthPush.isSupported')
external JSBoolean _isSupported();

@JS('RoadWorthPush.getSubscription')
external JSPromise<JSString> _getSubscription();

@JS('RoadWorthPush.subscribe')
external JSPromise<JSString> _subscribe(JSString publicKey);

@JS('RoadWorthPush.unsubscribe')
external JSPromise<JSString> _unsubscribe();

class WebPushService {
  const WebPushService();

  bool get isSupported => _isSupported().toDart;

  Future<Map<String, dynamic>?> getSubscription() async {
    final json = (await _getSubscription().toDart).toDart;
    if (json.isEmpty) {
      return null;
    }
    return (jsonDecode(json) as Map).cast<String, dynamic>();
  }

  Future<Map<String, dynamic>> subscribe(String publicKey) async {
    final json = (await _subscribe(publicKey.toJS).toDart).toDart;
    return (jsonDecode(json) as Map).cast<String, dynamic>();
  }

  Future<void> unsubscribe() async {
    await _unsubscribe().toDart;
  }
}
