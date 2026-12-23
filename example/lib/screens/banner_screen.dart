import 'package:flutter/material.dart';
import 'package:wortise/wortise.dart';

import 'ad_screen.dart';

class BannerScreen extends StatefulWidget {
  const BannerScreen({super.key});

  @override
  State<BannerScreen> createState() => _BannerScreenState();
}

class _BannerScreenState extends AdScreenState<BannerScreen> {
  static const _maxBannerHeight = 150.0;

  ({Key key, String adUnitId, bool collapsible})? _banner;

  @override
  List<String> get adUnits => const ['test-banner'];

  @override
  String get loadLabel => 'Load banner';

  @override
  List<Widget> buildContent(BuildContext context) {
    return [
      OutlinedButton(
        onPressed: () =>
            loadCurrent((adUnitId) => _load(adUnitId, collapsible: true)),
        child: const Text('Load collapsible banner'),
      ),
      Card(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: 72,
            maxHeight: _maxBannerHeight,
          ),
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: Align(
              heightFactor: 1,
              child: LayoutBuilder(builder: _buildBanner),
            ),
          ),
        ),
      ),
    ];
  }

  @override
  void load(String adUnitId) => _load(adUnitId);

  Widget _buildBanner(BuildContext context, BoxConstraints constraints) {
    final banner = _banner;

    if (banner == null) return const SizedBox.shrink();

    return BannerAd(
      key: banner.key,
      adUnitId: banner.adUnitId,
      adSize: banner.collapsible
          ? AdSize.getAnchoredAdaptiveBannerAdSize(constraints.maxWidth.floor())
          : AdSize.HEIGHT_50,
      requestParameters: banner.collapsible
          ? const RequestParameters(collapsible: CollapsiblePosition.bottom)
          : null,
      listener: _onEvent,
    );
  }

  void _load(String adUnitId, {bool collapsible = false}) {
    _banner = (key: UniqueKey(), adUnitId: adUnitId, collapsible: collapsible);

    setStatus(AdStatus.loading);
  }

  void _onEvent(BannerAdEvent event, dynamic args) {
    switch (event) {
      case BannerAdEvent.CLICKED:
        logEvent('Clicked');
      case BannerAdEvent.FAILED_TO_LOAD:
        setStatus(AdStatus.failedToLoad);
        logEvent('Failed to load: ${args['error']}');
      case BannerAdEvent.IMPRESSION:
        logEvent('Impression');
      case BannerAdEvent.LOADED:
        setStatus(AdStatus.loaded);
        logEvent('Loaded');
      case BannerAdEvent.REVENUE_PAID:
        logRevenue(args);
    }
  }
}
