package com.wortise.ads.flutter.example

import com.wortise.ads.flutter.natives.NativeAdManager
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine

class MainActivity : FlutterActivity() {

    private var sampleChannel: SampleChannel? = null


    override fun cleanUpFlutterEngine(flutterEngine: FlutterEngine) {
        super.cleanUpFlutterEngine(flutterEngine)

        NativeAdManager.unregisterAdViewFactory(NATIVE_FACTORY_ID)

        sampleChannel?.dispose()
        sampleChannel = null
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        NativeAdManager.registerAdViewFactory(NATIVE_FACTORY_ID, SampleNativeAdViewFactory(this))

        sampleChannel = SampleChannel(this, flutterEngine.dartExecutor.binaryMessenger)
    }

    override fun onRequestPermissionsResult(requestCode: Int, permissions: Array<out String>, grantResults: IntArray) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)

        sampleChannel?.onRequestPermissionsResult(requestCode)
    }


    companion object {
        private const val NATIVE_FACTORY_ID = "sample-native"
    }
}
