// Creates the three PNGs of the app icon from the SVGs in this folder.
// Usage (from the repo root):  swift design/app-icon/render.swift
import AppKit
import ImageIO
import UniformTypeIdentifiers

let size = 1024
let folder = URL(filePath: #filePath).deletingLastPathComponent()
let iconSet = folder.appending(path: "../../Vestire/Resources/Assets.xcassets/AppIcon.appiconset").standardizedFileURL

for name in ["icon-light", "icon-dark", "icon-tinted"] {
    // A bitmap of our own, so the scale of the screen doesn't matter. `noneSkipLast`: no alpha channel.
    guard let svg = NSImage(contentsOf: folder.appending(path: "\(name).svg")),
          let context = CGContext(
              data: nil, width: size, height: size, bitsPerComponent: 8, bytesPerRow: 0,
              space: CGColorSpace(name: CGColorSpace.sRGB)!, bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue
          )
    else { fatalError("Can't read \(name).svg") }
    NSGraphicsContext.current = NSGraphicsContext(cgContext: context, flipped: false)
    svg.draw(in: NSRect(x: 0, y: 0, width: size, height: size))
    NSGraphicsContext.current = nil

    let file = iconSet.appending(path: "\(name).png")
    guard let image = context.makeImage(),
          let destination = CGImageDestinationCreateWithURL(file as CFURL, UTType.png.identifier as CFString, 1, nil)
    else { fatalError("Can't create \(name).png") }
    CGImageDestinationAddImage(destination, image, nil)
    guard CGImageDestinationFinalize(destination) else { fatalError("Can't write \(name).png") }
    print("\(name).png")
}
