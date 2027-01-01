import Cocoa

// The desktop app understands Option+Up/Down as previous/next user turn.
// Keep these events on the one target PID; never broadcast through a HID tap.
enum NativeKeys {
    static let marker: Int64 = 0x43544F4301

    static func events(for command: Command) -> (CGEvent,CGEvent)? {
        let key: CGKeyCode
        switch command {
        case .previous: key = 126
        case .next: key = 125
        case .home, .end: key = command.rawValue
        }
        guard let down = CGEvent(keyboardEventSource: nil, virtualKey: key, keyDown: true),
              let up = CGEvent(keyboardEventSource: nil, virtualKey: key, keyDown: false) else { return nil }
        for event in [down,up] {
            event.flags = command == .previous || command == .next
                ? [.maskAlternate,.maskSecondaryFn,.maskNumericPad] : [.maskSecondaryFn]
            event.setIntegerValueField(.eventSourceUserData, value: marker)
        }
        return (down,up)
    }

    static func finishGesture(_ event: CGEvent) {
        // End the gesture without duplicating its movement.
        event.setIntegerValueField(.scrollWheelEventDeltaAxis1, value:0)
        event.setIntegerValueField(.scrollWheelEventPointDeltaAxis1, value:0)
        event.setIntegerValueField(.scrollWheelEventFixedPtDeltaAxis1, value:0)
        event.setIntegerValueField(.scrollWheelEventScrollPhase, value:4)
    }
}
