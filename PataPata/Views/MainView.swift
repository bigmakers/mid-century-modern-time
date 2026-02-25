import SwiftUI

/// Root view with a segmented control to switch between Clock, Timer, and Pomodoro modes.
struct MainView: View {
    enum Mode: String, CaseIterable {
        case clock = "Clock"
        case timer = "Timer"
        case pomodoro = "Pomodoro"
    }

    @State private var selectedMode: Mode = .clock
    @State private var showSettings = false
    @ObservedObject private var settingsVM = SettingsViewModel.shared

    var body: some View {
        ZStack {
            // Full-screen background (user-selectable color)
            settingsVM.backgroundColor
                .ignoresSafeArea()

            VStack(spacing: 0) {
                // Top bar: segmented control + gear icon
                HStack {
                    Spacer()
                        .frame(width: 44)

                    Spacer()

                    Picker("Mode", selection: $selectedMode) {
                        ForEach(Mode.allCases, id: \.self) { mode in
                            Text(mode.rawValue).tag(mode)
                        }
                    }
                    .pickerStyle(.segmented)
                    .frame(maxWidth: 280)

                    Spacer()

                    Button {
                        showSettings = true
                    } label: {
                        Image(systemName: "gearshape.fill")
                            .font(.system(size: 20))
                            .foregroundColor(settingsVM.foregroundSecondary)
                    }
                    .frame(width: 44)
                }
                .padding(.horizontal, 16)
                .padding(.top, 16)
                .padding(.bottom, 24)

                // Free message
                if !settingsVM.freeMessage.isEmpty {
                    Text(settingsVM.freeMessage)
                        .font(.custom("Outfit-Medium", size: 22))
                        .foregroundColor(settingsVM.foregroundPrimary)
                        .tracking(1.5)
                        .lineLimit(2)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 24)
                }

                Spacer()

                // Active view
                switch selectedMode {
                case .clock:
                    ClockView()
                        .transition(.opacity)
                case .timer:
                    TimerView()
                        .transition(.opacity)
                case .pomodoro:
                    PomodoroView()
                        .transition(.opacity)
                }

                Spacer()

                // Music player bar (conditional)
                if settingsVM.showMusicPlayer {
                    MusicPlayerView()
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                        .padding(.bottom, 8)
                }
            }
        }
        .preferredColorScheme(.dark)
        .animation(.easeInOut(duration: 0.25), value: selectedMode)
        .animation(.easeInOut(duration: 0.3), value: settingsVM.showMusicPlayer)
        .sheet(isPresented: $showSettings) {
            SettingsView(viewModel: settingsVM)
        }
        .onAppear {
            settingsVM.applyIdleTimer()
        }
    }
}
