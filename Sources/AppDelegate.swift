import AppKit
import UserNotifications

final class AppDelegate: NSObject, NSApplicationDelegate, UNUserNotificationCenterDelegate {

    private let provider = ServiceProvider()
    private var idleTimer: Timer?

    func applicationDidFinishLaunching(_ notification: Notification) {
        // Register the right-click service with the system.
        NSApp.servicesProvider = provider
        UNUserNotificationCenter.current().delegate = self

        // This is a tool, not a resident service: it only needs to stay
        // alive while a right-click request is being handled. If no request
        // arrives shortly after launch (e.g. the app was opened manually),
        // quit quietly instead of lingering in the background.
        provider.onHandled = { [weak self] in self?.finishAfterHandling() }
        idleTimer = Timer.scheduledTimer(withTimeInterval: 10, repeats: false) { [weak self] _ in
            self?.finishAfterHandling()
        }
    }

    private func finishAfterHandling() {
        guard idleTimer != nil else { return }
        idleTimer?.invalidate()
        idleTimer = nil
        // Give the completion notification a moment to be posted, then exit.
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
            NSApp.terminate(nil)
        }
    }

    func applicationSupportsSecureRestorableState(_ app: NSApplication) -> Bool {
        true
    }

    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool {
        true
    }

    // Show notifications even while this agent is not frontmost.
    func userNotificationCenter(_ center: UNUserNotificationCenter,
                                willPresent notification: UNNotification,
                                withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void) {
        completionHandler([.banner, .sound])
    }
}
