# Wortise Flutter example

Shows every ad format of the [Wortise Flutter plugin](https://pub.dev/packages/wortise), with an event log of the SDK callbacks:

- Banner (fixed size and collapsible), interstitial, rewarded and native ads
- App open ads, shown automatically when the app returns to the foreground
- User consent, child directed setting, advertising ID and Google Ad Inspector

## Run

```bash
flutter run
```

The app uses the Wortise [test ad units](https://docs.wortise.com/test-ad-units/) and the sample AdMob app IDs published by Google. Replace the asset key, the ad units and the app IDs with your own in a real app.

## Native code

- Native ads need an ad view factory on each platform: `SampleNativeAdViewFactory` in `android/` and `ios/`.
- `SampleChannel` covers what is not part of the plugin: the advertising ID, Google Ad Inspector, the Android location permissions and the iOS tracking prompt.

## Tests

```bash
flutter test
flutter test integration_test -d <device>
```

The integration tests load every format with the test ad units. They run in test mode, without the permission prompts, the consent form and the app open ad.
