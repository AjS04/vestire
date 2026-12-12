import SwiftUI
import DesignSystem

/// Empty clothes rail of Flow-10a: posts, rail, three hangers and a dashed slot with a plus.
/// Drawn with paths in Figma's 220 × 136 pt frame (no image assets).
struct EmptyRailIllustration: View {
    var body: some View {
        Canvas { context, _ in
            let line = StrokeStyle(lineWidth: 2.4, lineCap: .round, lineJoin: .round)

            for x in [27.0, 193.0] {
                var post = Path()
                post.move(to: CGPoint(x: x, y: 27))
                post.addLine(to: CGPoint(x: x, y: 133))
                context.stroke(post, with: .color(VColor.border), style: StrokeStyle(lineWidth: 3.5, lineCap: .round))
            }

            var rail = Path()
            rail.move(to: CGPoint(x: 20, y: 27))
            rail.addLine(to: CGPoint(x: 200, y: 27))
            context.stroke(rail, with: .color(VColor.textSecondary), style: StrokeStyle(lineWidth: 3.5, lineCap: .round))

            for x in [67.0, 110.0, 153.0] {
                var hanger = Path()
                hanger.addArc(
                    center: CGPoint(x: x, y: 25), radius: 5,
                    startAngle: .degrees(180), endAngle: .degrees(60), clockwise: false
                )
                hanger.addLine(to: CGPoint(x: x, y: 32))
                hanger.addLine(to: CGPoint(x: x, y: 37))
                hanger.addLine(to: CGPoint(x: x + 26, y: 56))
                hanger.addLine(to: CGPoint(x: x - 26, y: 56))
                hanger.addLine(to: CGPoint(x: x, y: 37))
                context.stroke(hanger, with: .color(VColor.textSecondary), style: line)
            }

            var slot = Path()
            slot.addLines([
                CGPoint(x: 84, y: 69), CGPoint(x: 136, y: 69), CGPoint(x: 132, y: 116), CGPoint(x: 88, y: 116),
            ])
            slot.closeSubpath()
            context.stroke(
                slot, with: .color(VColor.textSecondary),
                style: StrokeStyle(lineWidth: 2, lineCap: .round, lineJoin: .round, dash: [5, 5])
            )

            var plus = Path()
            plus.move(to: CGPoint(x: 102, y: 89))
            plus.addLine(to: CGPoint(x: 118, y: 89))
            plus.move(to: CGPoint(x: 110, y: 81))
            plus.addLine(to: CGPoint(x: 110, y: 97))
            context.stroke(plus, with: .color(VColor.textSecondary), style: line)
        }
        .frame(width: 220, height: 136)
    }
}

#Preview("Light") {
    EmptyRailIllustration().padding(VSpacing.page).background(VColor.background)
}

#Preview("Dark") {
    EmptyRailIllustration().padding(VSpacing.page).background(VColor.background)
        .preferredColorScheme(.dark)
}
