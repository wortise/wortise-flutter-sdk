import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wortise/wortise.dart';

typedef _Listener = void Function(AdPreloadEvent, dynamic);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const codec = StandardMethodCodec();

  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

  final formats = [
    (
      channel: 'wortise/interstitialAd',
      start: (_Listener listener) =>
          InterstitialAdPreloader.start('unit', listener: listener),
      destroy: InterstitialAdPreloader.destroyAll,
    ),
    (
      channel: 'wortise/rewardedAd',
      start: (_Listener listener) =>
          RewardedAdPreloader.start('unit', listener: listener),
      destroy: RewardedAdPreloader.destroyAll,
    ),
    (
      channel: 'wortise/appOpenAd',
      start: (_Listener listener) =>
          AppOpenAdPreloader.start('unit', listener: listener),
      destroy: AppOpenAdPreloader.destroyAll,
    ),
  ];

  for (final format in formats) {
    test('${format.channel} keeps its listener after a duplicate start',
        () async {
      debugDefaultTargetPlatformOverride = TargetPlatform.android;

      var active = false;

      messenger.setMockMethodCallHandler(MethodChannel(format.channel),
          (call) async {
        switch (call.method) {
          case 'startPreload':
            if (active) return false;

            active = true;

            return true;

          case 'destroyAllPreloads':
            active = false;

            return null;

          default:
            throw MissingPluginException();
        }
      });

      try {
        final first = <AdPreloadEvent>[];
        final second = <AdPreloadEvent>[];

        expect(await format.start((event, _) => first.add(event)), isTrue);
        expect(await format.start((event, _) => second.add(event)), isFalse);

        await messenger.handlePlatformMessage(
          '${format.channel}Preloader_unit',
          codec.encodeMethodCall(const MethodCall('preloaded')),
          null,
        );

        expect(first, [AdPreloadEvent.PRELOADED]);
        expect(second, isEmpty);
      } finally {
        await format.destroy();

        messenger.setMockMethodCallHandler(MethodChannel(format.channel), null);

        debugDefaultTargetPlatformOverride = null;
      }
    });
  }

  for (final run in ['first', 'second']) {
    testWidgets('the shared preloader responds in the $run widget test',
        (tester) async {
      const channel = MethodChannel('wortise/interstitialAd');

      messenger.setMockMethodCallHandler(channel, (_) async => true);

      bool? started;

      InterstitialAdPreloader.start('unit').then((value) => started = value);

      await tester.pump();

      expect(started, isTrue);

      messenger.setMockMethodCallHandler(channel, null);
    });
  }
}
