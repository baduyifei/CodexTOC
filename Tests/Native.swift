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
        for delta: Int32 in [-900, -3, 3, 900] {
            let wheel = CGEvent(scrollWheelEvent2Source: nil, units: .pixel, wheelCount: 1,
                                wheel1: delta, wheel2: 0, wheel3: 0)!
            NativeKeys.finishGesture(wheel)
            precondition(wheel.getIntegerValueField(.scrollWheelEventScrollPhase) == 4)
            for field: CGEventField in [.scrollWheelEventDeltaAxis1, .scrollWheelEventPointDeltaAxis1,
                                       .scrollWheelEventFixedPtDeltaAxis1] {
                precondition(wheel.getIntegerValueField(field) == 0)
            }
            verified += 1
        }
        print("PASS",verified,"native event encodings (no events posted)")
    }
}
