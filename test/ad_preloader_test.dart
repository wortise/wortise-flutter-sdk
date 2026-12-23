import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wortise/src/fullscreen/ad_preloader.dart';

const _channelName = 'test/interstitial';
const _codec = StandardMethodCodec();

class _FakePreloader {
  final Set<String> active = {};

  final List<String> calls = [];

  bool failNextStart = false;

  Future<void> Function(String, bool)? onStart;

  Future<dynamic> handle(MethodCall call) async {
    final id = (call.arguments as Map?)?['adUnitId'] as String?;

    calls.add(call.method);

    switch (call.method) {
      case 'startPreload':
        if (failNextStart) {
          failNextStart = false;

          throw PlatformException(code: 'START_FAILED');
        }

        final started = active.add(id!);

        await onStart?.call(id, started);

        return started;

      case 'destroyPreload':
        return active.remove(id);

      case 'destroyAllPreloads':
        active.clear();

        return null;

      case 'getNumAdsAvailable':
        return active.contains(id) ? 1 : 0;

      case 'pollAd':
        return active.contains(id);

      default:
        throw MissingPluginException();
    }
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  late _FakePreloader native;
  late AdPreloader preloader;

  Future<ByteData?> sendEvent(String id, String method) {
    return messenger.handlePlatformMessage(
      '${_channelName}Preloader_$id',
      _codec.encodeMethodCall(MethodCall(method)),
      null,
    );
  }

  setUp(() {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    native = _FakePreloader();
    preloader = AdPreloader(_channelName);

    messenger.setMockMethodCallHandler(
        const MethodChannel(_channelName), native.handle);
  });

  tearDown(() async {
    await preloader.destroyAll();

    messenger.setMockMethodCallHandler(const MethodChannel(_channelName), null);

    debugDefaultTargetPlatformOverride = null;
  });

  test(
      'duplicate starts preserve the original listener, including a null replacement',
      () async {
    final first = <AdPreloadEvent>[];
    final second = <AdPreloadEvent>[];

    expect(await preloader.start('a', listener: (event, _) => first.add(event)),
        isTrue);
    expect(
        await preloader.start('a', listener: (event, _) => second.add(event)),
        isFalse);
    expect(await preloader.start('a'), isFalse);

    await sendEvent('a', 'preloaded');

    expect(first, [AdPreloadEvent.PRELOADED]);
    expect(second, isEmpty);
  });

  test('events before the start response use the accepted listener', () async {
    final entered = Completer<void>();
    final events = <AdPreloadEvent>[];
    final release = Completer<void>();

    native.onStart = (_, __) async {
      entered.complete();

      await release.future;
    };

    final start =
        preloader.start('a', listener: (event, _) => events.add(event));

    await entered.future;
    await sendEvent('a', 'preloaded');

    expect(events, isEmpty);

    release.complete();

    expect(await start, isTrue);

    await Future<void>.delayed(Duration.zero);

    expect(events, [AdPreloadEvent.PRELOADED]);
  });

  test('events during a rejected start use the original listener', () async {
    final first = <AdPreloadEvent>[];
    final second = <AdPreloadEvent>[];

    await preloader.start('a', listener: (event, _) => first.add(event));

    final entered = Completer<void>();
    final release = Completer<void>();

    native.onStart = (_, __) async {
      entered.complete();

      await release.future;
    };

    final start =
        preloader.start('a', listener: (event, _) => second.add(event));

    await entered.future;
    await sendEvent('a', 'exhausted');

    release.complete();

    expect(await start, isFalse);

    await Future<void>.delayed(Duration.zero);

    expect(first, [AdPreloadEvent.EXHAUSTED]);
    expect(second, isEmpty);
  });

  test('concurrent starts are ordered and keep the accepted listener',
      () async {
    final first = <AdPreloadEvent>[];
    final second = <AdPreloadEvent>[];

    final results = await Future.wait([
      preloader.start('a', listener: (event, _) => first.add(event)),
      preloader.start('a', listener: (event, _) => second.add(event)),
    ]);

    expect(results, [true, false]);
    await sendEvent('a', 'failedToPreload');

    expect(first, [AdPreloadEvent.FAILED_TO_PRELOAD]);
    expect(second, isEmpty);
  });

  test(
      'a failed start does not replace an active listener or block later operations',
      () async {
    final first = <AdPreloadEvent>[];

    await preloader.start('a', listener: (event, _) => first.add(event));

    native.failNextStart = true;

    await expectLater(preloader.start('a'), throwsA(isA<PlatformException>()));
    await sendEvent('a', 'preloaded');

    expect(first, [AdPreloadEvent.PRELOADED]);

    expect(await preloader.destroy('a'), isTrue);
    expect(await preloader.start('a'), isTrue);
  });

  test('destroy removes only its listener and restart registers a new one',
      () async {
    final first = <AdPreloadEvent>[];
    final restarted = <AdPreloadEvent>[];
    final second = <AdPreloadEvent>[];

    await preloader.start('a', listener: (event, _) => first.add(event));
    await preloader.start('b', listener: (event, _) => second.add(event));

    expect(await preloader.destroy('a'), isTrue);
    expect(await sendEvent('a', 'preloaded'), isNull);
    await sendEvent('b', 'preloaded');
    expect(second, [AdPreloadEvent.PRELOADED]);

    expect(
        await preloader.start('a',
            listener: (event, _) => restarted.add(event)),
        isTrue);
    await sendEvent('a', 'preloaded');

    expect(first, isEmpty);
    expect(restarted, [AdPreloadEvent.PRELOADED]);

    await preloader.destroyAll();

    expect(await sendEvent('a', 'preloaded'), isNull);
    expect(await sendEvent('b', 'preloaded'), isNull);
  });

  test('a start rejected by a surviving native preload attaches its listener',
      () async {
    final events = <AdPreloadEvent>[];
    final replacement = <AdPreloadEvent>[];

    native.active.add('a');

    expect(
        await preloader.start('a', listener: (event, _) => events.add(event)),
        isFalse);
    expect(
        await preloader.start('a',
            listener: (event, _) => replacement.add(event)),
        isFalse);
    await sendEvent('a', 'preloaded');

    expect(events, [AdPreloadEvent.PRELOADED]);
    expect(replacement, isEmpty);
  });

  test('a failed first start removes its temporary handler', () async {
    native.failNextStart = true;

    await expectLater(preloader.start('a'), throwsA(isA<PlatformException>()));
    expect(await sendEvent('a', 'preloaded'), isNull);
  });

  test('calls without await reach the native side in order', () async {
    await Future.wait([
      preloader.start('a'),
      preloader.getNumAdsAvailable('a'),
      preloader.destroy('a'),
      preloader.pollAd('a'),
    ]);

    expect(native.calls,
        ['startPreload', 'getNumAdsAvailable', 'destroyPreload', 'pollAd']);
  });
}
