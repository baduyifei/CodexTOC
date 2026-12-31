import Cocoa

// Opt-in integration probe. Never print the window title, transcript or AX IDs.
@main struct Live {
    static func main() {
        guard CommandLine.arguments.count == 3, CommandLine.arguments[1] == "--turns",
              let n = Int(CommandLine.arguments[2]), n >= 2, n <= 1000,
              let front = NSWorkspace.shared.frontmostApplication,
              front.bundleIdentifier == Transcript.bundleID,
              let t = Transcript(pid: front.processIdentifier), !t.editing() else {
            print("Usage: live --turns <known count> with the test conversation in front and no draft")
            exit(2)
        }
        let engine = Navigator(t, allowed: {
            NSWorkspace.shared.frontmostApplication?.processIdentifier == front.processIdentifier && t.valid()
        })
        var failures = 0
        var totalScans = 0
        var shapes = [Int: CGFloat]()
        func check(_ key: Command, _ turn: Int?, _ expected: Outcome = .reached) {
            let begin = ProcessInfo.processInfo.systemUptime
            let result = engine.run(key)
            Thread.sleep(forTimeInterval: 0.24)
            guard t.valid(), let now = t.read(), NSWorkspace.shared.frontmostApplication?.processIdentifier == t.pid else {
                print("Aborted: changed context")
                exit(2)
            }
            var pass = result.outcome == expected
            if let turn {
                if let row = now.page.bubbles.first(where: { $0.id == result.bubble?.id && now.page.visible($0) }) {
                    if let h = shapes[turn], abs(row.height - h) > 3 { pass = false }
                    shapes[turn] = row.height
                } else { pass = false }
            }
            if key == .home { pass = pass && now.page.atStart }
            if key == .end { pass = pass && now.page.atEnd }
            totalScans += result.scans
            let ms = Int(1000 * (ProcessInfo.processInfo.systemUptime - begin))
            print(pass ? "PASS" : "FAIL", key, turn ?? 0, result.outcome.rawValue, "hops",result.scans, "ms",ms)
            fflush(stdout)
            if !pass { failures += 1 }
        }
        check(.home, nil)
        check(.previous, nil, .boundary)
        for turn in 2...n { check(.next, turn) }
        check(.next, nil, .boundary)
        check(.end, nil)
        for turn in (1...n).reversed() { check(.previous, turn) }
        check(.previous, nil, .boundary)
        check(.end, nil)
        print("failures", failures, "scroll hops", totalScans)
        if failures != 0 { exit(1) }
    }
}
