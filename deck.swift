import AppKit

func fail(_ message: String) -> Never {
    FileHandle.standardError.write(Data((message + "\n").utf8))
    exit(1)
}
let args = CommandLine.arguments
guard args.count == 3 else { fail("Usage: swift deck.swift slides.tsv output-directory") }
let sheet = URL(fileURLWithPath: args[1])
let output = URL(fileURLWithPath: args[2], isDirectory: true)
let manager = FileManager.default
guard !manager.fileExists(atPath: output.path) else { fail("Choose a new output folder") }
guard let source = try? String(contentsOf: sheet, encoding: .utf8) else { fail("Cannot read sheet") }
let rows = source.split(whereSeparator: { $0.isNewline })
guard !rows.isEmpty else { fail("Empty sheet") }
let width = 1320, height = 2868
var slides = [Data]()
for (i, row) in rows.enumerated() {
    let fields = row.components(separatedBy: "\t")
    let error = "Slide \(i+1)"
    guard fields.count == 3, fields[1].count == 6, let rgb = Int(fields[1], radix: 16),
          rgb >= 0, !fields[2].trimmingCharacters(in: .whitespaces).isEmpty
    else { fail("\(error): expected file, six-digit hex color and title separated by tabs") }
    let url = sheet.deletingLastPathComponent().appendingPathComponent(fields[0])
    guard let shot = NSImage(contentsOf: url), shot.size.width > 0, shot.size.height > shot.size.width
    else { fail("\(error): need a readable portrait screenshot") }
    guard let bitmap = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: width, pixelsHigh: height,
        bitsPerSample: 8, samplesPerPixel: 3, hasAlpha: false, isPlanar: false,
        colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 32),
        let context = NSGraphicsContext(bitmapImageRep: bitmap) else { fail("Canvas unavailable") }
    NSGraphicsContext.saveGraphicsState()
    NSGraphicsContext.current = context
    context.imageInterpolation = .high
    let accent = NSColor(srgbRed: CGFloat(rgb >> 16)/255, green: CGFloat((rgb >> 8)&255)/255,
                         blue: CGFloat(rgb&255)/255, alpha: 1)
    let ink = NSColor(srgbRed: 0.045, green: 0.06, blue: 0.13, alpha: 1)
    NSGradient(starting: ink, ending: accent)!.draw(in: NSRect(x: 0,y: 0,width: width,height: height), angle: -90)
    let style = NSMutableParagraphStyle()
    style.alignment = .center
    var fitted = false
    for size in stride(from: 112, through: 58, by: -2) {
        let title = NSAttributedString(string: fields[2], attributes: [.font: NSFont.systemFont(ofSize: CGFloat(size), weight: .bold), .foregroundColor: NSColor.white, .paragraphStyle: style])
        let bounds = title.boundingRect(with: NSSize(width: 1140, height: 10000), options: [.usesLineFragmentOrigin, .usesFontLeading])
        if bounds.height <= 310 && bounds.width <= 1141 {
            title.draw(with: NSRect(x: 90, y: 2620-ceil(bounds.height)/2, width: 1140, height: ceil(bounds.height)+4), options: [.usesLineFragmentOrigin, .usesFontLeading])
            fitted = true
            break
        }
    }
    guard fitted else { fail("\(error): shorten title") }
    let scale = min(1136/shot.size.width, 2240/shot.size.height)
    let w = shot.size.width*scale, h = shot.size.height*scale
    let frame = NSRect(x: (1320-w)/2, y: 1240-h/2, width: w, height: h)
    ink.setFill()
    NSBezierPath(roundedRect: frame.insetBy(dx: -16, dy: -16), xRadius: 16, yRadius: 16).fill()
    shot.draw(in: frame)
    context.flushGraphics()
    NSGraphicsContext.restoreGraphicsState()
    guard let png = bitmap.representation(using: .png, properties: [:]) else { fail("PNG export failed") }
    slides.append(png)
}
do {
    try manager.createDirectory(at: output, withIntermediateDirectories: false)
    for (i, png) in slides.enumerated() {
        try png.write(to: output.appendingPathComponent(String(format: "%02d.png", i+1)), options: .withoutOverwriting)
    }
    print("Exported \(slides.count) PNGs at \(width) × \(height)")
} catch { fail(error.localizedDescription) }
