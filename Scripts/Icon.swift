import AppKit

// Render at each native size so the thin strokes survive Finder's small icons.
let dest = URL(fileURLWithPath: CommandLine.arguments[1], isDirectory: true)
for base in [16,32,128,256,512] {
    for scale in [1,2] {
        let pixels = base * scale
        let size = CGFloat(pixels)
        let bitmap = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: pixels, pixelsHigh: pixels,
            bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true, isPlanar: false,
            colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)!
        NSGraphicsContext.saveGraphicsState()
        NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: bitmap)
        let factor = size / 1024
        NSGraphicsContext.current?.cgContext.scaleBy(x: factor, y: factor)
        let tile = NSBezierPath(roundedRect: NSRect(x: 90,y: 90,width: 844,height: 844), xRadius: 194, yRadius: 194)
        let top = NSColor(srgbRed: 0.10,green: 0.29,blue: 0.36,alpha: 1)
        let floor = NSColor(srgbRed: 0.025,green: 0.08,blue: 0.16,alpha: 1)
        NSGradient(starting: floor, ending: top)!.draw(in: tile, angle: 74)
        let mint = NSColor(srgbRed: 0.40,green: 0.97,blue: 0.80,alpha: 1)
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
                NSColor.white.withAlphaComponent(0.82).setFill()
                NSBezierPath(ovalIn: NSRect(x: 243,y: cy-40,width: 80,height: 80)).fill()
            }
            (i == 1 ? mint : NSColor.white).setFill()
            NSBezierPath(roundedRect: NSRect(x: 414,y: cy-37,width: i == 2 ? 260 : 365,height: 74),
                         xRadius: 37,yRadius: 37).fill()
        }
        NSGraphicsContext.restoreGraphicsState()
        let name = "icon_\(base)x\(base)" + (scale == 1 ? "" : "@2x") + ".png"
        try bitmap.representation(using: .png, properties: [:])!.write(to: dest.appendingPathComponent(name))
    }
}
