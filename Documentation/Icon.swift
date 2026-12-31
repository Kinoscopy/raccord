// Raccord · Génération locale de l’icône, sans dépendance graphique externe.
import Foundation
import CoreGraphics
import ImageIO

private let space = CGColorSpace(name: CGColorSpace.sRGB)!
private func color(_ rgb: Int, _ alpha: CGFloat = 1) -> CGColor {
    let c = [16, 8, 0].map { CGFloat((rgb >> $0) & 255) / 255 }
    return CGColor(colorSpace: space, components: c + [alpha])!
}

private func image(size: Int) -> CGImage {
    let g = CGContext(data: nil, width: size, height: size, bitsPerComponent: 8,
                      bytesPerRow: size * 4, space: space,
                      bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
    g.scaleBy(x: CGFloat(size) / 1024, y: CGFloat(size) / 1024)
    g.translateBy(x: 512, y: 512)
    let detailed = size >= 64
    let radius: CGFloat = detailed ? 420 : 432
    let side = CGRect(x: -radius, y: -radius, width: 2 * radius, height: 2 * radius)
    let tile = CGPath(roundedRect: side, cornerWidth: 200, cornerHeight: 200, transform: nil)
    func fill(_ colors: [CGColor], from: CGPoint, to: CGPoint) {
        let gradient = CGGradient(colorsSpace: space, colors: colors as CFArray, locations: nil)!
        g.drawLinearGradient(gradient, start: from, end: to,
                             options: [.drawsBeforeStartLocation, .drawsAfterEndLocation])
    }
    func glow(_ tint: Int, _ opacity: CGFloat, _ x: CGFloat, _ y: CGFloat) {
        let p = CGPoint(x: x, y: y)
        let gradient = CGGradient(colorsSpace: space,
                                  colors: [color(tint, opacity), color(tint, 0)] as CFArray,
                                  locations: nil)!
        g.drawRadialGradient(gradient, startCenter: p, startRadius: 0,
                             endCenter: p, endRadius: 415, options: [])
    }
    g.saveGState()
    let scale = CGFloat(size) / 1024
    g.setShadow(offset: CGSize(width: 0, height: -10 * scale), blur: 20 * scale,
                color: color(0x040a15, 0.34))
    g.addPath(tile)
    g.setFillColor(color(0x0d1523))
    g.fillPath()
    g.restoreGState()
    g.saveGState()
    g.addPath(tile)
    g.clip()
    fill([color(0x243b51), color(0x142033), color(0x080f20)],
         from: CGPoint(x: -260, y: 445), to: CGPoint(x: 200, y: -460))
    glow(0x10d7ae, 0.17, 235, 190)
    glow(0xfaa85d, 0.12, -235, -210)
    if detailed {
        g.addPath(tile)
        g.setLineWidth(6)
        g.replacePathWithStrokedPath()
        g.clip()
        fill([color(0xf3ffff, 0.36), color(0x869bb3, 0.05)],
             from: CGPoint(x: 0, y: 420), to: CGPoint(x: 0, y: -140))
    }
    g.restoreGState()

    g.rotate(by: .pi / 4)
    let factor: CGFloat = detailed ? 0.91 : 0.97
    g.scaleBy(x: factor, y: factor)
    // Chaque maillon passe une fois devant l’autre et une fois derrière lui.
    func link(mint: Bool) {
        let cx: CGFloat = mint ? 182 : -182
        let band: CGFloat = detailed ? 88 : 95
        let outline = CGPath(roundedRect: CGRect(x: cx - 246, y: -128, width: 492, height: 256),
                             cornerWidth: 128, cornerHeight: 128, transform: nil)
        let ring = outline.copy(strokingWithWidth: band, lineCap: .round, lineJoin: .round, miterLimit: 2)
        g.saveGState()
        g.setShadow(offset: CGSize(width: 0, height: -10 * scale), blur: 15 * scale,
                    color: color(0x050b1a, 0.45))
        g.addPath(outline)
        g.setLineWidth(band + (detailed ? 23 : 32))
        g.setStrokeColor(color(0x0e1c2a))
        g.strokePath()
        g.restoreGState()
        let colors = mint ? [color(0x9ef8dc), color(0x66e0be), color(0x28b2aa)]
                          : [color(0xffda90), color(0xffb764), color(0xf9874e)]
        g.saveGState()
        g.addPath(ring)
        g.clip()
        fill(colors, from: CGPoint(x: cx + 90, y: 198), to: CGPoint(x: cx - 90, y: -198))
        if detailed {
            g.addPath(ring)
            g.setStrokeColor(color(0xffffff, 0.26))
            g.setLineWidth(5)
            g.strokePath()
        }
        g.restoreGState()
    }
    link(mint: false)
    link(mint: true)
    g.saveGState()
    g.setShouldAntialias(false)
    g.clip(to: CGRect(x: -178, y: 0, width: 356, height: 225))
    g.setShouldAntialias(true)
    link(mint: false)
    g.restoreGState()
    return g.makeImage()!
}

private func write(_ image: CGImage, to url: URL) throws {
    guard let dest = CGImageDestinationCreateWithURL(url as CFURL, "public.png" as CFString, 1, nil)
    else { throw CocoaError(.fileWriteUnknown) }
    CGImageDestinationAddImage(dest, image, nil)
    guard CGImageDestinationFinalize(dest) else { throw CocoaError(.fileWriteUnknown) }
}

let output = URL(fileURLWithPath: ".build/IconBuild/Raccord.iconset", isDirectory: true)
try FileManager.default.createDirectory(at: output, withIntermediateDirectories: true)
for base in [16, 32, 128, 256, 512] {
    for multiplier in [1, 2] {
        let suffix = multiplier == 1 ? "" : "@2x"
        try write(image(size: base * multiplier),
                  to: output.appendingPathComponent("icon_\(base)x\(base)\(suffix).png"))
    }
}
try write(image(size: 256), to: URL(fileURLWithPath: ".build/Icon.png"))

// Assemblage des représentations PNG selon le format ICNS. Cette méthode
// reste disponible lorsque le service de conversion de macOS est absent.
func chunk(_ code: String, _ payload: Data) -> Data {
    precondition(code.utf8.count == 4)
    var data = Data(code.utf8)
    var length = UInt32(payload.count + 8).bigEndian
    withUnsafeBytes(of: &length) { data.append(contentsOf: $0) }
    data.append(payload)
    return data
}
let mappings = [(16, "icp4", "ic11"), (32, "icp5", "ic12"), (128, "ic07", "ic13"),
                (256, "ic08", "ic14"), (512, "ic09", "ic10")]
var collection = Data()
for (n, normal, retina) in mappings {
    for (suffix, code) in [("", normal), ("@2x", retina)] {
        let path = output.appendingPathComponent("icon_\(n)x\(n)\(suffix).png")
        collection.append(chunk(code, try Data(contentsOf: path)))
    }
}
let icns = URL(fileURLWithPath: "Raccord.icns")
try chunk("icns", collection).write(to: icns, options: .atomic)
guard let reader = CGImageSourceCreateWithURL(icns as CFURL, nil) else {
    throw CocoaError(.fileReadCorruptFile)
}
let sizes = (0..<CGImageSourceGetCount(reader)).compactMap { index -> Int? in
    guard let frame = CGImageSourceCreateImageAtIndex(reader, index, nil),
          frame.width == frame.height else { return nil }
    return frame.width
}
print("Images décodées par ImageIO", sizes.sorted())
guard sizes.sorted() == [16, 32, 32, 64, 128, 256, 256, 512, 512, 1024] else {
    throw CocoaError(.fileReadCorruptFile)
}
