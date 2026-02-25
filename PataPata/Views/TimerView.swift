import SwiftUI

/// Timer mode: picker for input, flip countdown display, and control buttons.
/// Rearranges layout for landscape orientation.
struct TimerView: View {
    @StateObject private var viewModel = TimerViewModel()
    @Environment(\.verticalSizeClass) private var vSizeClass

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
        .alert("Time's Up!", isPresented: $viewModel.showFinishedAlert) {
            Button("OK") {
                viewModel.reset()
            }
        } message: {
            Text("The countdown has finished.")
        }
    }

    // MARK: - Portrait

    private func portraitBody(layout: DigitLayout) -> some View {
        VStack(spacing: 28) {
            if viewModel.phase == .idle {
                pickerSection
            }

            flipDisplay(layout: layout)
            controlButtons
        }
    }

    // MARK: - Landscape

    private func landscapeBody(layout: DigitLayout) -> some View {
        HStack(spacing: 32) {
            if viewModel.phase == .idle {
                pickerSection
            }

            VStack(spacing: 16) {
                flipDisplay(layout: layout)
                controlButtons
            }
        }
        .padding(.horizontal, 16)
    }

    // MARK: - Flip Display

    private func flipDisplay(layout: DigitLayout) -> some View {
        HStack(spacing: layout.colonSpacing) {
            DigitPairView(value: viewModel.displayMinutes, digitWidth: layout.width, digitHeight: layout.height, gap: layout.interDigitGap)
            ColonView(height: layout.height)
            DigitPairView(value: viewModel.displaySeconds, digitWidth: layout.width, digitHeight: layout.height, gap: layout.interDigitGap)
        }
    }

    // MARK: - Picker

    private var pickerSection: some View {
        HStack(spacing: 0) {
            Picker("Minutes", selection: $viewModel.inputMinutes) {
                ForEach(0..<60, id: \.self) { m in
                    Text("\(m) min").tag(m)
                }
            }
            .pickerStyle(.wheel)
            .frame(width: 120)
            .clipped()
            .onChange(of: viewModel.inputMinutes) { m in
                viewModel.displayMinutes = m
            }

            Picker("Seconds", selection: $viewModel.inputSeconds) {
                ForEach(0..<60, id: \.self) { s in
                    Text("\(s) sec").tag(s)
                }
            }
            .pickerStyle(.wheel)
            .frame(width: 120)
            .clipped()
            .onChange(of: viewModel.inputSeconds) { s in
                viewModel.displaySeconds = s
            }
        }
        .frame(height: 140)
    }

    // MARK: - Buttons

    private var controlButtons: some View {
        HStack(spacing: 24) {
            switch viewModel.phase {
            case .idle:
                timerButton(title: "Start", color: .green) {
                    viewModel.start()
                }
            case .running:
                timerButton(title: "Pause", color: .orange) {
                    viewModel.pause()
                }
                timerButton(title: "Reset", color: .red) {
                    viewModel.reset()
                }
            case .paused:
                timerButton(title: "Resume", color: .green) {
                    viewModel.start()
                }
                timerButton(title: "Reset", color: .red) {
                    viewModel.reset()
                }
            case .finished:
                timerButton(title: "Reset", color: .red) {
                    viewModel.reset()
                }
            }
        }
    }

    private func timerButton(title: String, color: Color, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 16, weight: .semibold, design: .rounded))
                .foregroundColor(.white)
                .frame(width: 100, height: 44)
                .background(
                    Capsule()
                        .fill(color.opacity(0.85))
                )
        }
    }
}
