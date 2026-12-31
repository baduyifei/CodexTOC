import Cocoa

@main struct NativeTests {
    static func main() {
        var verified = 0
        for c in Command.allCases {
            let (down,up) = NativeKeys.events(for: c)!
            precondition(down.type == .keyDown && up.type == .keyUp)
            let expected: [Command:Int64] = [.previous:126, .next:125, .home:115, .end:119]
            for event in [down,up] {
                precondition(event.getIntegerValueField(.keyboardEventKeycode) == expected[c])
                precondition(event.flags.contains(.maskAlternate) == (c == .previous || c == .next))
                precondition(event.getIntegerValueField(.eventSourceUserData) == NativeKeys.marker)
                verified += 1
            }
        }
        print("PASS",verified,"native event encodings (no events posted)")
    }
}
