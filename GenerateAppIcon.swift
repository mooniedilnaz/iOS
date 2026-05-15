//
// Generates a 1024×1024 App Store–style raster icon from SF Symbols + brand fill.
// Run: swift Scripts/GenerateAppIcon.swift <output.png>
//

import AppKit

guard CommandLine.arguments.count > 1 else {
    fputs("Usage: swift GenerateAppIcon.swift <output.png>\n", stderr)
    exit(1)
}

let out = URL(fileURLWithPath: CommandLine.arguments[1])

let img = NSImage(size: NSSize(width: 1024, height: 1024), flipped: false) { bounds in
    // Rounded “superellipse” card on blue gradient
    let pad: CGFloat = 72
    let card = NSRect(
        x: pad,
        y: pad,
        width: bounds.width - 2 * pad,
        height: bounds.height - 2 * pad
    )
    let corner: CGFloat = 208

    let gradient = NSGradient(
        colors: [
            NSColor(red: 0.18, green: 0.52, blue: 0.92, alpha: 1),
            NSColor(red: 0.08, green: 0.28, blue: 0.62, alpha: 1)
        ]
    )
    NSGraphicsContext.current?.cgContext.saveGState()
    NSBezierPath(roundedRect: card, xRadius: corner, yRadius: corner).addClip()
    gradient?.draw(in: card, angle: -45)
    NSGraphicsContext.current?.cgContext.restoreGState()

    let cfg = NSImage.SymbolConfiguration(pointSize: 340, weight: .medium)
    if let sym = NSImage(systemSymbolName: "map.fill", accessibilityDescription: nil)?
        .withSymbolConfiguration(cfg) {
        sym.isTemplate = true
        NSColor.white.withAlphaComponent(0.95).set()
        let side: CGFloat = 440
        let symRect = NSRect(
            x: (bounds.width - side) / 2,
            y: (bounds.height - side) / 2,
            width: side,
            height: side
        )
        sym.draw(in: symRect, from: .zero, operation: .sourceOver, fraction: 1)
    }
    return true
}

guard let tiff = img.tiffRepresentation,
      let rep = NSBitmapImageRep(data: tiff),
      let png = rep.representation(using: .png, properties: [:]) else {
    fputs("Failed to encode PNG\n", stderr)
    exit(1)
}

do {
    try png.write(to: out)
    print(out.path)
} catch {
    fputs("\(error)\n", stderr)
    exit(1)
}
