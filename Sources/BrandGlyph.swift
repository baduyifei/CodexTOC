import AppKit

enum BrandGlyph {
    static func draw(monochrome: Bool) {
        let mint = monochrome ? NSColor.white : NSColor(srgbRed: 0.40,green: 0.97,blue: 0.80,alpha: 1)
        for (i,y) in [695,512,329].enumerated() {
            let cy = CGFloat(y)
            if i == 1 {
                mint.setFill()
                let triangle = NSBezierPath()
                triangle.move(to: NSPoint(x: 236,y: cy-78))
                triangle.line(to: NSPoint(x: 344,y: cy))
                triangle.line(to: NSPoint(x: 236,y: cy+78))
                triangle.close()
                triangle.fill()
            } else {
                NSColor.white.withAlphaComponent(monochrome ? 1 : 0.82).setFill()
                NSBezierPath(ovalIn: NSRect(x: 243,y: cy-40,width: 80,height: 80)).fill()
            }
            (i == 1 ? mint : NSColor.white).setFill()
            NSBezierPath(roundedRect: NSRect(x: 414,y: cy-37,width: i == 2 ? 260 : 365,height: 74),
                         xRadius: 37,yRadius: 37).fill()
        }
    }

    static func menuImage() -> NSImage {
        let image = NSImage(size: NSSize(width: 18, height: 18), flipped: false) { bounds in
            guard let context = NSGraphicsContext.current?.cgContext else { return false }
            context.saveGState()
            defer { context.restoreGState() }
            // Centre the 543-unit foreground, leaving one point on each side.
            context.translateBy(x: bounds.midX, y: bounds.midY)
            context.scaleBy(x: 16 / 543, y: 16 / 543)
            context.translateBy(x: -507.5, y: -512)
            draw(monochrome: true)
            return true
        }
        image.isTemplate = false
        image.accessibilityDescription = "CodexTOC"
        return image
    }
}
