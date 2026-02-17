import ActivityKit
import Flutter
import UIKit
import UserNotifications

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  private var channel: FlutterMethodChannel?
  private let completionNotificationIdentifier = "robot_delivery_completion"
  private let completionSoundName = UNNotificationSoundName(rawValue: "delivery_complete.wav")
  private let deepLinkUserInfoKey = "deep_link"

  @available(iOS 16.1, *)
  private var activity: Activity<LiveActivityAttributes>?

  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    configureNotifications()
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
    guard let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "LiveActivityChannel")
    else {
      return
    }

    let channel = FlutterMethodChannel(name: "live_activity", binaryMessenger: registrar.messenger())
    self.channel = channel
    channel.setMethodCallHandler { [weak self] call, result in
      self?.handleMethodCall(call, result: result)
    }
  }

  override func userNotificationCenter(
    _ center: UNUserNotificationCenter,
    willPresent notification: UNNotification,
    withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void
  ) {
    guard notification.request.identifier == completionNotificationIdentifier else {
      super.userNotificationCenter(center, willPresent: notification, withCompletionHandler: completionHandler)
      return
    }

    completionHandler([])
  }

  override func userNotificationCenter(
    _ center: UNUserNotificationCenter,
    didReceive response: UNNotificationResponse,
    withCompletionHandler completionHandler: @escaping () -> Void
  ) {
    guard response.notification.request.identifier == completionNotificationIdentifier else {
      super.userNotificationCenter(center, didReceive: response, withCompletionHandler: completionHandler)
      return
    }

    defer { completionHandler() }

    guard
      let deepLink = response.notification.request.content.userInfo[deepLinkUserInfoKey] as? String,
      let url = URL(string: deepLink)
    else {
      return
    }

    DispatchQueue.main.async {
      UIApplication.shared.open(url, options: [:], completionHandler: nil)
    }
  }

  private func handleMethodCall(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    guard #available(iOS 16.1, *) else {
      result(
        FlutterError(
          code: "unsupported_ios_version",
          message: "Live Activity requires iOS 16.1 or newer.",
          details: nil
        ))
      return
    }

    guard let contentState = parseContentState(from: call.arguments) else {
      result(
        FlutterError(
          code: "invalid_arguments",
          message:
            "Arguments must include step, title, description, floorFrom, floorTo, etaSeconds, batteryLevel, and progress.",
          details: nil
        ))
      return
    }

    switch call.method {
    case "start":
      Task { [weak self] in
        await self?.startActivity(contentState: contentState, result: result)
      }
    case "update":
      Task { [weak self] in
        await self?.updateActivity(contentState: contentState, result: result)
      }
    case "end":
      Task { [weak self] in
        await self?.endActivity(contentState: contentState, result: result)
      }
    default:
      result(FlutterMethodNotImplemented)
    }
  }

  private func parseContentState(from arguments: Any?) -> LiveActivityAttributes.ContentState? {
    guard let payload = arguments as? [String: Any],
      let title = payload["title"] as? String,
      let description = payload["description"] as? String,
      let step = decodeInt(payload["step"]),
      let floorFrom = decodeInt(payload["floorFrom"]),
      let floorTo = decodeInt(payload["floorTo"]),
      let etaSeconds = decodeInt(payload["etaSeconds"]),
      let batteryLevel = decodeDouble(payload["batteryLevel"]),
      let progress = decodeDouble(payload["progress"])
    else {
      return nil
    }

    return LiveActivityAttributes.ContentState(
      step: step,
      title: title,
      description: description,
      floorFrom: floorFrom,
      floorTo: floorTo,
      etaSeconds: etaSeconds,
      batteryLevel: batteryLevel,
      progress: progress
    )
  }

  private func decodeInt(_ value: Any?) -> Int? {
    if let intValue = value as? Int {
      return intValue
    }
    if let number = value as? NSNumber {
      return number.intValue
    }
    if let text = value as? String {
      return Int(text)
    }
    return nil
  }

  private func decodeDouble(_ value: Any?) -> Double? {
    if let doubleValue = value as? Double {
      return doubleValue
    }
    if let number = value as? NSNumber {
      return number.doubleValue
    }
    if let text = value as? String {
      return Double(text)
    }
    return nil
  }

  @available(iOS 16.1, *)
  private func startActivity(
    contentState: LiveActivityAttributes.ContentState,
    result: @escaping FlutterResult
  ) async {
    clearCompletionNotifications()

    if let currentActivity = activity {
      await end(currentActivity: currentActivity, with: contentState, dismissalPolicy: .immediate)
      activity = nil
    }

    guard ActivityAuthorizationInfo().areActivitiesEnabled else {
      result(
        FlutterError(
          code: "activity_not_allowed",
          message: "Live Activities are disabled on this device.",
          details: nil
        ))
      return
    }

    do {
      activity = try requestActivity(contentState: contentState)
      await syncNotifications(for: contentState)
      result(nil)
    } catch {
      result(
        FlutterError(
          code: "activity_start_failed",
          message: error.localizedDescription,
          details: nil
        ))
    }
  }

  @available(iOS 16.1, *)
  private func updateActivity(
    contentState: LiveActivityAttributes.ContentState,
    result: @escaping FlutterResult
  ) async {
    guard let currentActivity = activity else {
      result(
        FlutterError(
          code: "activity_not_found",
          message: "No active Live Activity found to update.",
          details: nil
        ))
      return
    }

    await update(currentActivity: currentActivity, with: contentState)
    await syncNotifications(for: contentState)
    result(nil)
  }

  @available(iOS 16.1, *)
  private func endActivity(
    contentState: LiveActivityAttributes.ContentState,
    result: @escaping FlutterResult
  ) async {
    guard let currentActivity = activity else {
      clearCompletionNotifications()
      result(nil)
      return
    }

    await end(currentActivity: currentActivity, with: contentState, dismissalPolicy: .default)
    activity = nil

    if isCompleted(contentState) {
      await notifyCompletionIfBackground(contentState)
    } else {
      clearCompletionNotifications()
    }

    result(nil)
  }

  @available(iOS 16.1, *)
  private func requestActivity(
    contentState: LiveActivityAttributes.ContentState
  ) throws -> Activity<LiveActivityAttributes> {
    let attributes = LiveActivityAttributes()
    if #available(iOS 16.2, *) {
      let content = ActivityContent(state: contentState, staleDate: nil)
      return try Activity.request(attributes: attributes, content: content, pushType: nil)
    }
    return try Activity.request(attributes: attributes, contentState: contentState, pushType: nil)
  }

  @available(iOS 16.1, *)
  private func update(
    currentActivity: Activity<LiveActivityAttributes>,
    with contentState: LiveActivityAttributes.ContentState
  ) async {
    if #available(iOS 16.2, *) {
      let content = ActivityContent(state: contentState, staleDate: nil)
      await currentActivity.update(content)
      return
    }
    await currentActivity.update(using: contentState)
  }

  @available(iOS 16.1, *)
  private func end(
    currentActivity: Activity<LiveActivityAttributes>,
    with contentState: LiveActivityAttributes.ContentState,
    dismissalPolicy: ActivityUIDismissalPolicy
  ) async {
    if #available(iOS 16.2, *) {
      let content = ActivityContent(state: contentState, staleDate: nil)
      await currentActivity.end(content, dismissalPolicy: dismissalPolicy)
      return
    }
    await currentActivity.end(using: contentState, dismissalPolicy: dismissalPolicy)
  }

  private func configureNotifications() {
    let center = UNUserNotificationCenter.current()
    center.delegate = self
    center.requestAuthorization(options: [.alert, .sound, .badge]) { _, _ in }
  }

  @available(iOS 16.1, *)
  private func syncNotifications(for contentState: LiveActivityAttributes.ContentState) async {
    if isCompleted(contentState) {
      await notifyCompletionIfBackground(contentState)
      return
    }
    scheduleCompletionNotification(for: contentState, immediate: false)
  }

  @available(iOS 16.1, *)
  private func notifyCompletionIfBackground(_ contentState: LiveActivityAttributes.ContentState) async {
    clearCompletionNotifications()

    let isForeground = await MainActor.run {
      UIApplication.shared.applicationState == .active
    }
    guard !isForeground else {
      return
    }

    scheduleCompletionNotification(for: contentState, immediate: true)
  }

  @available(iOS 16.1, *)
  private func scheduleCompletionNotification(
    for contentState: LiveActivityAttributes.ContentState,
    immediate: Bool
  ) {
    let center = UNUserNotificationCenter.current()
    center.removePendingNotificationRequests(withIdentifiers: [completionNotificationIdentifier])

    let content = UNMutableNotificationContent()
    content.title = "DELIVERY COMPLETED"
    content.body = "Package successfully delivered on Floor \(contentState.floorTo)."
    content.sound = UNNotificationSound(named: completionSoundName)
    content.userInfo = [
      deepLinkUserInfoKey: "myapp://detail/\(max(contentState.step, 4))"
    ]

    if #available(iOS 15.0, *) {
      content.interruptionLevel = .timeSensitive
    }

    let timeInterval = TimeInterval(immediate ? 1 : max(1, contentState.etaSeconds))
    let trigger = UNTimeIntervalNotificationTrigger(timeInterval: timeInterval, repeats: false)
    let request = UNNotificationRequest(
      identifier: completionNotificationIdentifier,
      content: content,
      trigger: trigger
    )

    center.add(request)
  }

  private func clearCompletionNotifications() {
    let center = UNUserNotificationCenter.current()
    center.removePendingNotificationRequests(withIdentifiers: [completionNotificationIdentifier])
    center.removeDeliveredNotifications(withIdentifiers: [completionNotificationIdentifier])
  }

  @available(iOS 16.1, *)
  private func isCompleted(_ contentState: LiveActivityAttributes.ContentState) -> Bool {
    contentState.step >= 4 || contentState.progress >= 1.0
  }
}
