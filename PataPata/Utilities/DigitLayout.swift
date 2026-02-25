import Foundation

/// Calculates digit card dimensions based on available screen size.
struct DigitLayout {
    let width: CGFloat
    let height: CGFloat
    let colonSpacing: CGFloat
    let interDigitGap: CGFloat

    /// Layout for clock mode (6 digits + 2 colons).
    static func clock(in size: CGSize) -> DigitLayout {
        let colonWidth: CGFloat = 12
        let colonCount: CGFloat = 2
        let digitCount: CGFloat = 6
        let interDigitGap: CGFloat = 2
        let pairCount: CGFloat = 3

        let colonSpacing: CGFloat = max(3, size.width * 0.008)
        let usedByColons = colonCount * (colonWidth + colonSpacing * 2)
        let usedByGaps = pairCount * interDigitGap
        let padding: CGFloat = 6

        let availableW = size.width - usedByColons - usedByGaps - padding
        let maxDigitW = availableW / digitCount

        let aspectH = maxDigitW * 1.48
        let maxH = size.height * 0.55
        let digitH = min(aspectH, maxH)
        let digitW = digitH / 1.48

        return DigitLayout(width: digitW, height: digitH, colonSpacing: colonSpacing, interDigitGap: interDigitGap)
    }

    /// Layout for timer mode (4 digits + 1 colon).
    static func timer(in size: CGSize) -> DigitLayout {
        let colonWidth: CGFloat = 12
        let digitCount: CGFloat = 4
        let interDigitGap: CGFloat = 2
        let pairCount: CGFloat = 2

        let colonSpacing: CGFloat = max(3, size.width * 0.01)
        let usedByColons = colonWidth + colonSpacing * 2
        let usedByGaps = pairCount * interDigitGap
        let padding: CGFloat = 6

        let availableW = size.width - usedByColons - usedByGaps - padding
        let maxDigitW = min(availableW / digitCount, 90)

        let aspectH = maxDigitW * 1.48
        let maxH = size.height * 0.40
        let digitH = min(aspectH, maxH)
        let digitW = digitH / 1.48

        return DigitLayout(width: digitW, height: digitH, colonSpacing: colonSpacing, interDigitGap: interDigitGap)
    }
}
