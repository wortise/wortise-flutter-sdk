## Unreleased

* Wortise Android SDK updated to version 1.9.0-beta01
* Wortise iOS SDK updated to version 1.9.0-beta.1
* Fullscreen ads (interstitial, rewarded and app open) expire and are refreshed automatically: new `reloadAd()`, `autoRefresh` parameter and `REFRESHED` event
* `showAd()` returns false on Android when the ad will not be shown
* Fixed stale native ad views and ID collisions when native ads are replaced
* Fixed `GoogleNativeAd` not sending the `REVENUE_PAID` event on iOS
* Allowed arm64 simulators when the plugin is used through CocoaPods
* Ad preloaders for interstitial, rewarded and app open ads: `InterstitialAdPreloader`, `RewardedAdPreloader` and `AppOpenAdPreloader` keep a buffer of loaded ads per ad unit (`start()` with `bufferSize`, `requestParameters` and an `AdPreloadEvent` listener, `pollAd()`, `isAdAvailable()`, `getNumAdsAvailable()`, `destroy()`)
* Migrated to the Google Mobile Ads Next-gen SDK on Android. It cannot be used in the same app as `play-services-ads`: exclude `play-services-ads` and `play-services-ads-lite` from any other dependency that brings them. `GoogleNativeAdFactory` now receives the Next-gen `NativeAd` and returns the Next-gen `NativeAdView` (`com.google.android.libraries.ads.mobile.sdk.nativead`)

## 1.8.3

* Raised the Android compileSdk to 36 (required by androidx.browser 1.9.0, a dependency of the Wortise Android SDK)

## 1.8.2

* Wortise iOS SDK updated to version 1.8.1
* Raised the minimum iOS version to 15.0 (required by the DT Exchange and Meta mediation adapters)

## 1.8.1

* Fixed the Wortise iOS SDK version used by Swift Package Manager (1.8.0)

## 1.8.0

* Wortise Android SDK updated to version 1.8.0
* Wortise iOS SDK updated to version 1.8.0
* Support for the new native ads
* Collapsible banner support
* Swift Package Manager dependency support for iOS
* Added cooldown methods
* Support for AGP 9 and built-in Kotlin, plus corrected minimum SDK and Flutter version constraints
* Various improvements and fixes

## 1.7.5

* Wortise iOS SDK updated to version 1.7.3

## 1.7.4

* Added support for Flutter 3.41

## 1.7.3

* Various improvements and fixes

## 1.7.2

* Wortise Android SDK updated to version 1.7.2
* Wortise iOS SDK updated to version 1.7.1

## 1.7.1

* Wortise Android SDK updated to version 1.7.1

## 1.7.0

* Wortise Android SDK updated to version 1.7.0

## 1.6.3

* Wortise Android SDK updated to version 1.6.3

## 1.6.2

* Wortise Android SDK updated to version 1.6.2

## 1.6.1+3

* Fixed issue with iOS banners

## 1.6.1+2

* Added support for Wortise iOS SDK

## 1.6.1+1

* Added support for newer versions of Gradle and Kotlin

## 1.6.1

* Wortise SDK updated to version 1.6.1

## 1.6.0

* Wortise SDK updated to version 1.6.0

## 1.5.2

* Wortise SDK updated to version 1.5.2

## 1.5.1+1

* Fixed small issue

## 1.5.1

* Wortise SDK updated to version 1.5.1

## 1.5.0

* Wortise SDK updated to version 1.5.0
* Fixed issues with banner ads rendering
* Many improvements and fixes

## 1.4.1

* Wortise SDK updated to version 1.4.1

## 1.4.0

* Wortise SDK updated to version 1.4.0
* Added support for app open ads
* Many improvements and fixes

## 1.3.2+5

* Added support for native ads
* Many improvements and fixes

## 1.3.2+4

* Added missing changes from the previous version

## 1.3.2+3

* Wortise SDK updated to version 1.3.2.1

## 1.3.2+2

* Fixed more issues

## 1.3.2+1

* Fixed issue

## 1.3.2

* Wortise SDK updated to version 1.3.2
* Various improvements and fixes

## 1.3.1

* Wortise SDK updated to version 1.3.1
* Various improvements and fixes

## 1.3.0

* Wortise SDK updated to version 1.3.0
* Added support for Google Play Families Policy
* Various improvements and fixes

## 1.2.3+1

* Upgraded to Dart 2.12.0
* Added support for sound null safety
* Various improvements and fixes

## 1.2.3

* Added support for Android 12
* Fixed ProGuard issues
* Various improvements

## 1.2.1

* Various improvements and fixes

## 1.2.0

* Added support rewarded ads

## 1.1.1

* Added support for consent IAB string
* Some improvements

## 1.1.0

* Wortise SDK updated to version 1.1.0
* Updated Kotlin and Gradle plugins
* Some improvements and fixes

## 1.0.4

* Fixed an external issue

## 1.0.3

* Various improvements and fixes

## 1.0.2

* Initial Release
