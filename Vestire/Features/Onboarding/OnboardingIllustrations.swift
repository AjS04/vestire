import SwiftUI
import DesignSystem
import VestireCore
import VestireServices

/// Garments drawn as shapes in a unit square: no photo assets and no stock photos of people (spec 5.2).
private enum GarmentShape: Shape {
    case sweater, trousers, coat, shoe

    func path(in rect: CGRect) -> Path {
        func p(_ x: CGFloat, _ y: CGFloat) -> CGPoint {
            CGPoint(x: rect.minX + x * rect.width, y: rect.minY + y * rect.height)
        }
        var path = Path()
        switch self {
        case .sweater:
            path.move(to: p(0.36, 0.04))
            path.addQuadCurve(to: p(0.64, 0.04), control: p(0.5, 0.14))
            path.addQuadCurve(to: p(0.84, 0.16), control: p(0.78, 0.06))
            path.addLine(to: p(1, 0.8))
            path.addLine(to: p(0.86, 0.86))
            path.addLine(to: p(0.77, 0.46))
            path.addLine(to: p(0.77, 1))
            path.addLine(to: p(0.23, 1))
            path.addLine(to: p(0.23, 0.46))
            path.addLine(to: p(0.14, 0.86))
            path.addLine(to: p(0, 0.8))
            path.addLine(to: p(0.16, 0.16))
            path.addQuadCurve(to: p(0.36, 0.04), control: p(0.22, 0.06))
        case .trousers:
            path.addLines([p(0.16, 0), p(0.84, 0), p(1, 1), p(0.6, 1), p(0.5, 0.3), p(0.4, 1), p(0, 1)])
        case .coat:
            path.move(to: p(0.38, 0.02))
            path.addLine(to: p(0.62, 0.02))
            path.addQuadCurve(to: p(0.84, 0.12), control: p(0.78, 0.04))
            path.addLine(to: p(1, 0.6))
            path.addLine(to: p(0.86, 0.64))
            path.addLine(to: p(0.78, 0.4))
            path.addLine(to: p(0.84, 1))
            path.addLine(to: p(0.16, 1))
            path.addLine(to: p(0.22, 0.4))
            path.addLine(to: p(0.14, 0.64))
            path.addLine(to: p(0, 0.6))
            path.addLine(to: p(0.16, 0.12))
            path.addQuadCurve(to: p(0.38, 0.02), control: p(0.22, 0.04))
        case .shoe:
            path.move(to: p(0, 0.92))
            path.addLine(to: p(0.02, 0.3))
            path.addQuadCurve(to: p(0.34, 0.08), control: p(0.16, 0.3))
            path.addQuadCurve(to: p(0.7, 0.5), control: p(0.48, 0.42))
            path.addQuadCurve(to: p(1, 0.92), control: p(1, 0.56))
        }
        path.closeSubpath()
        return path
    }

    /// Seams, collar and buttons.
    func details(in rect: CGRect) -> Path {
        func p(_ x: CGFloat, _ y: CGFloat) -> CGPoint {
            CGPoint(x: rect.minX + x * rect.width, y: rect.minY + y * rect.height)
        }
        func line(_ path: inout Path, _ points: CGPoint...) { path.addLines(points) }
        var path = Path()
        switch self {
        case .sweater:
            path.move(to: p(0.33, 0.06))
            path.addQuadCurve(to: p(0.67, 0.06), control: p(0.5, 0.22))
            line(&path, p(0.23, 0.92), p(0.77, 0.92))
            line(&path, p(0.02, 0.73), p(0.16, 0.79))
            line(&path, p(0.98, 0.73), p(0.84, 0.79))
        case .trousers:
            line(&path, p(0.15, 0.07), p(0.85, 0.07))
            line(&path, p(0.5, 0.07), p(0.5, 0.3))
            line(&path, p(0.3, 0.14), p(0.2, 0.98))
            line(&path, p(0.7, 0.14), p(0.8, 0.98))
        case .coat:
            // Lapels, front edge, belt, pockets
            line(&path, p(0.38, 0.02), p(0.32, 0.18), p(0.48, 0.34), p(0.5, 0.18), p(0.62, 0.02))
            line(&path, p(0.5, 0.18), p(0.68, 0.18), p(0.54, 0.34))
            line(&path, p(0.52, 0.34), p(0.52, 1))
            line(&path, p(0.215, 0.5), p(0.785, 0.5))
            line(&path, p(0.21, 0.56), p(0.79, 0.56))
            line(&path, p(0.27, 0.7), p(0.4, 0.67))
            line(&path, p(0.73, 0.7), p(0.62, 0.67))
            for y in [0.42, 0.64, 0.8] {
                for x in [0.44, 0.6] {
                    path.addEllipse(in: CGRect(origin: p(x, y), size: CGSize(width: 3, height: 3)))
                }
            }
        case .shoe:
            line(&path, p(0.01, 0.76), p(0.97, 0.76))
            line(&path, p(0.38, 0.3), p(0.5, 0.16))
            line(&path, p(0.48, 0.4), p(0.6, 0.26))
        }
        return path
    }
}

/// One garment in a palette colour. Outline and seams use dark ink in both modes,
/// because the garment colours don't change either.
private struct Garment: View {
    let shape: GarmentShape
    let color: PaletteColor

    var body: some View {
        GeometryReader { proxy in
            let rect = CGRect(origin: .zero, size: proxy.size)
            let round = StrokeStyle(lineWidth: 6, lineCap: .round, lineJoin: .round)
            ZStack {
                shape.path(in: rect).fill(color.swiftUIColor)
                // Same colour, round joins: softens the corners.
                shape.path(in: rect).stroke(color.swiftUIColor, style: round)
                shape.details(in: rect)
                    .stroke(VColor.textPrimary.opacity(0.35), style: StrokeStyle(lineWidth: 1.2, lineCap: .round, lineJoin: .round))
                    .environment(\.colorScheme, color.prefersDarkInk ? .light : .dark)
            }
        }
    }
}

/// Flow-01: a calm flat-lay in the colours of "Warmer Frühling". Decorative.
struct WardrobeIllustration: View {
    private let colors = ColorType.fruehling.palette

    var body: some View {
        GeometryReader { proxy in
            let unit = min(proxy.size.width / 354, proxy.size.height / 350)
            ZStack {
                place(.sweater, colors[0], CGRect(x: 34, y: 34, width: 136, height: 116), degrees: -4)
                place(.trousers, colors[4], CGRect(x: 214, y: 30, width: 92, height: 170), degrees: 5)
                place(.coat, colors[1], CGRect(x: 36, y: 172, width: 138, height: 154), degrees: 3)
                place(.shoe, colors[3], CGRect(x: 218, y: 232, width: 88, height: 36), degrees: -6)
                place(.shoe, colors[3], CGRect(x: 226, y: 278, width: 88, height: 36), degrees: -6)
            }
            .frame(width: 354, height: 350)
            .scaleEffect(unit)
            .frame(width: proxy.size.width, height: proxy.size.height)
        }
        .background(VColor.warm)
        .clipShape(RoundedRectangle(cornerRadius: VRadius.card, style: .continuous))
        .accessibilityHidden(true)
    }

    private func place(_ shape: GarmentShape, _ color: PaletteColor, _ rect: CGRect, degrees: Double) -> some View {
        Garment(shape: shape, color: color)
            .frame(width: rect.width, height: rect.height)
            .rotationEffect(.degrees(degrees))
            .position(x: rect.midX, y: rect.midY)
    }
}

/// Flow-02: a coat, cropped like the photo in Figma. Decorative.
struct CoatIllustration: View {
    var body: some View {
        VColor.warm
            .overlay(alignment: .top) {
                Garment(shape: .coat, color: ColorType.fruehling.palette[1])
                    .frame(width: 210, height: 250)
                    .offset(y: -50)
            }
            .clipShape(RoundedRectangle(cornerRadius: VRadius.card, style: .continuous))
            .accessibilityHidden(true)
    }
}

/// Neutral silhouette with a fabric in one colour (Flow-03, Flow-06). Deliberately without
/// skin, hair or face, so it doesn't stand for anybody. Clip and label it at the call site.
struct PortraitIllustration: View {
    let drape: PaletteColor

    var body: some View {
        GeometryReader { proxy in
            let width = proxy.size.width
            let height = proxy.size.height
            let head = height * 0.37
            ZStack {
                VColor.brandSubtle
                // Shoulders, neck, head
                UnevenRoundedRectangle(
                    topLeadingRadius: height * 0.3, topTrailingRadius: height * 0.3, style: .continuous
                )
                .fill(VColor.accentLine)
                .frame(width: height * 1.12, height: height * 0.5)
                .position(x: width / 2, y: height * 0.87)
                Capsule()
                    .fill(VColor.accentLine)
                    .frame(width: head * 0.38, height: head * 0.9)
                    .position(x: width / 2, y: height * 0.6)
                Ellipse()
                    .fill(VColor.accentLine)
                    .frame(width: head * 0.8, height: head)
                    // Leaves room for the label at the top of Flow-06.
                    .position(x: width / 2, y: height * 0.4)
                Fabric(drape: drape)
                    .frame(width: height * 1.24, height: height * 0.34)
                    .position(x: width / 2, y: height * 0.85)
            }
        }
    }
}

/// The user's selfie with a fabric in one colour below the chin (Flow-06, right after the analysis).
struct SelfieDrape: View {
    let portrait: SelfiePortrait
    let drape: PaletteColor

    var body: some View {
        GeometryReader { proxy in
            let size = proxy.size
            // Same scaling as `scaledToFill`, to find the chin in the frame.
            let scale = max(size.width / Double(portrait.image.width), size.height / Double(portrait.image.height))
            let filled = CGSize(width: Double(portrait.image.width) * scale, height: Double(portrait.image.height) * scale)
            let chinX = portrait.chin.x * filled.width - (filled.width - size.width) / 2
            let chinY = portrait.chin.y * filled.height - (filled.height - size.height) / 2
            // Always leaves a visible strip of fabric.
            let top = min(chinY + size.height * 0.03, size.height * 0.8)
            let height = size.height - top
            ZStack {
                SelfieImage(image: portrait.image)
                Fabric(drape: drape)
                    .frame(width: size.width * 1.2, height: height)
                    .position(x: chinX, y: top + height / 2)
            }
        }
    }
}

/// Fabric laid around the neck: curved neckline, falling to both sides.
private struct DrapeShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.minX, y: rect.maxY + 4))
        path.addQuadCurve(
            to: CGPoint(x: rect.minX + rect.width * 0.34, y: rect.minY),
            control: CGPoint(x: rect.minX + rect.width * 0.1, y: rect.minY + rect.height * 0.1)
        )
        path.addQuadCurve(
            to: CGPoint(x: rect.maxX - rect.width * 0.34, y: rect.minY),
            control: CGPoint(x: rect.midX, y: rect.minY + rect.height * 0.5)
        )
        path.addQuadCurve(
            to: CGPoint(x: rect.maxX, y: rect.maxY + 4),
            control: CGPoint(x: rect.maxX - rect.width * 0.1, y: rect.minY + rect.height * 0.1)
        )
        path.closeSubpath()
        return path
    }
}

private struct Fabric: View {
    let drape: PaletteColor

    var body: some View {
        DrapeShape()
            .fill(drape.swiftUIColor)
            .overlay { DrapeShape().stroke(VColor.border, lineWidth: 1) }
            .overlay {
                DrapeFolds()
                    .stroke(VColor.textPrimary.opacity(0.16), style: StrokeStyle(lineWidth: 1.5, lineCap: .round))
                    .environment(\.colorScheme, drape.prefersDarkInk ? .light : .dark)
            }
    }
}

private struct DrapeFolds: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        for (start, end) in [(0.3, 0.36), (0.22, 0.2), (0.7, 0.64), (0.78, 0.8)] {
            path.move(to: CGPoint(x: rect.minX + rect.width * start, y: rect.minY + rect.height * 0.3))
            path.addQuadCurve(
                to: CGPoint(x: rect.minX + rect.width * end, y: rect.maxY),
                control: CGPoint(x: rect.minX + rect.width * start, y: rect.midY + rect.height * 0.15)
            )
        }
        return path
    }
}

private struct IllustrationGallery: View {
    var body: some View {
        ScrollView {
            VStack(spacing: VSpacing.m) {
                WardrobeIllustration().frame(height: 350)
                CoatIllustration().frame(height: 136)
                PortraitIllustration(drape: ColorType.fruehling.palette[1])
                    .frame(height: 236)
                    .clipShape(RoundedRectangle(cornerRadius: VRadius.card, style: .continuous))
            }
            .padding(VSpacing.page)
        }
        .background(VColor.background)
    }
}

#Preview("Light") { IllustrationGallery() }
#Preview("Dark") { IllustrationGallery().preferredColorScheme(.dark) }
