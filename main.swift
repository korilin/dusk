import AppKit

@MainActor
final class DisplaySleepDelegate: NSObject, NSApplicationDelegate {
    private var item: NSStatusItem!

    func applicationDidFinishLaunching(_ notification: Notification) {
        item = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        guard let button = item.button else { return }
        if let icon = NSImage(named: "DuskTemplate") {
            icon.isTemplate = true
            icon.size = NSSize(width: 18, height: 18)
            icon.accessibilityDescription = "Dusk 熄屏菜单"
            button.image = icon
        } else {
            button.title = "熄屏"
        }
        button.toolTip = "Dusk · 打开熄屏菜单"

        let menu = NSMenu()
        menu.addItem(withTitle: "熄屏", action: #selector(sleepDisplay), keyEquivalent: "").target = self
        menu.addItem(.separator())
        menu.addItem(withTitle: "退出工具", action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q").target = NSApp
        item.menu = menu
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
