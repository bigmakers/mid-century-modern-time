import SwiftUI

/// Animated colon separator between digit pairs, pulsing gently.
struct ColonView: View {
    let height: CGFloat
    @State private var opacity: Double = 1.0
    @ObservedObject private var settings = SettingsViewModel.shared

    private var dotSize: CGFloat { max(6, height * 0.09) }

    var body: some View {
        VStack(spacing: height * 0.18) {
            colonDot
            colonDot
        }
        .frame(width: 12, height: height)
        .onAppear {
            withAnimation(.easeInOut(duration: 0.6).repeatForever(autoreverses: true)) {
                opacity = 0.3
            }
        }
    }

    private var colonDot: some View {
        Circle()
            .fill(settings.foregroundPrimary)
            .frame(width: dotSize, height: dotSize)
            .opacity(opacity)
    }
}
