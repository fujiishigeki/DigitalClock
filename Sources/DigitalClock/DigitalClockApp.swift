import SwiftUI
import AppKit

@main
struct DigitalClockApp: App {
    var body: some Scene {
        Window("Digital Clock", id: "main") {
            ContentView()
        }
        .defaultSize(width: 560, height: 280)
        .windowResizability(.contentSize)
        .commands {
            CommandGroup(replacing: .appInfo) {
                Button(Localization.text("About Digital Clock")) {
                    NSApp.orderFrontStandardAboutPanel(nil)
                }
            }
            CommandGroup(after: .newItem) {
                Button(Localization.text("Always on Top")) {
                    UserDefaults.standard.set(
                        !(UserDefaults.standard.bool(forKey: "alwaysOnTop")),
                        forKey: "alwaysOnTop"
                    )
                }
                .keyboardShortcut("t", modifiers: [.command, .option])
            }
        }

        Settings {
            SettingsView()
        }
    }
}

/// Only the main clock embeds this view.
struct ClockWindowLevel: NSViewRepresentable {
    let floating: Bool

    func makeNSView(context: Context) -> WindowProbe {
        WindowProbe()
    }

    func updateNSView(_ view: WindowProbe, context: Context) {
        view.floating = floating
    }

    final class WindowProbe: NSView {
        var floating = false {
            didSet {
                if oldValue != floating { applyLevel() }
            }
        }

        override func viewDidMoveToWindow() {
            super.viewDidMoveToWindow()
            applyLevel()
        }

        private func applyLevel() {
            guard let window else { return }
            window.level = floating ? .floating : .normal
            let flags: NSWindow.CollectionBehavior = [
                .canJoinAllSpaces, .fullScreenAuxiliary
            ]
            if floating {
                window.collectionBehavior.formUnion(flags)
            } else {
                window.collectionBehavior.subtract(flags)
            }
        }
    }
}
