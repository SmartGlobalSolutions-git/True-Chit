import Flutter
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)

    if let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "TrueChitPlatformChannel") {
      let launcherChannel = FlutterMethodChannel(
        name: "com.truechit.app/launcher",
        binaryMessenger: registrar.messenger()
      )
      launcherChannel.setMethodCallHandler { call, result in
        if call.method == "openUrl" {
          guard let args = call.arguments as? [String: Any],
                let urlString = args["url"] as? String,
                let url = URL(string: urlString),
                !urlString.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            result(FlutterError(code: "INVALID_URL", message: "Download URL is empty", details: nil))
            return
          }
          DispatchQueue.main.async {
            UIApplication.shared.open(url, options: [:]) { success in
              result(success)
            }
          }
        } else {
          result(FlutterMethodNotImplemented)
        }
      }

      let appInfoChannel = FlutterMethodChannel(
        name: "com.truechit.app/app_info",
        binaryMessenger: registrar.messenger()
      )
      appInfoChannel.setMethodCallHandler { call, result in
        if call.method == "getAppVersion" {
          let version = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? ""
          result(version)
        } else {
          result(FlutterMethodNotImplemented)
        }
      }
    }
  }
}
