package com.wortise.ads.flutter.natives

import com.google.android.libraries.ads.mobile.sdk.nativead.NativeAd
import com.google.android.libraries.ads.mobile.sdk.nativead.NativeAdView

interface GoogleNativeAdFactory {
    fun createNativeAd(nativeAd: NativeAd): NativeAdView
}