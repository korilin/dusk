import AppKit

// Native coordinates start at the bottom left. Draw at each output resolution.
func color(_ hex: Int, _ alpha: CGFloat = 1) -> NSColor {
    NSColor(srgbRed: CGFloat(hex >> 16) / 255, green: CGFloat((hex >> 8) & 255) / 255,
            blue: CGFloat(hex & 255) / 255, alpha: alpha)
}

func render(_ pixels: Int, _ units: CGFloat, _ path: String, draw: () -> Void) throws {
    let bitmap = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: pixels, pixelsHigh: pixels,
        bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true, isPlanar: false,
        colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)!
    NSGraphicsContext.saveGraphicsState()
    NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: bitmap)
    let scale = CGFloat(pixels) / units
    NSGraphicsContext.current!.cgContext.scaleBy(x: scale, y: scale)
    draw()
    NSGraphicsContext.restoreGraphicsState()
    try bitmap.representation(using: .png, properties: [:])!.write(to: URL(fileURLWithPath: path))
}

func bar(_ x: CGFloat, _ y: CGFloat, _ width: CGFloat, _ height: CGFloat) -> NSBezierPath {
    NSBezierPath(roundedRect: NSRect(x: x-width/2, y: y-height/2, width: width, height: height),
                 xRadius: height/2, yRadius: height/2)
}

func sparkle(_ x: CGFloat, _ y: CGFloat, _ radius: CGFloat) {
    let path = NSBezierPath()
    path.move(to: NSPoint(x: x, y: y+radius))
    for (a,b) in [(1.0,0.0),(0.0,-1.0),(-1.0,0.0),(0.0,1.0)] {
        path.curve(to: NSPoint(x: x+a*radius, y: y+b*radius),
                   controlPoint1: NSPoint(x: x-b*radius*0.23, y: y+a*radius*0.23),
                   controlPoint2: NSPoint(x: x+a*radius*0.23, y: y+b*radius*0.23))
    }
    path.fill()
}

func appIcon(_ pixels: Int) {
    let rect = NSRect(x: 100, y: 100, width: 824, height: 824)
    let tile = NSBezierPath(roundedRect: rect, xRadius: 185, yRadius: 185)
    NSGraphicsContext.saveGraphicsState()
    let shadow = NSShadow()
    shadow.shadowBlurRadius = CGFloat(pixels) * 0.026
    shadow.shadowOffset = NSSize(width: 0, height: -CGFloat(pixels) * 0.017)
    shadow.shadowColor = color(0x090D25, 0.35)
    shadow.set()
    color(0x121538).setFill()
    tile.fill()
    NSGraphicsContext.restoreGraphicsState()
    tile.addClip()
    NSGradient(colors: [color(0x111535),color(0x353477),color(0x18204B)])!.draw(in: rect, angle: 90)
    let center = NSPoint(x: 512, y: 434)
    NSGradient(colors: [color(0xFF7758,0.94), color(0xEF5777,0.47),color(0xC14387,0)])!
        .draw(fromCenter: center, radius: 0, toCenter: center, radius: 430, options: [])
    let sun = NSBezierPath()
    sun.appendArc(withCenter: NSPoint(x: 512, y: 462), radius: 221, startAngle: 0, endAngle: 180)
    sun.close()
    NSGradient(colors: [color(0xFF794C),color(0xFFB450),color(0xFFF1AE)])!.draw(in: sun, angle: 90)
    color(0xFFF4CD).setFill()
    sparkle(725,718,66)
    if pixels >= 64 {
        sparkle(306,670,28)
        sparkle(405,778,15)
    }
    NSGradient(colors: [color(0xFF866C),color(0xFFF2BF),color(0xFF866C)])!
        .draw(in: bar(512,410,598,38), angle: 0)
    color(0xFF9B70).setFill()
    bar(512,321,302,37).fill()
    color(0xFF7780).setFill()
    bar(512,239,130,32).fill()
    color(0xFFFFFF,0.16).setStroke()
    tile.lineWidth = 10
    tile.stroke()
}

func menuIcon() {
    NSColor.black.setFill()
    let sun = NSBezierPath()
    sun.appendArc(withCenter: NSPoint(x: 9, y: 7.5), radius: 5.5, startAngle: 0, endAngle: 180)
    sun.close()
    sun.fill()
    bar(9,5,17,2).fill()
    bar(9,1.75,8,1.5).fill()
    sparkle(14.5,14,3.2)
}

let dir = CommandLine.arguments[1]
for points in [16,32,128,256,512] {
    for scale in 1...2 {
        let suffix = scale == 2 ? "@2x" : ""
        try render(points*scale, 1024, "\(dir)/icon_\(points)x\(points)\(suffix).png") { appIcon(points*scale) }
    }
}
for scale in 1...2 {
    let suffix = scale == 2 ? "@2x" : ""
    try render(18*scale, 18, "Assets/DuskTemplate\(suffix).png", draw: menuIcon)
}
