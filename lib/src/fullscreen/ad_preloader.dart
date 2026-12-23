import 'dart:async';

import 'package:flutter/services.dart';

import '../platform_util.dart';
import '../request_parameters.dart';

enum AdPreloadEvent {
  EXHAUSTED,
  FAILED_TO_PRELOAD,
  PRELOADED,
}

typedef _PreloadListener = void Function(AdPreloadEvent, dynamic);

class _PreloadSubscription {

  final MethodChannel channel;

  _PreloadListener? listener;

  List<MethodCall>? pendingEvents;


  _PreloadSubscription(this.channel);
}

class AdPreloader {

  final MethodChannel _channel;

  final String _channelId;

  Future<void> _pendingOperation = Future<void>.value();

  final Map<String, _PreloadSubscription> _subscriptions = {};


  AdPreloader(this._channelId) : _channel = MethodChannel(_channelId);


  Future<bool> destroy(String adUnitId) async {
    if (!isSupportedPlatform) return false;

    return _enqueue(() async {
      final destroyed = await _channel.invokeMethod<bool>(
        'destroyPreload', {'adUnitId': adUnitId},
      ) ?? false;

      _removeSubscription(adUnitId);

      return destroyed;
    });
  }

  Future<void> destroyAll() async {
    if (!isSupportedPlatform) return;

    await _enqueue(() async {
      await _channel.invokeMethod('destroyAllPreloads');

      for (final adUnitId in _subscriptions.keys.toList()) {
        _removeSubscription(adUnitId);
      }
    });
  }

  Future<int> getNumAdsAvailable(String adUnitId) async {
    if (!isSupportedPlatform) return 0;

    return await _channel.invokeMethod('getNumAdsAvailable', {'adUnitId': adUnitId});
  }

  Future<bool> isAdAvailable(String adUnitId) async {
    return await getNumAdsAvailable(adUnitId) > 0;
  }

  Future<bool> pollAd(String adUnitId) async {
    if (!isSupportedPlatform) return false;

    return await _channel.invokeMethod('pollAd', {'adUnitId': adUnitId});
  }

  Future<bool> start(
    String adUnitId, {
    int bufferSize = 1,
    void Function(AdPreloadEvent, dynamic)? listener,
    RequestParameters? requestParameters
  }) async {
    if (!isSupportedPlatform) return false;

    return _enqueue(() async {
      final existing = _subscriptions[adUnitId];
      final subscription = existing ?? _subscribe(adUnitId);
      final pendingEvents = <MethodCall>[];

      subscription.pendingEvents = pendingEvents;

      var started = false;

      try {
        started = await _channel.invokeMethod<bool>('startPreload', {
          'adUnitId':          adUnitId,
          'bufferSize':        bufferSize,
          'requestParameters': requestParameters?.toMap,
        }) ?? false;

        if (started) subscription.listener = listener;

        return started;
      } finally {
        subscription.pendingEvents = null;

        if (!started && existing == null) {
          _removeSubscription(adUnitId);
        }

        final activeListener = subscription.listener;

        for (final event in pendingEvents) {
          scheduleMicrotask(() => _handleEvent(event, activeListener));
        }
      }
    });
  }

  Future<T> _enqueue<T>(Future<T> Function() operation) {
    final result = _pendingOperation.then((_) => operation());

    _pendingOperation = result.then<void>(
      (_) {},
      onError: (Object _, StackTrace __) {},
    );

    return result;
  }

  _PreloadSubscription _subscribe(String adUnitId) {
    final subscription = _PreloadSubscription(
      MethodChannel('${_channelId}Preloader_$adUnitId'),
    );

    subscription.channel.setMethodCallHandler((call) async {
      final pendingEvents = subscription.pendingEvents;

      if (pendingEvents != null) {
        pendingEvents.add(call);
      } else {
        _handleEvent(call, subscription.listener);
      }

      return true;
    });

    _subscriptions[adUnitId] = subscription;

    return subscription;
  }

  void _removeSubscription(String adUnitId) {
    _subscriptions.remove(adUnitId)?.channel.setMethodCallHandler(null);
  }


  void _handleEvent(MethodCall call, _PreloadListener? listener) {
    switch (call.method) {
    case "exhausted":
      listener?.call(AdPreloadEvent.EXHAUSTED, call.arguments);
      break;

    case "failedToPreload":
      listener?.call(AdPreloadEvent.FAILED_TO_PRELOAD, call.arguments);
      break;

    case "preloaded":
      listener?.call(AdPreloadEvent.PRELOADED, call.arguments);
      break;
    }
  }
}
