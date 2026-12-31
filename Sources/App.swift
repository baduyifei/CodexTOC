import Cocoa

@main
final class App: NSObject, NSApplicationDelegate {
    private var item: NSStatusItem!
    private let shortcuts = Shortcuts()
    private let state = NSMenuItem(title: "准备中", action: nil, keyEquivalent: "")
    private let recent = NSMenuItem(title: "等待快捷键", action: nil, keyEquivalent: "")
    private let toggle = NSMenuItem(title: "暂停快捷键", action: #selector(pause), keyEquivalent: "")
    private let permission = NSMenuItem(title: "打开辅助功能设置…", action: #selector(settings), keyEquivalent: "")
    private var timer: Timer?
    private var highlight: NSPanel?
    private var dismiss: Timer?

    private func mark(_ rect: CGRect?) {
        dismiss?.invalidate()
        highlight?.orderOut(nil)
        guard let rect, let height = NSScreen.screens.first?.frame.height else { return }
        let frame = CGRect(x: rect.minX, y: height - rect.maxY, width: rect.width, height: rect.height)
        if highlight == nil {
            let panel = NSPanel(contentRect: frame, styleMask: [.borderless,.nonactivatingPanel],
                                backing: .buffered, defer: false)
            panel.backgroundColor = .clear
            panel.isOpaque = false
            panel.hasShadow = false
            panel.ignoresMouseEvents = true
            panel.hidesOnDeactivate = false
            panel.level = .floating
            panel.collectionBehavior = [.transient, .ignoresCycle, .moveToActiveSpace]
            panel.contentView?.wantsLayer = true
            panel.contentView?.layer?.cornerRadius = 2
            panel.contentView?.layer?.backgroundColor = NSColor.systemTeal.cgColor
            highlight = panel
        }
        highlight?.setFrame(frame, display: true)
        highlight?.orderFrontRegardless()
        dismiss = Timer.scheduledTimer(withTimeInterval: 0.9, repeats: false) { [weak self] _ in
            self?.highlight?.orderOut(nil)
        }
    }

    static func main() {
        let app = NSApplication.shared
        let delegate = App()
        app.delegate = delegate
        app.setActivationPolicy(.accessory)
        withExtendedLifetime(delegate) { app.run() }
    }

    func applicationDidFinishLaunching(_ notification: Notification) {
        if NSRunningApplication.runningApplications(withBundleIdentifier: Bundle.main.bundleIdentifier ?? "")
            .contains(where: { $0.processIdentifier != getpid() }) {
            NSApp.terminate(nil)
            return
        }
        item = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        let menu = NSMenu()
        let version = Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "Dev"
        menu.addItem(withTitle: "CodexTOC   " + version, action: nil, keyEquivalent: "")
        menu.addItem(state)
        menu.addItem(recent)
        menu.addItem(.separator())
        for label in ["↖   Home          会话开头", "↘   End              会话底部",
                      "⇞   Page Up      上一条提问", "⇟   Page Down  下一条提问"] {
            menu.addItem(withTitle: label, action: nil, keyEquivalent: "")
        }
        menu.addItem(.separator())
        for entry in [toggle, permission, NSMenuItem(title: "退出 CodexTOC", action: #selector(quit), keyEquivalent: "q")] {
            entry.target = self
            menu.addItem(entry)
        }
        item.menu = menu
        shortcuts.indicator = { [weak self] rect in self?.mark(rect) }
        shortcuts.status = { [weak self] message in self?.recent.title = message }
        NSWorkspace.shared.notificationCenter.addObserver(self, selector: #selector(switched(_:)),
            name: NSWorkspace.didActivateApplicationNotification, object: nil)
        update()
        timer = Timer.scheduledTimer(withTimeInterval: 2, repeats: true) { [weak self] _ in self?.update() }
    }

    @objc private func switched(_ notification: Notification) {
        if NSWorkspace.shared.frontmostApplication?.bundleIdentifier != Transcript.bundleID {
            shortcuts.cancel()
        }
    }

    private func update() {
        shortcuts.refresh()
        let trusted = AXIsProcessTrusted()
        let icon: String
        if !shortcuts.enabled {
            state.title = "已暂停"
            icon = "pause.circle"
        } else if !trusted {
            state.title = "需要授权辅助功能"
            icon = "exclamationmark.triangle"
        } else if shortcuts.listening {
            state.title = "已启用 · 仅在 Codex 中生效"
            icon = "list.bullet.indent"
        } else {
            state.title = "等待 Codex 或键盘权限"
            icon = "list.bullet"
        }
        permission.isHidden = trusted && shortcuts.listening
        toggle.title = shortcuts.enabled ? "暂停快捷键" : "恢复快捷键"
        item.button?.toolTip = "CodexTOC · " + state.title
        item.button?.image = NSImage(systemSymbolName: icon, accessibilityDescription: "CodexTOC")
        if item.button?.image == nil { item.button?.title = "TOC" }
    }

    @objc private func pause() {
        shortcuts.enabled.toggle()
        recent.title = "等待快捷键"
        update()
    }

    @objc private func settings() {
        let options = [kAXTrustedCheckOptionPrompt.takeUnretainedValue() as String: true]
        _ = AXIsProcessTrustedWithOptions(options as CFDictionary)
        if let url = URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility") {
            NSWorkspace.shared.open(url)
        }
    }

    @objc private func quit() { NSApp.terminate(nil) }
    func applicationWillTerminate(_ notification: Notification) {
        shortcuts.stop()
        timer?.invalidate()
        NSWorkspace.shared.notificationCenter.removeObserver(self)
    }
}
