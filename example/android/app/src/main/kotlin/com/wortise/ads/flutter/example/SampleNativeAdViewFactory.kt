package com.wortise.ads.flutter.example

import android.content.Context
import com.wortise.ads.flutter.natives.NativeAdViewFactory
import com.wortise.ads.natives.NativeAdView
import com.wortise.ads.natives.NativeAdViewBinder

class SampleNativeAdViewFactory(private val context: Context) : NativeAdViewFactory {

    private val binder = NativeAdViewBinder.Builder(R.layout.native_ad)
        .setAdvertiserTextViewId(R.id.ad_advertiser)
        .setBodyTextViewId      (R.id.ad_body)
        .setCallToActionButtonId(R.id.ad_call_to_action)
        .setHeadlineTextViewId  (R.id.ad_headline)
        .setIconImageViewId     (R.id.ad_app_icon)
        .setMediaContentViewId  (R.id.ad_media)
        .setPriceTextViewId     (R.id.ad_price)
        .setRatingContentViewId (R.id.ad_rating)
        .setStoreTextViewId     (R.id.ad_store)
        .build()


    override fun createNativeAdView() = NativeAdView(context, binder)
}
