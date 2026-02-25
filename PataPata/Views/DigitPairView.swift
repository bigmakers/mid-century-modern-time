import SwiftUI

/// Displays a two-digit value (e.g. "07") using two FlipDigitViews side by side.
struct DigitPairView: View {
    let value: Int
    let digitWidth: CGFloat
    let digitHeight: CGFloat
    let gap: CGFloat
    let interactive: Bool

    init(value: Int, digitWidth: CGFloat = 54, digitHeight: CGFloat = 80, gap: CGFloat = 2, interactive: Bool = false) {
        self.value = min(max(value, 0), 99) // clamp 0–99
        self.digitWidth = digitWidth
        self.digitHeight = digitHeight
        self.gap = gap
        self.interactive = interactive
    }

    private var tens: Int { value / 10 }
    private var ones: Int { value % 10 }

    var body: some View {
        HStack(spacing: gap) {
            FlipDigitView(digit: tens, width: digitWidth, height: digitHeight, interactive: interactive)
            FlipDigitView(digit: ones, width: digitWidth, height: digitHeight, interactive: interactive)
        }
    }
}
