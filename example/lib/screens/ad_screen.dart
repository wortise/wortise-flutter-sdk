import 'package:flutter/material.dart';

import '../sample_theme.dart';

enum AdStatus {
  idle('Idle'),
  loading('Loading…'),
  loaded('Loaded'),
  dismissed('Dismissed'),
  failedToLoad('Failed to load'),
  failedToShow('Failed to show'),
  invalidAdUnitId('Invalid ad unit ID');

  final String label;

  const AdStatus(this.label);
}

abstract class AdScreenState<T extends StatefulWidget> extends State<T> {
  static const _maxEvents = 30;

  final _events = <String>[];

  late final _adUnitController = TextEditingController(text: adUnits.first);

  AdStatus _status = AdStatus.idle;

  List<String> get adUnits;

  String get loadLabel;

  @override
  void dispose() {
    _adUnitController.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      bottom: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 16,
          children: [_buildControls(context), ...buildContent(context)],
        ),
      ),
    );
  }

  List<Widget> buildContent(BuildContext context);

  void load(String adUnitId);

  void loadCurrent(void Function(String adUnitId) load) {
    final adUnitId = _adUnitController.text.trim();

    if (adUnitId.isEmpty) {
      setStatus(AdStatus.invalidAdUnitId);
      return;
    }

    FocusScope.of(context).unfocus();

    load(adUnitId);
  }

  void logEvent(String message) {
    if (!mounted) return;

    final time = DateTime.now().toIso8601String().substring(11, 19);

    setState(() {
      _events.insert(0, '$time  $message');

      if (_events.length > _maxEvents) _events.removeLast();
    });
  }

  void logRevenue(dynamic args) {
    final revenue = args['revenue'];

    logEvent(
      'Revenue — value: ${revenue['value']} ${revenue['currency'] ?? 'n/a'}, '
      'precision: ${revenue['precision'] ?? 'n/a'}, '
      'source: ${args['source'] ?? 'n/a'}',
    );
  }

  void setStatus(AdStatus status) {
    if (!mounted) return;

    setState(() => _status = status);
  }

  Widget _buildControls(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    final caption = theme.textTheme.labelLarge?.copyWith(color: muted);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _adUnitController,
              autocorrect: false,
              enableSuggestions: false,
              textInputAction: TextInputAction.go,
              onSubmitted: (_) => loadCurrent(load),
              decoration: InputDecoration(
                border: const OutlineInputBorder(),
                labelText: 'Ad unit ID',
                suffixIcon: IconButton(
                  icon: const Icon(Icons.cancel_outlined),
                  tooltip: 'Clear ad unit ID',
                  onPressed: _adUnitController.clear,
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Test ad units',
              style: theme.textTheme.labelMedium?.copyWith(color: muted),
            ),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                spacing: 8,
                children: [
                  for (final adUnitId in adUnits)
                    ActionChip(
                      label: Text(adUnitId),
                      onPressed: () {
                        _adUnitController.text = adUnitId;
                        loadCurrent(load);
                      },
                    ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            FilledButton(
              onPressed: () => loadCurrent(load),
              child: Text(loadLabel),
            ),
            const SizedBox(height: 16),
            Row(
              spacing: 8,
              children: [
                if (_status == AdStatus.loading)
                  const SizedBox.square(
                    dimension: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                Text('Status', style: caption),
                Expanded(
                  child: Text(
                    _status.label,
                    key: const Key('status'),
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: _statusColor(context),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            const Divider(height: 1),
            const SizedBox(height: 4),
            Row(
              children: [
                Expanded(child: Text('Events', style: caption)),
                TextButton(
                  onPressed: () => setState(_events.clear),
                  child: const Text('Clear'),
                ),
              ],
            ),
            ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 140),
              child: SingleChildScrollView(
                child: SelectableText(
                  _events.isEmpty
                      ? 'SDK callbacks will appear here…'
                      : _events.join('\n'),
                  key: const Key('events'),
                  style: TextStyle(
                    color: muted,
                    fontFamily: 'monospace',
                    fontFamilyFallback: const ['Menlo'],
                    fontSize: 12,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _statusColor(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return switch (_status) {
      AdStatus.idle || AdStatus.dismissed => colors.onSurfaceVariant,
      AdStatus.loading => colors.primary,
      AdStatus.loaded => SampleTheme.success(context),
      AdStatus.failedToLoad ||
      AdStatus.failedToShow ||
      AdStatus.invalidAdUnitId => colors.error,
    };
  }
}
