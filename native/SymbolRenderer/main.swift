import AppKit

guard CommandLine.arguments.count == 2 || CommandLine.arguments.count == 3 else {
    fputs("Gebruik: symbol-renderer [symbol-name] <output.png>\n", stderr)
    exit(EXIT_FAILURE)
}

let symbolName = CommandLine.arguments.count == 3
    ? CommandLine.arguments[1]
    : "airpods.pro"
let outputPath = CommandLine.arguments.last!

guard let symbol = NSImage(
    systemSymbolName: symbolName,
    accessibilityDescription: symbolName
) else {
    fputs("SF Symbol \(symbolName) is niet beschikbaar.\n", stderr)
    exit(EXIT_FAILURE)
}

let pointConfiguration = NSImage.SymbolConfiguration(
    pointSize: 52,
    weight: .regular,
    scale: .medium
)
// Dit is dezelfde renderingmodus als Apple's SF Symbols-voorbeeld:
// één primaire kleur, waarbij macOS de secundaire grijstinten bepaalt.
let colorConfiguration = NSImage.SymbolConfiguration(
    hierarchicalColor: .white
)
let configuration = pointConfiguration.applying(colorConfiguration)

guard let configuredSymbol = symbol.withSymbolConfiguration(configuration) else {
    fputs("Hiërarchische symboolconfiguratie kon niet worden toegepast.\n", stderr)
    exit(EXIT_FAILURE)
}

// Behoud de natuurlijke verhouding van het Apple-symbool. De uiteindelijke
// menubalkgrootte wordt door SketchyBar bepaald, niet door het beeld te rekken.
let canvasSize = NSSize(width: 128, height: 128)
guard let bitmap = NSBitmapImageRep(
    bitmapDataPlanes: nil,
    pixelsWide: Int(canvasSize.width),
    pixelsHigh: Int(canvasSize.height),
    bitsPerSample: 8,
    samplesPerPixel: 4,
    hasAlpha: true,
    isPlanar: false,
    colorSpaceName: .deviceRGB,
    bytesPerRow: 0,
    bitsPerPixel: 0
) else {
    fputs("Bitmap kon niet worden aangemaakt.\n", stderr)
    exit(EXIT_FAILURE)
}

NSGraphicsContext.saveGraphicsState()
NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: bitmap)
NSColor.clear.setFill()
NSRect(origin: .zero, size: canvasSize).fill()

let maximumSize = NSSize(width: 108, height: 96)
let naturalSize = configuredSymbol.size
let scale = min(
    maximumSize.width / max(naturalSize.width, 1),
    maximumSize.height / max(naturalSize.height, 1)
)
let drawSize = NSSize(
    width: naturalSize.width * scale,
    height: naturalSize.height * scale
)
let drawRect = NSRect(
    x: (canvasSize.width - drawSize.width) / 2,
    y: (canvasSize.height - drawSize.height) / 2,
    width: drawSize.width,
    height: drawSize.height
)

configuredSymbol.draw(
    in: drawRect,
    from: .zero,
    operation: .sourceOver,
    fraction: 1,
    respectFlipped: true,
    hints: nil
)
NSGraphicsContext.restoreGraphicsState()

guard let png = bitmap.representation(using: .png, properties: [:]) else {
    fputs("PNG kon niet worden aangemaakt.\n", stderr)
    exit(EXIT_FAILURE)
}

try png.write(to: URL(fileURLWithPath: outputPath))
