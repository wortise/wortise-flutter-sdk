import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wortise/wortise.dart';
import 'package:wortise_example/screens/interstitial_screen.dart';

const _adUnitId = 'test-interstitial';

void main() {
  late List<MethodCall> calls;

  final messenger =
      TestWidgetsFlutterBinding.ensureInitialized().defaultBinaryMessenger;

  setUp(() {
    calls = [];

    messenger.setMockMethodCallHandler(
      const MethodChannel(InterstitialAd.CHANNEL_ID),
      (call) async {
        calls.add(call);

        return call.method == 'showAd' ? true : null;
      },
    );
  });

  Future<void> emit(WidgetTester tester, String event, [Object? args]) async {
    await messenger.handlePlatformMessage(
      '${InterstitialAd.CHANNEL_ID}_$_adUnitId',
      const StandardMethodCodec().encodeMethodCall(MethodCall(event, args)),
      null,
    );

    await tester.pump();
  }

  Future<void> pumpScreen(WidgetTester tester) => tester.pumpWidget(
    const MaterialApp(home: Scaffold(body: InterstitialScreen())),
  );

  String events(WidgetTester tester) =>
      tester.widget<SelectableText>(find.byKey(const Key('events'))).data!;

  bool canShow(WidgetTester tester) => tester
      .widget<ButtonStyleButton>(
        find.widgetWithText(FilledButton, 'Show interstitial'),
      )
      .enabled;

  testWidgets('loads and shows an ad', (tester) async {
    await pumpScreen(tester);

    expect(canShow(tester), isFalse);

    await tester.tap(find.text('Load interstitial'));
    await tester.pump();

    expect(find.text('Loading…'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    await emit(tester, 'loaded');

    expect(find.text('Loaded'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(canShow(tester), isTrue);

    await tester.tap(find.text('Show interstitial'));
    await emit(tester, 'shown');
    await emit(tester, 'dismissed');

    expect(find.text('Dismissed'), findsOneWidget);
    expect(canShow(tester), isFalse);
    expect(calls.map((call) => call.method), ['loadAd', 'showAd']);
    expect(events(tester).split('\n'), [
      endsWith('  Dismissed'),
      endsWith('  Shown'),
      endsWith('  Loaded'),
    ]);
  });

  testWidgets('loads the ad unit of a chip', (tester) async {
    await pumpScreen(tester);

    await tester.enterText(find.byType(TextField), 'other');
    await tester.tap(find.text(_adUnitId));
    await tester.pump();

    expect(calls.single.arguments['adUnitId'], _adUnitId);
  });

  testWidgets('reports a load error', (tester) async {
    await pumpScreen(tester);

    await tester.tap(find.text('Load interstitial'));
    await emit(tester, 'failedToLoad', {'error': 'NO_FILL'});

    expect(find.text('Failed to load'), findsOneWidget);
    expect(events(tester), endsWith('Failed to load: NO_FILL'));
    expect(canShow(tester), isFalse);
  });

  testWidgets('rejects an empty ad unit ID', (tester) async {
    await pumpScreen(tester);

    await tester.enterText(find.byType(TextField), '  ');
    await tester.tap(find.text('Load interstitial'));
    await tester.pump();

    expect(find.text('Invalid ad unit ID'), findsOneWidget);
    expect(calls, isEmpty);
  });

  testWidgets('keeps the last 30 events until cleared', (tester) async {
    await pumpScreen(tester);

    await tester.tap(find.text('Load interstitial'));

    for (var i = 0; i < 31; i++) {
      await emit(tester, 'impression');
    }

    expect(events(tester).split('\n'), hasLength(30));

    await tester.tap(find.text('Clear'));
    await tester.pump();

    expect(events(tester), 'SDK callbacks will appear here…');
  });

  testWidgets('destroys the ad with the screen', (tester) async {
    await pumpScreen(tester);

    await tester.tap(find.text('Load interstitial'));
    await tester.pumpWidget(const SizedBox());
    await emit(tester, 'loaded');

    expect(calls.last.method, 'destroy');
  });
}
