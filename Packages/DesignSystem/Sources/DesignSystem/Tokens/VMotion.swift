import SwiftUI
#if canImport(UIKit)
import UIKit
#endif

/// Animations that respect the iOS setting "Bewegung reduzieren": with it, changes appear at once.
/// Use these instead of `.animation(_:value:)` and `withAnimation`; `MotionAuditTests` checks that.
/// Sheets, dialogs and pushed screens come from iOS, which reduces them itself.
extension View {
    public func vAnimation<Value: Equatable>(_ animation: Animation, value: Value) -> some View {
        modifier(VAnimationModifier(animation: animation, value: value))
    }
}

private struct VAnimationModifier<Value: Equatable>: ViewModifier {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let animation: Animation
    let value: Value

    func body(content: Content) -> some View {
        content.animation(reduceMotion ? nil : animation, value: value)
    }
}

/// `withAnimation` that changes the state without an animation while "Bewegung reduzieren" is on.
@MainActor
public func withVAnimation(
    _ animation: Animation = .default, _ changes: () -> Void, completion: @escaping () -> Void = {}
) {
    #if canImport(UIKit)
    let reduceMotion = UIAccessibility.isReduceMotionEnabled
    #else
    let reduceMotion = false
    #endif
    withAnimation(reduceMotion ? nil : animation, changes, completion: completion)
}
