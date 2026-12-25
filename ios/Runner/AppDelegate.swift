import Flutter
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate {
  private let decoderHandler = AudioDecoderHandler()

  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    if let controller = window?.rootViewController as? FlutterViewController {
      let messenger = controller.binaryMessenger
      let methodChannel = FlutterMethodChannel(
        name: "com.djneed.app/decoder",
        binaryMessenger: messenger
      )
      methodChannel.setMethodCallHandler { [weak self] call, result in
        self?.decoderHandler.handle(call, result: result)
      }

      let eventChannel = FlutterEventChannel(
        name: "com.djneed.app/decoder_progress",
        binaryMessenger: messenger
      )
      eventChannel.setStreamHandler(decoderHandler)
    }

    GeneratedPluginRegistrant.register(with: self)
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }
}
