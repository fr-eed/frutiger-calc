import AppKit
import SwiftUI

@main
struct CalculatorApp: App {
    @NSApplicationDelegateAdaptor(AppActivationDelegate.self) var activationDelegate

    var body: some Scene {
        Window("Calculator", id: "calculator") {
            KeypadView()
                .frame(maxHeight: .infinity, alignment: .bottom)
                .glassEffect(.clear, in: .rect(cornerRadius: 28))
                .containerBackground(.clear, for: .window)
                .ignoresSafeArea()
                .windowFullScreenBehavior(.disabled)
                .windowResizeBehavior(.disabled)
        }
        .windowStyle(.hiddenTitleBar)
        .windowResizability(.contentSize)
    }
}

final class AppActivationDelegate: NSObject, NSApplicationDelegate {
    func applicationDidFinishLaunching(_ notification: Notification) {
        let application = NSApplication.shared

        application.setActivationPolicy(.regular)
        application.activate()
    }

    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool {
        return true
    }

    func applicationDidBecomeActive(_ notification: Notification) {
        disableZoomButtons()
        removeWindowShadows()
    }

    func removeWindowShadows() {
        let windows = NSApplication.shared.windows

        for window in windows {
            window.hasShadow = false
        }
    }

    func disableZoomButtons() {
        let windows = NSApplication.shared.windows

        for window in windows {
            let zoomButton = window.standardWindowButton(.zoomButton)

            zoomButton?.isEnabled = false
        }
    }
}
