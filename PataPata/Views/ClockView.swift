import SwiftUI

/// Displays HH:mm:ss flip-clock with a date label below.
/// Adapts digit size to fit both portrait and landscape orientations.
struct ClockView: View {
    @StateObject private var viewModel = ClockViewModel()
    @ObservedObject private var settings = SettingsViewModel.shared


    var body: some View {
        GeometryReader { geo in
            let layout = DigitLayout.clock(in: geo.size)

            VStack(spacing: layout.height * 0.18) {
                HStack(spacing: layout.colonSpacing) {
                    DigitPairView(value: viewModel.hours, digitWidth: layout.width, digitHeight: layout.height, gap: layout.interDigitGap, interactive: true)
                    ColonView(height: layout.height)
                    DigitPairView(value: viewModel.minutes, digitWidth: layout.width, digitHeight: layout.height, gap: layout.interDigitGap, interactive: true)
                    ColonView(height: layout.height)
                    DigitPairView(value: viewModel.seconds, digitWidth: layout.width, digitHeight: layout.height, gap: layout.interDigitGap, interactive: true)
                }

                Text(viewModel.dateString)
                    .font(.custom("Outfit-Medium", size: layout.height * 0.19))
                    .foregroundColor(settings.foregroundPrimary)
                    .tracking(3)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }
}
