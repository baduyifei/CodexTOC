import Cocoa

typealias AX = AXUIElement

extension AXUIElement {
    func value(_ name: String) -> CFTypeRef? {
        var out: CFTypeRef?
        guard AXUIElementCopyAttributeValue(self, "AX" + name as CFString, &out) == .success else { return nil }
        return out
    }

    func element(_ key: String) -> AX? {
        guard let v = value(key), CFGetTypeID(v) == AXUIElementGetTypeID() else { return nil }
        return (v as! AX)
    }

    var children: [AX] { value("Children") as? [AX] ?? [] }
    var role: String { value("Role") as? String ?? "" }
    var classes: [String] { value("DOMClassList") as? [String] ?? [] }
    var rect: CGRect {
        var box = CGRect.zero
        if let v = value("Frame"), CFGetTypeID(v) == AXValueGetTypeID(),
           AXValueGetValue(v as! AXValue, .cgRect, &box) { return box }
        var p = CGPoint.zero
        var s = CGSize.zero
        if let v = value("Position"), CFGetTypeID(v) == AXValueGetTypeID() {
            AXValueGetValue(v as! AXValue, .cgPoint, &p)
        }
        if let v = value("Size"), CFGetTypeID(v) == AXValueGetTypeID() {
            AXValueGetValue(v as! AXValue, .cgSize, &s)
        }
        return CGRect(origin: p, size: s)
    }

    func find(depth: Int, budget: inout Int, _ test: (AX) -> Bool) -> AX? {
        guard depth >= 0, budget > 0 else { return nil }
        budget -= 1
        if test(self) { return self }
        guard ["AXWindow","AXGroup","AXWebArea","AXScrollArea","AXSplitGroup"].contains(role) else { return nil }
        for child in children {
            if let hit = child.find(depth: depth-1, budget: &budget, test) { return hit }
        }
        return nil
    }

    func ancestor(_ test: (AX) -> Bool) -> AX? {
        var node: AX? = self
        for _ in 0..<45 {
            guard let item = node else { break }
            if test(item) { return item }
            node = item.element("Parent")
        }
        return nil
    }
}

struct Snapshot {
    let page: Page
    let rows: [AX]
    let targets: [Int: AX]
    let down: AX?
    let container: CGRect
    let content: CGRect

    var signature: [Int] {
        [rows.count, rows.first.map { Int(CFHash($0)) } ?? 0,
         rows.last.map { Int(CFHash($0)) } ?? 0, Int(content.minY), Int(content.maxY)]
        + page.bubbles.flatMap { [$0.id, Int($0.y), Int($0.height)] }
    }
}

// Scope every operation to one window and one live transcript. No app database,
// browser debugging port, clipboard access or synthetic keyboard commands.
final class Transcript {
    static let bundleID = "com.openai.codex"
    let pid: pid_t
    let app: AX
    let window: AX
    let web: AX
    let region: AX
    private let title: String
    private let url: URL?

    init?(pid: pid_t) {
        guard NSRunningApplication(processIdentifier: pid)?.bundleIdentifier == Self.bundleID else { return nil }
        let app = AXUIElementCreateApplication(pid)
        AXUIElementSetMessagingTimeout(app, 0.35)
        guard let win = app.element("FocusedWindow") else { return nil }
        let box = win.rect
        var hit: AX?
        AXUIElementCopyElementAtPosition(app, Float(box.midX), Float(box.midY), &hit)
        var budget = 800
        let webTest = { (e: AX) in e.role == "AXWebArea" }
        guard let web = hit?.ancestor(webTest) ?? win.find(depth: 14, budget: &budget, webTest) else { return nil }
        let regionTest = { (e: AX) in e.classes.contains("thread-scroll-container") }
        let mainTest = { (e: AX) in e.value("Subrole") as? String == "AXLandmarkMain" }
        var found = hit?.ancestor(regionTest)
        if found == nil {
            found = web.find(depth: 14, budget: &budget, mainTest)?
                .find(depth: 20, budget: &budget, regionTest)
        }
        guard let region = found, region.rect.height > 100,
              region.ancestor(webTest).map({ CFEqual($0, web) }) == true else { return nil }
        self.pid = pid
        self.app = app
        self.window = win
        self.web = web
        self.region = region
        title = web.value("Title") as? String ?? ""
        url = web.value("URL") as? URL
    }

    func valid() -> Bool {
        guard let current = app.element("FocusedWindow"), CFEqual(window, current),
              web.value("Title") as? String == title, web.value("URL") as? URL == url,
              region.classes.contains("thread-scroll-container") else { return false }
        return true
    }

    func editing() -> Bool {
        guard let focus = app.element("FocusedUIElement") else { return false }
        switch focus.role {
        case "AXTextArea":
            guard focus.classes.contains("ProseMirror"),
                  focus.ancestor({ CFEqual($0, self.region) }) != nil else { return true }
            // Empty ProseMirror often exposes a single newline.
            guard let n = focus.value("NumberOfCharacters") as? Int, n <= 1 else { return true }
            return !(["", "\n"].contains(focus.value("Value") as? String ?? "?"))
        case "AXButton":
            if let rail = firstMarker()?.element("Parent"), let parent = focus.element("Parent"),
               CFEqual(rail, parent) { return false }
            return true
        case "AXWebArea", "AXWindow": return false
        case "AXGroup", "AXHeading", "AXStaticText":
            return focus.ancestor({ CFEqual($0, self.region) }) == nil
        default: return true
        }
    }

    // A rail may be present once a conversation has at least four user turns.
    // Search only siblings of this transcript. Do not press arbitrary labels.
    func firstMarker() -> AX? { markers().first }

    func markers() -> [AX] {
        guard let root = region.element("Parent"), root.classes.contains("group/thread-scroll-layout") else { return [] }
        for rail in root.children where !CFEqual(rail, region) && rail.classes.contains("absolute") {
            guard let first = rail.children.first, first.role == "AXButton",
                  let name = first.value("Title") as? String else { continue }
            if MarkerLabel.matches(name, position: 1) {
                return rail.children
            }
        }
        return []
    }

    func read() -> Snapshot? {
        guard valid() else { return nil }
        let frame = region.rect
        let parts = region.children
        guard let body = parts.first(where: { node in
            node.classes.contains(where: { $0.hasPrefix("transcriptContent-") })
        }) else { return nil }
        let footer = parts.first { $0.classes.contains(where: { $0.hasPrefix("footer-") }) }
        let bottom = min(footer?.rect.minY ?? frame.maxY, frame.maxY)
        var budget = 50
        let down = footer?.find(depth: 6, budget: &budget) { node in
            node.role == "AXButton" && ["滚动到底部","Scroll to bottom","Jump to the latest message","捲動到底部"]
                .contains(node.value("Title") as? String ?? "")
        }
        let content = body.rect
        var bubbles = [Bubble]()
        var targets = [Int: AX]()
        var rows = [AX]()
        // Codex keeps the latest turn in a detached absolute-positioned wrapper
        // while the reader is far away. Following it skips unmounted middle turns.
        for stack in body.children {
            // Imported chat threads use one group per turn. Agent threads
            // instead put the mounted rows inside a shared shrink-0 group.
            let grouped = stack.classes.contains("shrink-0")
            for block in stack.children where grouped ? block.classes.contains("flex-col") : block.classes.contains("shrink-0") {
                for item in block.children {
                    let tags = item.classes
                    if tags.contains("absolute") { continue }
                    rows.append(item)
                    guard tags.contains("bg-user-message") else { continue }
                    let r = item.rect
                    let id = Int(CFHash(item))
                    targets[id] = item
                    bubbles.append(Bubble(id: id, y: r.minY, height: r.height))
                }
            }
        }
        guard !rows.isEmpty, frame.height > 100, bottom > frame.minY + 85 else { return nil }
        let page = Page(top: frame.minY, bottom: bottom, bubbles: bubbles,
                        atStart: content.minY > frame.minY + 1,
                        atEnd: down == nil && content.maxY < frame.maxY - 12)
        return Snapshot(page: page, rows: rows, targets: targets, down: down, container: frame, content: content)
    }
}

extension Snapshot {
    // Attachments immediately following the user heading precede the text bubble.
    func anchor(for node: AX) -> AX {
        guard let index = rows.firstIndex(where: { CFEqual($0, node) }) else { return node }
        var anchor = node
        for row in rows[..<index].reversed() {
            if row.role == "AXHeading" && row.classes.contains("sr-only") { return anchor }
            guard row.role == "AXPopUpButton", row.classes.contains("cursor-interaction") else { break }
            anchor = row
        }
        return node
    }
}

extension Snapshot {
    // Chromium clips AXFrame at the viewport. The accessibility heading's
    // first character bounds retain the offscreen Y without fetching text.
    func promptY(_ node: AX) -> CGFloat? {
        let start = anchor(for: node)
        let rect = start.rect
        if rect.height > 2 && rect.minY > page.top && rect.maxY < container.maxY {
            return rect.minY
        }
        guard let i = rows.firstIndex(where: { CFEqual($0, start) }), i > 0 else { return nil }
        let heading = rows[i-1]
        guard heading.role == "AXHeading", heading.classes.contains("sr-only"),
              let label = heading.children.first, label.role == "AXStaticText" else { return nil }
        var range = CFRange(location: 0, length: 1)
        var output: CFTypeRef?
        var frame = CGRect.zero
        guard let parameter = AXValueCreate(.cfRange, &range),
              AXUIElementCopyParameterizedAttributeValue(label, "AXBoundsForRange" as CFString,
                parameter, &output) == .success, let output, CFGetTypeID(output) == AXValueGetTypeID(),
              AXValueGetValue(output as! AXValue, .cgRect, &frame), frame.height > 0 else { return nil }
        return frame.minY - 2
    }
}
