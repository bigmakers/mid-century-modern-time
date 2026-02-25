import SwiftUI

// MARK: - Card Constants

/// Shared sizing / styling for the flip-card halves
private enum CardStyle {
    static let cornerRadius: CGFloat = 6
    static let slitGap: CGFloat = 1.5
    static let perspective: CGFloat = 0.4
    static let flipDuration: Double = 0.4
    static let cardColor = Color(white: 0.13)
    static let cardHighlight = Color(white: 0.22)
    static let digitColor = Color(white: 0.95)
}

// MARK: - Single Half-Card

/// Renders one half (top or bottom) of a digit card with realistic styling.
private struct HalfCardView: View {
    let digit: Int
    let isTop: Bool
    let width: CGFloat
    let halfHeight: CGFloat

    /// Full height used for the digit so it lines up across the slit
    private var fullHeight: CGFloat { halfHeight * 2 }

    private var fontSize: CGFloat { fullHeight * 1.08 }

    var body: some View {
        // Render the full-height digit, then clip to the desired half
        Text("\(digit)")
            .font(.system(size: fontSize, weight: .heavy, design: .monospaced))
            .foregroundColor(CardStyle.digitColor)
            .frame(width: width, height: fullHeight)
            .background(cardBackground)
            .frame(height: halfHeight, alignment: isTop ? .top : .bottom)
            .clipped()
            .cornerRadius(CardStyle.cornerRadius, corners: isTop ? [.topLeft, .topRight] : [.bottomLeft, .bottomRight])
    }

    /// Layered gradient to simulate plastic-like lighting
    @ViewBuilder
    private var cardBackground: some View {
        ZStack {
            CardStyle.cardColor

            // Subtle vertical gradient to mimic top-lit surface
            LinearGradient(
                colors: [
                    Color.white.opacity(isTop ? 0.07 : 0.0),
                    Color.white.opacity(0.0),
                    Color.black.opacity(isTop ? 0.0 : 0.10)
                ],
                startPoint: .top,
                endPoint: .bottom
            )
        }
    }
}

// MARK: - FlipDigitView

/// A single flip-digit display that animates a 3D card-flip when `digit` changes.
struct FlipDigitView: View {
    let digit: Int
    let width: CGFloat
    let height: CGFloat // total height (both halves + slit)
    let interactive: Bool // true = user can touch to freeze (clock mode)

    @State private var previousDigit: Int
    @State private var targetDigit: Int        // what the card is currently showing/aiming at
    @State private var flipAngle: Double = 0
    @State private var isAnimating: Bool = false
    @State private var animationID: UUID = UUID()
    @State private var isHeldByUser: Bool = false
    @State private var tiltAngle: Double = 0
    @State private var isRecovering: Bool = false

    init(digit: Int, width: CGFloat = 54, height: CGFloat = 80, interactive: Bool = false) {
        self.digit = digit
        self.width = width
        self.height = height
        self.interactive = interactive
        _previousDigit = State(initialValue: digit)
        _targetDigit = State(initialValue: digit)
    }

    private var halfHeight: CGFloat { (height - CardStyle.slitGap) / 2 }

    var body: some View {
        ZStack {
            // ---- Static background layers (always visible) ----

            VStack(spacing: CardStyle.slitGap) {
                // Upper background: shows target digit (revealed when top card flips away)
                HalfCardView(digit: targetDigit, isTop: true, width: width, halfHeight: halfHeight)

                // Lower background: shows previous digit until flap passes midpoint
                HalfCardView(
                    digit: flipAngle > 90 ? targetDigit : previousDigit,
                    isTop: false,
                    width: width,
                    halfHeight: halfHeight
                )
            }

            // ---- Flipping card overlay ----

            if isAnimating {
                flipCard
            }
        }
        .frame(width: width, height: height)
        .rotation3DEffect(
            .degrees(tiltAngle),
            axis: (x: 1, y: 0.15, z: 0),
            perspective: 0.3
        )
        .if(interactive) { view in
            view
                .contentShape(Rectangle())
                .gesture(
                    DragGesture(minimumDistance: 0)
                        .onChanged { _ in
                            if !isHeldByUser {
                                isHeldByUser = true
                                isRecovering = false

                                // Cancel any ongoing animation
                                let cancelID = UUID()
                                animationID = cancelID
                                isAnimating = false
                                flipAngle = 0

                                HapticManager.buttonTap()

                                // Tilt the card forward
                                withAnimation(.easeOut(duration: 0.15)) {
                                    tiltAngle = -12
                                }

                                // Knock: force flip to a far-away digit
                                let offset = Int.random(in: 3...5)
                                let knocked = (previousDigit - offset + 10) % 10
                                targetDigit = knocked
                                startFlipAnimation(duration: 0.25)
                            }
                        }
                        .onEnded { _ in
                            isHeldByUser = false

                            // Spring back from tilt
                            withAnimation(.spring(response: 0.5, dampingFraction: 0.4)) {
                                tiltAngle = 0
                            }

                            // After knock flip settles, chain-recover back to correct digit
                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                                if !isHeldByUser && previousDigit != digit {
                                    startChainRecovery()
                                }
                            }
                        }
                )
        }
        .if(!interactive) { view in
            view.allowsHitTesting(false)
        }
        .shadow(color: .black.opacity(0.5), radius: 3, y: 2)
        .onChange(of: digit) { newValue in
            guard !isHeldByUser, !isRecovering else { return }
            targetDigit = newValue
            guard newValue != previousDigit else { return }
            startFlipAnimation()
        }
        // Safety net: if state drifted, recover
        .onReceive(Timer.publish(every: 2.0, on: .main, in: .common).autoconnect()) { _ in
            if !isAnimating && !isHeldByUser && !isRecovering && previousDigit != digit {
                startChainRecovery()
            }
        }
    }

    // MARK: - Flip Card

    @ViewBuilder
    private var flipCard: some View {
        if flipAngle <= 90 {
            // Phase 1: Old digit top-half flips downward (0° → 90°)
            HalfCardView(digit: previousDigit, isTop: true, width: width, halfHeight: halfHeight)
                .shadow(color: .black.opacity(0.3 * (flipAngle / 90)), radius: 4, y: 2)
                .rotation3DEffect(
                    .degrees(-flipAngle),
                    axis: (x: 1, y: 0, z: 0),
                    anchor: .bottom,
                    perspective: CardStyle.perspective
                )
                .offset(y: -(halfHeight + CardStyle.slitGap) / 2)
        } else {
            // Phase 2: New digit bottom-half swings into place (90° → 0°)
            HalfCardView(digit: targetDigit, isTop: false, width: width, halfHeight: halfHeight)
                .shadow(color: .black.opacity(0.3 * ((180 - flipAngle) / 90)), radius: 4, y: -2)
                .rotation3DEffect(
                    .degrees(180 - flipAngle),
                    axis: (x: 1, y: 0, z: 0),
                    anchor: .top,
                    perspective: CardStyle.perspective
                )
                .offset(y: (halfHeight + CardStyle.slitGap) / 2)
        }
    }

    // MARK: - Animation

    private func startFlipAnimation(duration: Double = CardStyle.flipDuration) {
        let currentID = UUID()
        animationID = currentID

        flipAngle = 0
        isAnimating = true
        HapticManager.prepare()

        withAnimation(.easeIn(duration: duration * 0.45)) {
            flipAngle = 90
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + duration * 0.45) {
            guard animationID == currentID else { return }
            withAnimation(.easeOut(duration: duration * 0.55)) {
                flipAngle = 180
            }
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + duration) {
            guard animationID == currentID else { return }
            isAnimating = false
            previousDigit = targetDigit
            HapticManager.flipLanded()
        }
    }

    // MARK: - Chain Recovery (パタパタパタ)

    /// Starts a sequential chain of flips from the current wrong digit back to the correct digit
    private func startChainRecovery() {
        isRecovering = true
        chainStep()
    }

    /// One step in the chain: flip forward by 1, then schedule the next step
    private func chainStep() {
        guard previousDigit != digit, !isHeldByUser else {
            isRecovering = false
            // Sync targetDigit when done
            if previousDigit == digit {
                targetDigit = digit
            }
            return
        }

        let next = (previousDigit + 1) % 10
        targetDigit = next

        let stepDuration = 0.28
        startFlipAnimation(duration: stepDuration)

        // After this flip completes + small gap, do the next step
        DispatchQueue.main.asyncAfter(deadline: .now() + stepDuration + 0.07) {
            guard !isHeldByUser else {
                isRecovering = false
                return
            }
            chainStep()
        }
    }
}

// MARK: - Conditional View Modifier

private extension View {
    @ViewBuilder
    func `if`<Content: View>(_ condition: Bool, transform: (Self) -> Content) -> some View {
        if condition {
            transform(self)
        } else {
            self
        }
    }
}

// MARK: - Selective Corner Radius

private extension View {
    func cornerRadius(_ radius: CGFloat, corners: UIRectCorner) -> some View {
        clipShape(RoundedCornerShape(radius: radius, corners: corners))
    }
}

private struct RoundedCornerShape: Shape {
    var radius: CGFloat
    var corners: UIRectCorner

    func path(in rect: CGRect) -> Path {
        let path = UIBezierPath(
            roundedRect: rect,
            byRoundingCorners: corners,
            cornerRadii: CGSize(width: radius, height: radius)
        )
        return Path(path.cgPath)
    }
}
