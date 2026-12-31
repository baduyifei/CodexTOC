import Cocoa

enum Outcome: String {
    case reached, boundary, interrupted, unavailable, stalled, limit
}

struct NavigationResult {
    let outcome: Outcome
    let scans: Int
    let bubble: Bubble?
    let indicator: CGRect?
}

// Run serially off the main thread. Native shortcuts are scoped
// to one PID. AX supplies postconditions and a fallback without mouse clicks.
final class Navigator {
    let thread: Transcript
    private var cursor: Bubble?
    private var ordinal: Int?
    private let allowed: () -> Bool
    private let useNative: Bool
    private let report: (Snapshot) -> Void

    init(_ thread: Transcript, useNative: Bool = true, allowed: @escaping () -> Bool, report: @escaping (Snapshot) -> Void = { _ in }) {
        self.thread = thread
        self.useNative = useNative
        self.allowed = allowed
        self.report = report
    }

    private func send(_ command: Command) -> Bool {
        guard let (down, up) = NativeKeys.events(for: command),
              thread.valid(), !thread.editing(), allowed() else { return false }
        down.postToPid(thread.pid)
        up.postToPid(thread.pid)
        return true
    }

    private func apply(_ element: AX, press: Bool = false) -> Bool {
        guard allowed(), thread.valid(), allowed() else { return false }
        return AXUIElementPerformAction(element, (press ? "AXPress" : "AXScrollToVisible") as CFString) == .success
    }

    private func sample(after old: Snapshot? = nil) -> Snapshot? {
        var previous: Snapshot?
        for tick in 0..<10 {
            if old != nil { Thread.sleep(forTimeInterval: tick == 0 ? 0.085 : 0.045) }
            guard allowed() else { return nil }
            guard let current = thread.read() else {
                if old == nil || !thread.valid() { return nil }
                continue
            }
            if old == nil || (tick >= 3 && previous?.signature == current.signature && current.signature != old?.signature) {
                report(current)
                return current
            }
            previous = current
        }
        if let s = previous { report(s) }
        return previous
    }

    private func reveal(_ target: Bubble, node: AX, in initial: Snapshot) -> Bubble? {
        var state = initial
        var b = target
        let p = initial.page
        if !p.visible(b) || b.y + b.height > p.bottom - 6 {
            guard apply(node), let moved = sample(after: state),
                  let updated = moved.page.bubbles.first(where: { $0.id == b.id }) else { return nil }
            b = updated
            state = moved
        }
        // Chromium centers a requested element. A short following paragraph can
        // put the prompt near the top, leaving room for its answer below.
        let page = state.page
        if page.visible(b), !page.atStart, !page.atEnd, b.y > page.readingLine + 75,
           let i = state.rows.firstIndex(where: { CFEqual($0, node) }) {
            let offset = (page.bottom - page.top) / 2 - 55
            let choices = state.rows.dropFirst(i + 1).prefix(16).prefix { row in
                !row.classes.contains("bg-user-message")
            }.filter { item in
                let box = item.rect
                return box.height > 3 && box.height < 85 && box.maxY > page.bottom + 2 &&
                    box.midY > b.y + 40 && box.midY <= b.y + offset + 9
            }
            if let helper = choices.last, apply(helper), let moved = sample(after: state) {
                if let aligned = moved.page.bubbles.first(where: { $0.id == b.id }), moved.page.visible(aligned) {
                    return aligned
                }
                guard apply(node), let back = sample(after: moved) else { return nil }
                return back.page.bubbles.first(where: { $0.id == b.id && back.page.visible($0) })
            }
        }
        if page.visible(b) { return b }
        // For a taller-than-viewport prompt use its leading accessibility heading.
        if let i = state.rows.firstIndex(where: { CFEqual($0, node) }),
           let heading = state.rows.prefix(i).suffix(4).last(where: { $0.role == "AXHeading" && $0.classes.contains("sr-only") }),
           apply(heading), let moved = sample(after: state) {
            return moved.page.bubbles.first { $0.id == b.id && moved.page.visible($0) }
        }
        return nil
    }

    // Wait beyond the first stable AX tree. During a large jump Chromium may
    // briefly hold still on an intermediate page before remounting the target.
    private func nativeSnapshot(from initial: Snapshot) -> Snapshot? {
        guard var moved = sample(after: initial) else { return nil }
        var settled = 0
        for _ in 0..<7 {
            guard allowed() else { return nil }
            Thread.sleep(forTimeInterval: 0.085)
            guard let next = thread.read() else { continue }
            let ready = moved.signature == next.signature && next.page.bubbles.contains(where: next.page.visible)
            moved = next
            // Require two quiet intervals before taking a screen coordinate.
            settled = ready ? settled + 1 : 0
            if settled >= 2 { break }
        }
        return moved
    }

    func run(_ command: Command) -> NavigationResult {
        var scans = 0
        func result(_ outcome: Outcome, _ target: Bubble? = nil) -> NavigationResult {
            if outcome == .reached { cursor = target }
            var indicator: CGRect?
            // The client can resize a virtual row after its scroll animation.
            if target != nil && !thread.markers().isEmpty {
                Thread.sleep(forTimeInterval: 0.30)
            }
            if let b = target, allowed(), let snapshot = thread.read(), let element = snapshot.targets[b.id] {
                var rect = element.rect
                if let actual = snapshot.page.bubbles.first(where: { $0.id == b.id }) {
                    if snapshot.page.visible(actual) { cursor = actual }
                    else if let repaired = reveal(actual, node: element, in: snapshot) {
                        cursor = repaired
                        rect = element.rect
                    } else { return NavigationResult(outcome: .stalled, scans: scans, bubble: nil, indicator: nil) }
                }
                let y = max(rect.minY, snapshot.page.top + 18)
                let h = min(42, min(rect.maxY, snapshot.page.bottom) - y)
                if h > 5 { indicator = CGRect(x: rect.maxX + 5, y: y, width: 4, height: h) }
            }
            return NavigationResult(outcome: outcome, scans: scans, bubble: target, indicator: indicator)
        }
        guard allowed(), var state = sample() else { return result(.unavailable) }
        let deadline = ProcessInfo.processInfo.systemUptime + 25
        let forward = command.forward
        let paging = command == .next || command == .previous
        let oldIDs = Set(state.page.bubbles.map(\.id))
        let rail = thread.markers()
        if command == .home { ordinal = rail.isEmpty ? nil : 0 }
        if command == .end { ordinal = nil }
        if paging && !rail.isEmpty {
            if state.page.atStart && cursor == nil { ordinal = 0 }
            if state.page.atEnd && cursor == nil { ordinal = rail.count }
            if let i = ordinal {
                let dest = i + (forward ? 1 : -1)
                if !rail.indices.contains(dest) { return result(.boundary) }
                let button = rail[dest]
                let label = button.value("Title") as? String ?? ""
                if button.role == "AXButton", MarkerLabel.matches(label, position: dest + 1),
                   apply(button, press: true), let moved = nativeSnapshot(from: state) {
                    let visible = moved.page.bubbles.filter(moved.page.visible)
                    let expected = state.page.target(command, cursor: cursor)
                    // A native jump can leave the requested bubble clipped
                    // above the viewport. Recover it before choosing a neighbour.
                    if let expected, let row = moved.page.bubbles.first(where: { $0.id == expected.id }),
                       !moved.page.visible(row), let node = moved.targets[row.id],
                       let recovered = reveal(row, node: node, in: moved) {
                        ordinal = dest
                        return result(.reached, recovered)
                    }
                    let match = visible.first(where: { $0.id == expected?.id }) ??
                        visible.min { abs($0.y - moved.page.readingLine) < abs($1.y - moved.page.readingLine) }
                    if let match, (match.id != cursor?.id || visible.count == 1 && expected?.id == match.id) {
                        ordinal = dest
                        return result(.reached, match)
                    }
                    if moved.signature != state.signature { ordinal = nil; return result(.stalled) }
                }
                ordinal = nil
            }
        }
        if command == .home && !state.page.atStart, let first = rail.first,
           apply(first, press: true), let moved = nativeSnapshot(from: state) {
            if moved.page.atStart { return result(.reached) }
            state = moved
        }
        if useNative && command == .home && !state.page.atStart && allowed() &&
            !thread.editing() && thread.valid() {
            // A Home key delivered to an empty composer only moves its caret.
            // Focus the scroll region and retry when history prepends another page.
            if AXUIElementSetAttributeValue(thread.region, "AXFocused" as CFString, kCFBooleanTrue) == .success {
                Thread.sleep(forTimeInterval: 0.055)
                for _ in 0..<8 {
                    guard let focus = thread.app.element("FocusedUIElement"), CFEqual(focus, thread.region),
                          send(.home) else { break }
                    let before = state.signature
                    var identical = 0
                    for step in 0..<15 {
                        Thread.sleep(forTimeInterval: 0.085)
                        guard allowed(), thread.valid() else { return result(.interrupted) }
                        guard let moved = thread.read() else { continue }
                        identical = state.signature == moved.signature ? identical + 1 : 0
                        state = moved
                        if identical >= 2 && step >= 6 { break }
                    }
                    if state.page.atStart { return result(.reached) }
                    if state.signature == before { break }
                }
            }
        }
        // With no ordinal, prefer a known adjacent AX node. If it is not
        // mounted, Option+Arrow can ask Codex to load the neighbouring turn.
        if useNative && paging && !state.page.atStart && !state.page.atEnd &&
            state.page.target(command, cursor: cursor) == nil && !rail.isEmpty && send(command) {
            guard let moved = nativeSnapshot(from: state) else { return result(.interrupted) }
            if state.signature != moved.signature {
                let visible = moved.page.bubbles.filter(moved.page.visible)
                if let match = visible.min(by: { abs($0.y - moved.page.readingLine) < abs($1.y - moved.page.readingLine) }),
                   match.id != cursor?.id { return result(.reached, match) }
                if forward ? moved.page.atEnd : moved.page.atStart { return result(.boundary) }
                return result(.stalled)
            }
            state = moved
        }
        var stalled = 0
        while scans < 128 && ProcessInfo.processInfo.systemUptime < deadline {
            guard allowed(), thread.valid() else { return result(.interrupted) }
            let page = state.page
            let atEdge = forward ? page.atEnd : page.atStart
            if paging {
                let candidate = scans == 0 ? page.target(command, cursor: cursor)
                    : page.discovered(forward: forward, excluding: oldIDs)
                if let target = candidate, let node = state.targets[target.id] {
                    if let b = reveal(target, node: node, in: state) { return result(.reached, b) }
                    guard allowed(), let fresh = sample() else { return result(.interrupted) }
                    // A reflow can unmount the very row we just tried to reveal.
                    // Resume at the new edge rather than using the stale reference.
                    if fresh.targets[target.id] == nil && fresh.signature != state.signature {
                        state = fresh
                        scans += 1
                        continue
                    }
                    return result(.stalled)
                }
            }
            if atEdge { return result(paging ? .boundary : .reached) }
            let clicked = command == .end && state.down != nil
            let rows = forward ? Array(state.rows.reversed()) : state.rows
            guard let edge = clicked ? state.down : rows.dropFirst(stalled).first else { return result(.stalled) }
            guard apply(edge, press: clicked), let moved = sample(after: state) else { return result(.interrupted) }
            scans += 1
            stalled = state.signature == moved.signature ? stalled + 1 : 0
            if stalled >= 3 { return result(.stalled) }
            state = moved
        }
        return result(.limit)
    }
}
