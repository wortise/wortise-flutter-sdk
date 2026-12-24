import 'package:flutter/material.dart';
import 'package:wortise/wortise.dart';

import 'ad_screen.dart';

class NativeScreen extends StatefulWidget {
  const NativeScreen({super.key});

  @override
  State<NativeScreen> createState() => _NativeScreenState();
}

class _NativeScreenState extends AdScreenState<NativeScreen> {
  static const _factoryId = 'sample-native';

  static const _nativeHeight = 390.0;

  NativeAdLoader? _loader;

  NativeAd? _nativeAd;

  @override
  List<String> get adUnits => const ['test-native'];

  @override
  String get loadLabel => 'Load native';

  @override
  void dispose() {
    _destroy();

    super.dispose();
  }

  @override
  List<Widget> buildContent(BuildContext context) {
    final nativeAd = _nativeAd;

    if (nativeAd == null) return const [];

    return [
      Card(
        child: Container(
          height: _nativeHeight,
          padding: const EdgeInsets.all(8),
          child: AdWidget(key: ValueKey(nativeAd.adId), ad: nativeAd),
        ),
      ),
    ];
  }

  @override
  void load(String adUnitId) {
    _destroy();

    _nativeAd = null;

    _loader = NativeAdLoader(adUnitId, _factoryId, _onEvent)..loadAd();

    setStatus(AdStatus.loading);
  }

  void _destroy() {
    _nativeAd?.destroy();
    _loader?.destroy();
  }

  void _onEvent(NativeAdEvent event, dynamic args) {
    switch (event) {
      case NativeAdEvent.CLICKED:
        logEvent('Clicked');
      case NativeAdEvent.FAILED:
        setStatus(AdStatus.failedToLoad);
        logEvent('Failed to load: ${args['error']}');
      case NativeAdEvent.IMPRESSION:
        logEvent('Impression');
      case NativeAdEvent.LOADED:
        _nativeAd = args['ad'] as NativeAd;
        setStatus(AdStatus.loaded);
        logEvent('Loaded');
      case NativeAdEvent.REVENUE_PAID:
        logRevenue(args);
    }
  }
}
