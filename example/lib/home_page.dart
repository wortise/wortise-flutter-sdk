import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:wortise/wortise.dart';

import 'sample_channel.dart';
import 'screens/banner_screen.dart';
import 'screens/interstitial_screen.dart';
import 'screens/native_screen.dart';
import 'screens/rewarded_screen.dart';

enum _MenuAction { childDirected, consent, advertisingId, adInspector }

class HomePage extends StatefulWidget {
  final bool testMode;

  const HomePage({super.key, this.testMode = false});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  static const _assetKey = '41299e41-4c8f-47cb-83a7-4e718b437c16';

  static const _screens = [
    BannerScreen(),
    InterstitialScreen(),
    RewardedScreen(),
    NativeScreen(),
  ];

  AppOpenManager? _appOpenManager;

  bool _childDirected = false;

  int _index = 0;

  String _version = '';

  @override
  void initState() {
    super.initState();

    _initialize();
    _loadSettings();
  }

  @override
  void dispose() {
    _appOpenManager?.destroy();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        centerTitle: false,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Wortise SDK'),
            Text(_version, style: theme.textTheme.titleSmall),
          ],
        ),
        actions: [
          PopupMenuButton<_MenuAction>(
            onSelected: _onMenuSelected,
            itemBuilder: (_) => [
              CheckedPopupMenuItem(
                value: _MenuAction.childDirected,
                checked: _childDirected,
                child: const Text('Child directed'),
              ),
              const PopupMenuItem(
                value: _MenuAction.consent,
                child: Text('Change consent'),
              ),
              const PopupMenuItem(
                value: _MenuAction.advertisingId,
                child: Text('Advertising ID'),
              ),
              const PopupMenuItem(
                value: _MenuAction.adInspector,
                child: Text('Google Ad Inspector'),
              ),
            ],
          ),
        ],
      ),
      body: _screens[_index],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (index) => setState(() => _index = index),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.web_asset), label: 'Banner'),
          NavigationDestination(
            icon: Icon(Icons.fullscreen),
            label: 'Interstitial',
          ),
          NavigationDestination(icon: Icon(Icons.redeem), label: 'Rewarded'),
          NavigationDestination(icon: Icon(Icons.article), label: 'Native'),
        ],
      ),
    );
  }

  Future<void> _initialize() async {
    if (widget.testMode) {
      await AdSettings.setTestEnabled(true);
      await WortiseSdk.initialize(_assetKey);
      return;
    }

    await SampleChannel.requestPermissions();
    await WortiseSdk.initialize(_assetKey);
    await ConsentManager.requestIfRequired();

    if (!mounted) return;

    _appOpenManager = AppOpenManager.register(
      AppOpenAd('test-app-open', autoReload: true),
    )..loadAd();
  }

  Future<void> _loadSettings() async {
    final childDirected = await AdSettings.isChildDirected;
    final version = await WortiseSdk.version;

    if (!mounted) return;

    setState(() {
      _childDirected = childDirected;
      _version = version;
    });
  }

  void _onMenuSelected(_MenuAction action) {
    switch (action) {
      case _MenuAction.childDirected:
        _toggleChildDirected();
      case _MenuAction.consent:
        ConsentManager.request();
      case _MenuAction.advertisingId:
        _showAdvertisingId();
      case _MenuAction.adInspector:
        _openAdInspector();
    }
  }

  Future<void> _openAdInspector() async {
    try {
      await SampleChannel.openAdInspector();
    } on PlatformException catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Google Ad Inspector: ${error.message}')),
      );
    }
  }

  Future<void> _showAdvertisingId() async {
    final (:id, :detail) = await SampleChannel.getAdvertisingId();

    if (!mounted) return;

    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Advertising ID'),
        content: Text('${id ?? 'n/a'}\n\n$detail'),
        actions: [
          if (id != null)
            TextButton(
              onPressed: () {
                Clipboard.setData(ClipboardData(text: id));
                Navigator.pop(context);
              },
              child: const Text('Copy'),
            ),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  Future<void> _toggleChildDirected() async {
    await AdSettings.setChildDirected(!_childDirected);

    if (!mounted) return;

    setState(() => _childDirected = !_childDirected);
  }
}
