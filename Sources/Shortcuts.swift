import Cocoa

// State shared between the main run loop and the serial navigation queue.
private final class Generation {
    private let lock = NSLock()
    private var value: UInt64 = 0
    var current: UInt64 {
        lock.lock()
        defer { lock.unlock() }
        return value
    }
    func cancel() {
        lock.lock()
        value &+= 1
        lock.unlock()
    }
}

final class Shortcuts {
    private let queue = DispatchQueue(label: "CodexTOC.navigation", qos: .userInitiated)
    private let generation = Generation()
    private var tap: CFMachPort?
    private var source: CFRunLoopSource?
    private var pid: pid_t = 0
    private var swallowed = Set<UInt16>()
    private var pending = 0
    private var session: Transcript?
    private var navigator: Navigator?
    var holdIndicator: () -> Void = {}
    var indicator: (CGRect?) -> Void = { _ in }
    var status: (String) -> Void = { _ in }
    var enabled = true {
        didSet { if !enabled { stop() } }
    }
    var listening: Bool { tap != nil }

    func refresh() {
        guard enabled, AXIsProcessTrusted(),
              let target = NSRunningApplication.runningApplications(withBundleIdentifier: Transcript.bundleID)
                .first(where: { !$0.isTerminated && $0.activationPolicy == .regular }) else {
            if tap != nil { stop() }
            return
        }
        if target.processIdentifier == pid, let tap {
            if !CGEvent.tapIsEnabled(tap: tap) { CGEvent.tapEnable(tap: tap, enable: true) }
            return
        }
        stop()
        let mask: CGEventMask = [CGEventType.keyDown, .keyUp, .scrollWheel, .leftMouseDown, .rightMouseDown]
            .reduce(0) { $0 | (1 << $1.rawValue) }
        // A per-process tap never receives events addressed to another app.
        guard let port = CGEvent.tapCreateForPid(pid: target.processIdentifier, place: .headInsertEventTap,
            options: .defaultTap, eventsOfInterest: mask, callback: { _, type, event, ptr in
                let owner = Unmanaged<Shortcuts>.fromOpaque(ptr!).takeUnretainedValue()
                return owner.handle(type, event) ? nil : Unmanaged.passUnretained(event)
            }, userInfo: Unmanaged.passUnretained(self).toOpaque()) else { return }
        let runSource = CFMachPortCreateRunLoopSource(nil, port, 0)
        CFRunLoopAddSource(CFRunLoopGetMain(), runSource, .commonModes)
        pid = target.processIdentifier
        tap = port
        source = runSource
        CGEvent.tapEnable(tap: port, enable: true)
    }

    func cancel() {
        if pending > 0 && navigator != nil { status("已中断") }
        generation.cancel()
        indicator(nil)
        session = nil
        navigator = nil
    }

    func stop() {
        cancel()
        if let source { CFRunLoopRemoveSource(CFRunLoopGetMain(), source, .commonModes) }
        if let tap { CFMachPortInvalidate(tap) }
        source = nil
        tap = nil
        pid = 0
        swallowed.removeAll()
    }

    private func handle(_ type: CGEventType, _ event: CGEvent) -> Bool {
        if type == .tapDisabledByTimeout || type == .tapDisabledByUserInput {
            cancel()
            if let tap { CGEvent.tapEnable(tap: tap, enable: true) }
            return false
        }
        if event.getIntegerValueField(.eventSourceUserData) == NativeKeys.marker { return false }
        guard type == .keyDown || type == .keyUp else { cancel(); return false }
        let code = UInt16(truncatingIfNeeded: event.getIntegerValueField(.keyboardEventKeycode))
        if type == .keyUp { return swallowed.remove(code) != nil }
        guard let command = Command(rawValue: code), enabled, pid > 0,
              NSWorkspace.shared.frontmostApplication?.processIdentifier == pid,
              event.flags.intersection([.maskCommand, .maskShift, .maskControl, .maskAlternate]).isEmpty
        else { cancel(); return false }
        if event.getIntegerValueField(.keyboardEventAutorepeat) != 0 { return swallowed.contains(code) }
        if session?.valid() != true {
            cancel()
            session = Transcript(pid: pid)
        }
        guard let thread = session,
              Gate.accepts(front: NSWorkspace.shared.frontmostApplication?.processIdentifier == pid,
                           enabled: enabled, modified: false, editing: thread.editing(),
                           inThread: thread.valid(), code: code) else { cancel(); return false }
        if command == .home || command == .end { generation.cancel(); navigator = nil }
        swallowed.insert(code)
        guard pending < 8 else { return true }
        if command == .previous || command == .next { holdIndicator() }
        else { indicator(nil) }
        let id = generation.current
        let token = generation
        let target = pid
        if navigator == nil {
            navigator = Navigator(thread) {
                token.current == id && NSWorkspace.shared.frontmostApplication?.processIdentifier == target
            }
        }
        guard let worker = navigator else { return false }
        let queued = pending > 0
        pending += 1
        status("正在定位 · " + command.title)
        queue.async { [weak self] in
            let result = worker.run(command, queued: queued)
            DispatchQueue.main.async { [weak self] in
                guard let self else { return }
                self.pending -= 1
                guard token.current == id else { return }
                if NSWorkspace.shared.frontmostApplication?.processIdentifier == target {
                    if self.pending == 0 { self.indicator(result.indicator) }
                    else if result.indicator != nil {
                        self.indicator(result.indicator)
                        self.holdIndicator()
                    }
                }
                switch result.outcome {
                case .reached: self.status("已定位 · " + command.title)
                case .constrained: self.status("已到滚动边界 · 无法完全对齐")
                case .boundary: self.status(command.forward ? "已到末尾" : "已到开头")
                case .interrupted: self.status("已中断")
                case .stalled, .limit, .unavailable: self.status("未能定位 · 请稍后重试")
                }
            }
        }
        return true
    }
}
