// Generates Resources/AppIcon.icns. Usage: swift scripts/make_icon.swift
import AppKit

func render(_ px: Int) -> Data {
    let s = CGFloat(px)
    let rep = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: px, pixelsHigh: px, bitsPerSample: 8,
        samplesPerPixel: 4, hasAlpha: true, isPlanar: false, colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)!
    NSGraphicsContext.saveGraphicsState()
    NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: rep)
    let rect = NSRect(x: s * 0.06, y: s * 0.06, width: s * 0.88, height: s * 0.88)
    let r = s * 0.2
    let shape = NSBezierPath(roundedRect: rect, xRadius: r, yRadius: r)
    NSGraphicsContext.current!.cgContext.setShadow(offset: CGSize(width: 0, height: -s * 0.015), blur: s * 0.03,
        color: NSColor.black.withAlphaComponent(0.35).cgColor)
    NSColor.white.setFill(); shape.fill()
    NSGraphicsContext.current!.cgContext.setShadow(offset: .zero, blur: 0, color: nil)
    shape.addClip()
    let band = NSRect(x: rect.minX, y: rect.maxY - rect.height * 0.28, width: rect.width, height: rect.height * 0.28)
    NSColor(calibratedRed: 0.86, green: 0.08, blue: 0.24, alpha: 1).setFill(); band.fill()
    let ringW = s * 0.05
    for fx in [0.28, 0.72] {
        let ring = NSRect(x: rect.minX + rect.width * fx - ringW / 2, y: rect.maxY - s * 0.07, width: ringW, height: s * 0.12)
        NSColor(calibratedWhite: 0.95, alpha: 1).setFill()
        NSBezierPath(roundedRect: ring, xRadius: ringW / 2, yRadius: ringW / 2).fill()
    }
    let para = NSMutableParagraphStyle(); para.alignment = .center
    let font = NSFont(name: "Kohinoor Devanagari Semibold", size: s * 0.42) ?? NSFont.systemFont(ofSize: s * 0.42, weight: .bold)
    let text = NSAttributedString(string: "१५", attributes: [.font: font, .foregroundColor: NSColor(calibratedWhite: 0.12, alpha: 1), .paragraphStyle: para])
    let body = NSRect(x: rect.minX, y: rect.minY, width: rect.width, height: rect.height * 0.72)
    let h = text.size().height
    text.draw(in: NSRect(x: body.minX, y: body.midY - h / 2 - s * 0.02 - h * 0.5, width: body.width, height: h * 1.5))
    NSGraphicsContext.restoreGraphicsState()
    return rep.representation(using: .png, properties: [:])!
}

let set = "Resources/AppIcon.iconset"
try? FileManager.default.removeItem(atPath: set)
try! FileManager.default.createDirectory(atPath: set, withIntermediateDirectories: true)
for base in [16, 32, 128, 256, 512] {
    try! render(base).write(to: URL(fileURLWithPath: "\(set)/icon_\(base)x\(base).png"))
    try! render(base * 2).write(to: URL(fileURLWithPath: "\(set)/icon_\(base)x\(base)@2x.png"))
}
