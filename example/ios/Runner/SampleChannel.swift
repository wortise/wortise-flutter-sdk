import AdSupport
import AppTrackingTransparency
import Flutter
import GoogleMobileAds
import UIKit
import wortise

class SampleChannel {

    private let channel: FlutterMethodChannel


    init(_ messenger: FlutterBinaryMessenger) {
        channel = FlutterMethodChannel(name: "wortise_example", binaryMessenger: messenger)

        channel.setMethodCallHandler { [weak self] call, result in
            self?.handle(call, result: result)
        }
    }


    private var trackingStatus: String {
        switch ATTrackingManager.trackingAuthorizationStatus {
        case .authorized:    return "authorized"
        case .denied:        return "denied"
        case .notDetermined: return "not determined"
        case .restricted:    return "restricted"
        @unknown default:    return "unknown"
        }
    }


    private func getAdvertisingId(_ result: FlutterResult) {
        let isAuthorized = ATTrackingManager.trackingAuthorizationStatus == .authorized

        let values = [
            "detail": "Tracking: \(trackingStatus)",
            "id":     isAuthorized ? ASIdentifierManager.shared().advertisingIdentifier.uuidString : nil
        ]

        result(values)
    }

    private func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        switch call.method {
        case "getAdvertisingId":
            getAdvertisingId(result)

        case "openAdInspector":
            openAdInspector(result)

        case "requestPermissions":
            requestPermissions(result)

        default:
            result(FlutterMethodNotImplemented)
        }
    }

    private func openAdInspector(_ result: @escaping FlutterResult) {
        MobileAds.shared.presentAdInspector(from: WortiseFlutterPlugin.viewController) { error in
            guard let error = error else {
                result(nil)
                return
            }

            result(FlutterError(code: "AD_INSPECTOR", message: error.localizedDescription, details: nil))
        }
    }

    private func requestPermissions(_ result: @escaping FlutterResult) {
        guard UIApplication.shared.applicationState == .active else {
            var observer: NSObjectProtocol?

            observer = NotificationCenter.default.addObserver(
                forName: UIApplication.didBecomeActiveNotification,
                object:  nil,
                queue:   .main
            ) { [weak self] _ in
                observer.map(NotificationCenter.default.removeObserver)

                self?.requestPermissions(result)
            }

            return
        }

        ATTrackingManager.requestTrackingAuthorization { _ in
            DispatchQueue.main.async { result(nil) }
        }
    }
}
