import SwiftUI

/// Pomodoro timer view: 25 min focus / 5 min break cycles with flip display.
struct PomodoroView: View {
    @StateObject private var viewModel = PomodoroViewModel()
    @Environment(\.verticalSizeClass) private var vSizeClass
    @ObservedObject private var settings = SettingsViewModel.shared

    var body: some View {
        GeometryReader { geo in
            let layout = DigitLayout.timer(in: geo.size)
            let isLandscape = vSizeClass == .compact

            Group {
                if isLandscape {
                    landscapeBody(layout: layout)
                } else {
                    portraitBody(layout: layout)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .alert(viewModel.alertMessage, isPresented: $viewModel.showFinishedAlert) {
            Button("Start") {
                viewModel.start()
            }
            Button("OK", role: .cancel) { }
        }
    }

    // MARK: - Portrait

    private func portraitBody(layout: DigitLayout) -> some View {
        VStack(spacing: 20) {
            phaseLabel
            sessionLabel
            flipDisplay(layout: layout)
            controlButtons
        }
    }

    // MARK: - Landscape

    private func landscapeBody(layout: DigitLayout) -> some View {
        HStack(spacing: 24) {
            VStack(spacing: 8) {
                phaseLabel
                sessionLabel
            }

            flipDisplay(layout: layout)

            controlButtons
        }
        .padding(.horizontal, 16)
    }

    // MARK: - Shared Components

    private func flipDisplay(layout: DigitLayout) -> some View {
        HStack(spacing: layout.colonSpacing) {
            DigitPairView(value: viewModel.displayMinutes, digitWidth: layout.width, digitHeight: layout.height, gap: layout.interDigitGap)
            ColonView(height: layout.height)
            DigitPairView(value: viewModel.displaySeconds, digitWidth: layout.width, digitHeight: layout.height, gap: layout.interDigitGap)
        }
    }

    private var phaseLabel: some View {
        Text(viewModel.phase.rawValue.uppercased())
            .font(.custom("Outfit-Medium", size: 36))
            .foregroundColor(phaseColor)
            .padding(.horizontal, 20)
            .padding(.vertical, 8)
            .background(
                Capsule()
                    .fill(phaseColor.opacity(0.15))
            )
    }

    private var sessionLabel: some View {
        Text("Session \(viewModel.cycleCount + (viewModel.phase == .focus ? 1 : 0))")
            .font(.custom("Outfit-Medium", size: 28))
            .foregroundColor(settings.foregroundSecondary)
    }

    private var phaseColor: Color {
        switch viewModel.phase {
        case .idle: return Color(white: 0.5)
        case .focus: return .red
        case .shortBreak: return .green
        case .finished: return .orange
        }
    }

    // MARK: - Controls

    private var controlButtons: some View {
        let isLandscape = vSizeClass == .compact

        return Group {
            if isLandscape {
                VStack(spacing: 10) { buttonContent }
            } else {
                HStack(spacing: 20) { buttonContent }
            }
        }
    }

    @ViewBuilder
    private var buttonContent: some View {
        switch viewModel.phase {
        case .idle:
            pomodoroButton(title: "Start", color: .red) {
                viewModel.start()
            }
        case .focus, .shortBreak:
            if viewModel.isRunning {
                pomodoroButton(title: "Pause", color: .orange) {
                    viewModel.pause()
                }
            } else {
                pomodoroButton(title: "Resume", color: .green) {
                    viewModel.start()
                }
            }
            pomodoroButton(title: "Skip", color: Color(white: 0.4)) {
                viewModel.skip()
            }
            pomodoroButton(title: "Reset", color: .red.opacity(0.7)) {
                viewModel.reset()
            }
        case .finished:
            pomodoroButton(title: "Reset", color: .red) {
                viewModel.reset()
            }
        }
    }

    private func pomodoroButton(title: String, color: Color, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 15, weight: .semibold, design: .rounded))
                .foregroundColor(.white)
                .frame(width: 88, height: 36)
                .background(
                    Capsule()
                        .fill(color.opacity(0.85))
                )
        }
    }
}
