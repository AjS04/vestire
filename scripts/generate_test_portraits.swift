// Draws the test portraits for the selfie analysis (DEBUG menu on Flow-04 and VestireServices fixtures).
// Nobody real: simple shapes only. Run in an empty folder: swiftc generate_test_portraits.swift -o gen && ./gen
import Foundation
import CoreGraphics
import ImageIO
import UniformTypeIdentifiers

struct Look { let name: String; let skin, skinShade, hair, brow, lip, iris, shirt, wall: (Int, Int, Int); let exposure: Double }
let looks = [
    Look(name: "sample-portrait-warm", skin: (226, 180, 142), skinShade: (205, 156, 118), hair: (140, 98, 62), brow: (150, 108, 74), lip: (196, 112, 98), iris: (96, 120, 84), shirt: (232, 222, 202), wall: (214, 206, 194), exposure: 1),
    Look(name: "sample-portrait-cool", skin: (222, 176, 166), skinShade: (200, 150, 142), hair: (38, 32, 34), brow: (46, 38, 40), lip: (184, 92, 104), iris: (70, 100, 130), shirt: (120, 132, 150), wall: (206, 210, 216), exposure: 1),
    Look(name: "sample-portrait-dark", skin: (226, 180, 142), skinShade: (205, 156, 118), hair: (140, 98, 62), brow: (150, 108, 74), lip: (196, 112, 98), iris: (96, 120, 84), shirt: (232, 222, 202), wall: (214, 206, 194), exposure: 0.16),
    Look(name: "portrait-deep", skin: (124, 82, 58), skinShade: (100, 64, 45), hair: (30, 24, 24), brow: (36, 28, 27), lip: (134, 70, 66), iris: (60, 40, 30), shirt: (232, 222, 202), wall: (206, 210, 216), exposure: 1),
]
let W = 900, H = 1200
let cs = CGColorSpace(name: CGColorSpace.sRGB)!
for k in looks {
    func c(_ t: (Int, Int, Int), _ a: Double = 1) -> CGColor {
        CGColor(colorSpace: cs, components: [Double(t.0)/255*k.exposure, Double(t.1)/255*k.exposure, Double(t.2)/255*k.exposure, a])!
    }
    let g = CGContext(data: nil, width: W, height: H, bitsPerComponent: 8, bytesPerRow: 0, space: cs, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
    g.translateBy(x: 0, y: CGFloat(H)); g.scaleBy(x: 1, y: -1) // y down
    func ell(_ x: Double, _ y: Double, _ w: Double, _ h: Double, _ col: CGColor) { g.setFillColor(col); g.fillEllipse(in: CGRect(x: x - w/2, y: y - h/2, width: w, height: h)) }
    func radial(_ x: Double, _ y: Double, _ r: Double, _ col: (Int, Int, Int), _ a: Double, sx: Double = 1, sy: Double = 1) {
        let grad = CGGradient(colorsSpace: cs, colors: [c(col, a), c(col, 0)] as CFArray, locations: [0, 1])!
        g.saveGState(); g.translateBy(x: x, y: y); g.scaleBy(x: sx, y: sy)
        g.drawRadialGradient(grad, startCenter: .zero, startRadius: 0, endCenter: .zero, endRadius: r, options: []); g.restoreGState()
    }
    let dark = (Int(Double(k.skinShade.0)*0.72), Int(Double(k.skinShade.1)*0.68), Int(Double(k.skinShade.2)*0.68))
    g.setFillColor(c(k.wall)); g.fill(CGRect(x: 0, y: 0, width: W, height: H))
    radial(200, 200, 700, (255, 255, 255), 0.35)
    // hair behind
    ell(450, 500, 500, 640, c(k.hair)); g.setFillColor(c(k.hair)); g.fill(CGRect(x: 205, y: 500, width: 490, height: 330))
    // shirt, neck
    ell(450, 1180, 860, 480, c(k.shirt))
    g.setFillColor(c(k.skinShade)); g.fill(CGRect(x: 370, y: 740, width: 160, height: 230)); ell(450, 965, 230, 100, c(k.skinShade))
    radial(450, 800, 130, dark, 0.7, sx: 1, sy: 0.5)
    // ears, face
    ell(258, 560, 50, 110, c(k.skinShade)); ell(642, 560, 50, 110, c(k.skinShade))
    let face = CGMutablePath()
    face.move(to: CGPoint(x: 450, y: 290))
    face.addCurve(to: CGPoint(x: 642, y: 520), control1: CGPoint(x: 580, y: 290), control2: CGPoint(x: 645, y: 390))
    face.addCurve(to: CGPoint(x: 450, y: 830), control1: CGPoint(x: 640, y: 690), control2: CGPoint(x: 545, y: 830))
    face.addCurve(to: CGPoint(x: 258, y: 520), control1: CGPoint(x: 355, y: 830), control2: CGPoint(x: 260, y: 690))
    face.addCurve(to: CGPoint(x: 450, y: 290), control1: CGPoint(x: 255, y: 390), control2: CGPoint(x: 320, y: 290))
    g.saveGState(); g.addPath(face); g.clip()
    g.setFillColor(c(k.skin)); g.fill(CGRect(x: 0, y: 0, width: W, height: H))
    radial(250, 620, 120, k.skinShade, 0.9, sx: 0.7, sy: 2); radial(650, 620, 120, k.skinShade, 0.9, sx: 0.7, sy: 2)
    radial(450, 850, 150, k.skinShade, 0.9, sx: 1.6, sy: 0.5)
    // eye sockets
    radial(365, 530, 70, dark, 0.45, sx: 1.1, sy: 0.6); radial(535, 530, 70, dark, 0.45, sx: 1.1, sy: 0.6)
    g.restoreGState()
    for s in [-1.0, 1.0] {
        let x = 450 + 85 * s
        // brow
        g.setStrokeColor(c(k.brow)); g.setLineWidth(17); g.setLineCap(.round)
        g.move(to: CGPoint(x: x - 46 * s, y: 486)); g.addQuadCurve(to: CGPoint(x: x + 54 * s, y: 490), control: CGPoint(x: x + 14 * s, y: 458)); g.strokePath()
        // eye
        let e = CGMutablePath(); e.move(to: CGPoint(x: x - 38, y: 543)); e.addQuadCurve(to: CGPoint(x: x + 38, y: 543), control: CGPoint(x: x, y: 510)); e.addQuadCurve(to: CGPoint(x: x - 38, y: 543), control: CGPoint(x: x, y: 566)); e.closeSubpath()
        g.saveGState(); g.addPath(e); g.clip(); g.setFillColor(c((245, 242, 238))); g.fill(CGRect(x: x - 50, y: 480, width: 100, height: 100))
        ell(x, 538, 32, 32, c(k.iris)); ell(x, 538, 15, 15, c((15, 12, 12))); ell(x + 5, 532, 6, 6, c((255, 255, 255))); g.restoreGState()
        g.setStrokeColor(c((50, 36, 32))); g.setLineWidth(5); g.move(to: CGPoint(x: x - 39, y: 543)); g.addQuadCurve(to: CGPoint(x: x + 39, y: 543), control: CGPoint(x: x, y: 508)); g.strokePath()
        g.setStrokeColor(c(dark, 0.6)); g.setLineWidth(3); g.move(to: CGPoint(x: x - 34, y: 548)); g.addQuadCurve(to: CGPoint(x: x + 34, y: 548), control: CGPoint(x: x, y: 570)); g.strokePath()
        // nostril, nose wing
        ell(450 + 20 * s, 655, 18, 9, c(dark))
        radial(450 + 34 * s, 645, 18, dark, 0.5)
        radial(450 + 18 * s, 590, 30, k.skinShade, 0.7, sx: 0.4, sy: 1.8)
    }
    radial(450, 672, 40, dark, 0.45, sx: 1, sy: 0.3)
    // lips
    let up = CGMutablePath(); up.move(to: CGPoint(x: 388, y: 730)); up.addQuadCurve(to: CGPoint(x: 450, y: 716), control: CGPoint(x: 430, y: 702)); up.addQuadCurve(to: CGPoint(x: 512, y: 730), control: CGPoint(x: 470, y: 702)); up.addQuadCurve(to: CGPoint(x: 388, y: 730), control: CGPoint(x: 450, y: 740)); g.addPath(up); g.setFillColor(c(k.lip)); g.fillPath()
    let lo = CGMutablePath(); lo.move(to: CGPoint(x: 388, y: 730)); lo.addQuadCurve(to: CGPoint(x: 512, y: 730), control: CGPoint(x: 450, y: 740)); lo.addQuadCurve(to: CGPoint(x: 388, y: 730), control: CGPoint(x: 450, y: 784)); g.addPath(lo); g.fillPath()
    g.setStrokeColor(c((Int(Double(k.lip.0)*0.55), Int(Double(k.lip.1)*0.45), Int(Double(k.lip.2)*0.45)))); g.setLineWidth(3.5); g.move(to: CGPoint(x: 386, y: 730)); g.addQuadCurve(to: CGPoint(x: 514, y: 730), control: CGPoint(x: 450, y: 741)); g.strokePath()
    radial(450, 775, 30, dark, 0.35, sx: 1.3, sy: 0.4)
    // hairline
    let hair = CGMutablePath(); hair.move(to: CGPoint(x: 225, y: 560)); hair.addCurve(to: CGPoint(x: 450, y: 250), control1: CGPoint(x: 215, y: 330), control2: CGPoint(x: 330, y: 250)); hair.addCurve(to: CGPoint(x: 675, y: 560), control1: CGPoint(x: 570, y: 250), control2: CGPoint(x: 685, y: 330)); hair.addCurve(to: CGPoint(x: 470, y: 335), control1: CGPoint(x: 640, y: 420), control2: CGPoint(x: 560, y: 345)); hair.addCurve(to: CGPoint(x: 225, y: 560), control1: CGPoint(x: 340, y: 345), control2: CGPoint(x: 265, y: 420)); g.addPath(hair); g.setFillColor(c(k.hair)); g.fillPath()
    let d = CGImageDestinationCreateWithURL(URL(fileURLWithPath: "\(k.name).jpg") as CFURL, UTType.jpeg.identifier as CFString, 1, nil)!
    CGImageDestinationAddImage(d, g.makeImage()!, [kCGImageDestinationLossyCompressionQuality: 0.85] as CFDictionary); CGImageDestinationFinalize(d)
}
