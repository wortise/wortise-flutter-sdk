import Flutter
import UIKit
import WortiseSDK
import wortise

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {

    private var sampleChannel: SampleChannel?


    func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
        GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)

        WortiseNativeAdManager.registerAdViewFactory("sample-native", factory: SampleNativeAdViewFactory())

        sampleChannel = SampleChannel(engineBridge.applicationRegistrar.messenger())
    }
}

class SampleNativeAdViewFactory: WortiseNativeAdViewFactory {

    func createNativeAdView() -> WANativeAdView {
        return Bundle.main.loadNibNamed("NativeAdView", owner: nil)!.first as! WANativeAdView
    }
}
