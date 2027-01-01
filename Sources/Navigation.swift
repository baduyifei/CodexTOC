import Foundation
import CoreGraphics

enum Command: UInt16, CaseIterable {
    case home = 115, previous = 116, end = 119, next = 121

    var title: String {
        switch self {
        case .home: return "会话开头"
        case .previous: return "上一条提问"
        case .next: return "下一条提问"
        case .end: return "会话底部"
        }
    }

    var forward: Bool { self == .next || self == .end }
}

// The AX adapter supplies only geometry and opaque identifiers, never message text.
struct Bubble: Equatable {
    let id: Int
    let y: CGFloat
    let height: CGFloat
}

struct Page {
    let top: CGFloat
    let bottom: CGFloat
    let bubbles: [Bubble]  // ordered, excluding the detached, pinned last turn
    let atStart: Bool
    let atEnd: Bool

    var readingLine: CGFloat { top + 40 }
    var stride: CGFloat { max(48, (bottom - readingLine) * 0.68) }

    func visible(_ b: Bubble) -> Bool {
        b.height > 2 && b.y >= top + 2 && b.y < bottom - 8
    }

    func target(_ command: Command, cursor: Bubble?) -> Bubble? {
        guard command == .previous || command == .next else { return nil }
        if let cursor, let i = bubbles.firstIndex(where: {
            $0.id == cursor.id && abs($0.y - cursor.y) <= 5 && visible($0)
        }) {
            let j = i + (command.forward ? 1 : -1)
            return bubbles.indices.contains(j) ? bubbles[j] : nil
        }
        if atStart && !atEnd, let first = bubbles.first, visible(first) {
            return command.forward ? bubbles.dropFirst().first : nil
        }
        if atEnd { return command.forward ? nil : bubbles.last }
        if command.forward { return bubbles.first { $0.y > readingLine + 6 } }
        return bubbles.last { $0.y < readingLine - 6 }
    }

    // Overlapping scans start only after we've exhausted all loaded neighbours.
    // A retained anchor before/after the viewport must not become a fresh candidate.
    func discovered(forward: Bool, excluding oldIDs: Set<Int>) -> Bubble? {
        let fresh = bubbles.filter { !oldIDs.contains($0.id) }
        return forward ? fresh.first : fresh.last
    }
}

struct Gate {
    static func accepts(front: Bool, enabled: Bool, modified: Bool, editing: Bool,
                        inThread: Bool, code: UInt16) -> Bool {
        front && enabled && !modified && !editing && inThread && Command(rawValue: code) != nil
    }
}

enum MarkerLabel {
    static func matches(_ label: String, position: Int) -> Bool {
        let suffixes = ["，已收藏此轮对话", ", bookmarked turn"]
        var name = label
        for suffix in suffixes where name.hasSuffix(suffix) { name.removeLast(suffix.count) }
        return ["跳转到用户消息 ", "Jump to user message ", "跳至使用者訊息 "].contains {
            name == $0 + String(position)
        }
    }
}

enum TopAlignment {
    static let inset: CGFloat = 12
    static let tolerance: CGFloat = 2

    static func delta(top: CGFloat, anchor: CGFloat) -> Int32 {
        let error = top + inset - anchor
        guard error.isFinite, abs(error) > tolerance else { return 0 }
        return Int32(max(-4096, min(4096, error.rounded())))
    }
}

enum PromptIndicator {
    static func frame(right: CGFloat, top: CGFloat) -> CGRect {
        CGRect(x: (right + 5).rounded(), y: (top + TopAlignment.inset).rounded(),
               width: 4, height: 38)
    }
}
