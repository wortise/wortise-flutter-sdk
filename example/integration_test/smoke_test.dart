import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:wortise/wortise.dart';
import 'package:wortise_example/main.dart';

const _loadTimeout = Duration(seconds: 30);

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  Future<String> awaitResult(WidgetTester tester) async {
    final deadline = DateTime.now().add(_loadTimeout);

    var status = '';

    while (DateTime.now().isBefore(deadline)) {
      await tester.pump(const Duration(milliseconds: 100));

      status = tester.widget<Text>(find.byKey(const Key('status'))).data!;

      if (status == 'Loaded' || status == 'Failed to load') break;
    }

    return status;
  }

  Future<void> loadUntilLoaded(
    WidgetTester tester,
    String tab,
    String button,
  ) async {
    await tester.pumpWidget(SampleApp(key: UniqueKey(), testMode: true));
    await tester.tap(find.widgetWithText(NavigationDestination, tab));
    await tester.pump();

    var status = '';

    for (var attempt = 0; attempt < 2 && status != 'Loaded'; attempt++) {
      await tester.tap(find.text(button));

      status = await awaitResult(tester);
    }

    expect(status, 'Loaded');
  }

  void expectCanShow(WidgetTester tester, String button) {
    final show = find.widgetWithText(FilledButton, button);

    expect(tester.widget<FilledButton>(show).enabled, isTrue);
  }

  testWidgets('launches on the banner screen', (tester) async {
    await tester.pumpWidget(const SampleApp(testMode: true));

    expect(find.widgetWithText(TextField, 'test-banner'), findsOneWidget);
    expect(find.text('Load banner'), findsOneWidget);
    expect(find.text('Idle'), findsOneWidget);
  });

  testWidgets('loads a banner', (tester) async {
    await loadUntilLoaded(tester, 'Banner', 'Load banner');

    expect(find.byType(BannerAd), findsOneWidget);
  });

  testWidgets('loads a collapsible banner', (tester) async {
    await loadUntilLoaded(tester, 'Banner', 'Load collapsible banner');

    expect(find.byType(BannerAd), findsOneWidget);
  });

  testWidgets('loads an interstitial', (tester) async {
    await loadUntilLoaded(tester, 'Interstitial', 'Load interstitial');

    expectCanShow(tester, 'Show interstitial');
  });

  testWidgets('loads a rewarded', (tester) async {
    await loadUntilLoaded(tester, 'Rewarded', 'Load rewarded');

    expectCanShow(tester, 'Show rewarded');
  });

  testWidgets('loads a native', (tester) async {
    await loadUntilLoaded(tester, 'Native', 'Load native');

    expect(find.byType(AdWidget), findsOneWidget);
  });
}
