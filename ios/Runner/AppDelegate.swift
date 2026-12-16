import AVFoundation
import Flutter
import GoogleMaps
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  private var alarmPlayer: AVAudioPlayer?

  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    // Key comes from ios/Flutter/Secrets.xcconfig (gitignored) via Info.plist.
    if let key = Bundle.main.object(forInfoDictionaryKey: "GMSApiKey") as? String,
       !key.isEmpty, !key.hasPrefix("$(") {
      GMSServices.provideAPIKey(key)
    }
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
    if let messenger = engineBridge.pluginRegistry.registrar(forPlugin: "RideAlarm")?.messenger() {
      let channel = FlutterMethodChannel(name: "com.prila.pilot/ride_alarm", binaryMessenger: messenger)
      channel.setMethodCallHandler { [weak self] call, result in
        switch call.method {
        case "startRideAlarm":
          self?.startRideAlarm()
          result(nil)
        case "stopRideAlarm":
          self?.stopRideAlarm()
          result(nil)
        case "getOutputVolume":
          result(Double(AVAudioSession.sharedInstance().outputVolume))
        default:
          result(FlutterMethodNotImplemented)
        }
      }
    }
  }

  /// `.playback` ignores the Ring/Silent switch, so the chime is audible with the phone on mute.
  private func startRideAlarm() {
    if alarmPlayer?.isPlaying == true { return }
    guard let url = Bundle.main.url(forResource: "ride_request", withExtension: "wav") else { return }
    do {
      let session = AVAudioSession.sharedInstance()
      try session.setCategory(.playback, mode: .default, options: [.duckOthers])
      try session.setActive(true)
      let player = try AVAudioPlayer(contentsOf: url)
      player.numberOfLoops = -1
      player.volume = 1.0
      player.prepareToPlay()
      player.play()
      alarmPlayer = player
    } catch {
      alarmPlayer = nil
    }
  }

  private func stopRideAlarm() {
    alarmPlayer?.stop()
    alarmPlayer = nil
    try? AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)
  }
}
