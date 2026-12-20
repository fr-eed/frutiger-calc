import SwiftUI

struct GlassKeyButton: View {
    let label: String
    let action: () -> Void

    @State private var pressCount = 0

    var body: some View {
        Button {
            pressCount += 1
            action()
        } label: {
            Text(label)
                .font(.system(size: 28, weight: .medium, design: .rounded))
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity)
                .frame(height: 64)
                .contentShape(.capsule)
        }
        .buttonStyle(.plain)
        .glassEffect(.clear.interactive(), in: .capsule)
        .modifier(WaterWobbleModifier(trigger: pressCount))
    }
}

struct WaterWobbleModifier: ViewModifier {
    let trigger: Int

    func body(content: Content) -> some View {
        content.keyframeAnimator(initialValue: WobbleScale(), trigger: trigger) { view, scale in
            view.scaleEffect(x: scale.horizontal, y: scale.vertical)
        } keyframes: { _ in
            KeyframeTrack(\.horizontal) {
                SpringKeyframe(1.12, duration: 0.10, spring: .snappy)
                SpringKeyframe(0.94, duration: 0.14, spring: .bouncy)
                SpringKeyframe(1.03, duration: 0.14, spring: .bouncy)
                SpringKeyframe(1.00, duration: 0.25, spring: .bouncy)
            }

            KeyframeTrack(\.vertical) {
                SpringKeyframe(0.88, duration: 0.10, spring: .snappy)
                SpringKeyframe(1.08, duration: 0.14, spring: .bouncy)
                SpringKeyframe(0.98, duration: 0.14, spring: .bouncy)
                SpringKeyframe(1.00, duration: 0.25, spring: .bouncy)
            }
        }
    }
}

struct WobbleScale {
    var horizontal: CGFloat = 1
    var vertical: CGFloat = 1
}
