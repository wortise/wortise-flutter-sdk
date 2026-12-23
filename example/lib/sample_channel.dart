import 'package:flutter/services.dart';

typedef AdvertisingId = ({String? id, String detail});

abstract final class SampleChannel {
  static const _channel = MethodChannel('wortise_example');

  static Future<AdvertisingId> getAdvertisingId() async {
    final values = await _channel.invokeMapMethod<String, String?>(
      'getAdvertisingId',
    );

    return (id: values?['id'], detail: values?['detail'] ?? '');
  }

  static Future<void> openAdInspector() =>
      _channel.invokeMethod('openAdInspector');

  static Future<void> requestPermissions() =>
      _channel.invokeMethod('requestPermissions');
}
