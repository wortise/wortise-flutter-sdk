import 'package:flutter/material.dart';
import 'package:wortise/wortise.dart';

import 'ad_screen.dart';

class InterstitialScreen extends StatefulWidget {
  const InterstitialScreen({super.key});

  @override
  State<InterstitialScreen> createState() => _InterstitialScreenState();
}

class _InterstitialScreenState extends AdScreenState<InterstitialScreen> {
  InterstitialAd? _interstitial;

  bool _isAvailable = false;

  @override
  List<String> get adUnits => const ['test-interstitial'];

  @override
  String get loadLabel => 'Load interstitial';

  @override
  void dispose() {
    _interstitial?.destroy();

    super.dispose();
  }

  @override
  List<Widget> buildContent(BuildContext context) {
    return [
      FilledButton.tonal(
        onPressed: _isAvailable ? _show : null,
        child: const Text('Show interstitial'),
      ),
    ];
  }

  @override
  void load(String adUnitId) {
    _interstitial?.destroy();

    _interstitial = InterstitialAd(adUnitId, listener: _onEvent)..loadAd();

    _isAvailable = false;

    setStatus(AdStatus.loading);
  }

  void _onEvent(InterstitialAdEvent event, dynamic args) {
    switch (event) {
      case InterstitialAdEvent.CLICKED:
        logEvent('Clicked');
      case InterstitialAdEvent.DISMISSED:
        setStatus(AdStatus.dismissed);
        logEvent('Dismissed');
      case InterstitialAdEvent.FAILED_TO_LOAD:
        _isAvailable = false;
        setStatus(AdStatus.failedToLoad);
        logEvent('Failed to load: ${args['error']}');
      case InterstitialAdEvent.FAILED_TO_SHOW:
        setStatus(AdStatus.failedToShow);
        logEvent('Failed to show: ${args['error']}');
      case InterstitialAdEvent.IMPRESSION:
        logEvent('Impression');
      case InterstitialAdEvent.LOADED:
        _isAvailable = true;
        setStatus(AdStatus.loaded);
        logEvent('Loaded');
      case InterstitialAdEvent.REFRESHED:
        logEvent('Refreshed');
      case InterstitialAdEvent.REVENUE_PAID:
        logRevenue(args);
      case InterstitialAdEvent.SHOWN:
        _isAvailable = false;
        logEvent('Shown');
    }
  }

  Future<void> _show() async {
    final isShown = await _interstitial?.showAd() ?? false;

    if (!isShown) setStatus(AdStatus.failedToShow);
  }
}
