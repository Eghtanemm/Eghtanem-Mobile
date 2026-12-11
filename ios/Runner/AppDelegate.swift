import Flutter
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate {
  private let screenAwakeChannelName = "com.eghtanem.app/screen_awake"

  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    GeneratedPluginRegistrant.register(with: self)

    // Keeps the screen on while a video is playing (see the Android side in
    // MainActivity.kt). Only the idle timer is toggled, nothing else.
    if let controller = window?.rootViewController as? FlutterViewController {
      FlutterMethodChannel(
        name: screenAwakeChannelName,
        binaryMessenger: controller.binaryMessenger
      ).setMethodCallHandler { call, result in
        switch call.method {
        case "enable":
          UIApplication.shared.isIdleTimerDisabled = true
          result(nil)
        case "disable":
          UIApplication.shared.isIdleTimerDisabled = false
          result(nil)
        default:
          result(FlutterMethodNotImplemented)
        }
      }
    }

    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }
}
