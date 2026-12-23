import 'package:flutter/material.dart';
import 'package:wortise/wortise.dart';

import 'ad_screen.dart';

class RewardedScreen extends StatefulWidget {
  const RewardedScreen({super.key});

  @override
  State<RewardedScreen> createState() => _RewardedScreenState();
}

class _RewardedScreenState extends AdScreenState<RewardedScreen> {
  RewardedAd? _rewarded;

  bool _isAvailable = false;

  @override
  List<String> get adUnits => const ['test-rewarded'];

  @override
  String get loadLabel => 'Load rewarded';

  @override
  void dispose() {
    _rewarded?.destroy();

    super.dispose();
  }

  @override
  List<Widget> buildContent(BuildContext context) {
    return [
      FilledButton.tonal(
        onPressed: _isAvailable ? _show : null,
        child: const Text('Show rewarded'),
      ),
    ];
  }

  @override
  void load(String adUnitId) {
    _rewarded?.destroy();

    _rewarded = RewardedAd(adUnitId, listener: _onEvent)..loadAd();

    _isAvailable = false;

    setStatus(AdStatus.loading);
  }

  void _onEvent(RewardedAdEvent event, dynamic args) {
    switch (event) {
      case RewardedAdEvent.CLICKED:
        logEvent('Clicked');
      case RewardedAdEvent.COMPLETED:
        logEvent(
          'Reward — label: ${args['label']}, amount: ${args['amount']}, '
          'success: ${args['success']}',
        );
      case RewardedAdEvent.DISMISSED:
        setStatus(AdStatus.dismissed);
        logEvent('Dismissed');
      case RewardedAdEvent.FAILED_TO_LOAD:
        _isAvailable = false;
        setStatus(AdStatus.failedToLoad);
        logEvent('Failed to load: ${args['error']}');
      case RewardedAdEvent.FAILED_TO_SHOW:
        setStatus(AdStatus.failedToShow);
        logEvent('Failed to show: ${args['error']}');
      case RewardedAdEvent.IMPRESSION:
        logEvent('Impression');
      case RewardedAdEvent.LOADED:
        _isAvailable = true;
        setStatus(AdStatus.loaded);
        logEvent('Loaded');
      case RewardedAdEvent.REFRESHED:
        logEvent('Refreshed');
      case RewardedAdEvent.REVENUE_PAID:
        logRevenue(args);
      case RewardedAdEvent.SHOWN:
        _isAvailable = false;
        logEvent('Shown');
    }
  }

  Future<void> _show() async {
    final isShown = await _rewarded?.showAd() ?? false;

    if (!isShown) setStatus(AdStatus.failedToShow);
  }
}
