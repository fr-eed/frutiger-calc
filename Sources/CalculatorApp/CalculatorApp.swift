import AppKit
import SwiftUI

@main
struct CalculatorApp: App {
    @NSApplicationDelegateAdaptor(AppActivationDelegate.self) var activationDelegate

    var body: some Scene {
        Window("Frutiger Calc", id: "calculator") {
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
        .commands {
            CommandGroup(replacing: .appInfo) {
                Button("About Frutiger Calc") {
                    showAboutPanel()
                }
            }
        }
    }
}

@MainActor
func showAboutPanel() {
    let application = NSApplication.shared

    let panelOptions: [NSApplication.AboutPanelOptionKey: Any] = [
        .applicationName: "Frutiger Calc",
        .applicationVersion: appVersion,
        .version: ""
    ]

    application.orderFrontStandardAboutPanel(options: panelOptions)
    application.activate()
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
