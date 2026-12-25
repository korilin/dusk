import AppKit

@MainActor
final class DisplaySleepDelegate: NSObject, NSApplicationDelegate {
    private var item: NSStatusItem!

    func applicationDidFinishLaunching(_ notification: Notification) {
        item = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        guard let button = item.button else { return }
        if let icon = NSImage(systemSymbolName: "display", accessibilityDescription: "关闭显示器") {
            button.image = icon
        } else {
            button.title = "息屏"
        }
        button.toolTip = "点击息屏 · 右键打开菜单"
        button.target = self
        button.action = #selector(click(_:))
        button.sendAction(on: [.leftMouseUp, .rightMouseUp])
    }

    @objc private func click(_ sender: NSStatusBarButton) {
        let event = NSApp.currentEvent
        if event?.type == .rightMouseUp || event?.modifierFlags.contains(.control) == true {
            let menu = NSMenu()
            menu.addItem(withTitle: "立即息屏", action: #selector(sleepDisplay), keyEquivalent: "").target = self
            menu.addItem(.separator())
            menu.addItem(withTitle: "退出 Dusk", action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q").target = NSApp
            item.menu = menu
            defer { item.menu = nil }
            sender.performClick(nil)
        } else {
            sleepDisplay()
        }
    }

    @objc private func sleepDisplay() {
        let task = Process()
        task.executableURL = URL(fileURLWithPath: "/usr/bin/pmset")
        task.arguments = ["displaysleepnow"]
        task.terminationHandler = { process in
            let status = process.terminationStatus
            if status != 0 {
                DispatchQueue.main.async { Self.showError("pmset 退出码为 \(status)") }
            }
        }
        do { try task.run() }
        catch { Self.showError(error.localizedDescription) }
    }

    private static func showError(_ message: String) {
        let alert = NSAlert()
        alert.messageText = "无法关闭显示器"
        alert.informativeText = message
        NSApp.activate()
        alert.runModal()
    }
}

let app = NSApplication.shared
let delegate = DisplaySleepDelegate()
app.delegate = delegate
app.run()
