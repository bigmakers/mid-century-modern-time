import Foundation
import Combine

enum PomodoroPhase: String {
    case idle = "Ready"
    case focus = "Focus"
    case shortBreak = "Break"
    case finished = "Done"
}

/// Manages the Pomodoro technique: 25 min focus → 5 min break, repeating.
final class PomodoroViewModel: ObservableObject {

    // MARK: - Configuration

    let focusDuration: Int = 25 * 60   // 25 minutes
    let breakDuration: Int = 5 * 60    // 5 minutes

    // MARK: - Published State

    @Published var phase: PomodoroPhase = .idle
    @Published var displayMinutes: Int = 25
    @Published var displaySeconds: Int = 0
    @Published var cycleCount: Int = 0       // completed focus sessions
    @Published var isRunning: Bool = false
    @Published var showFinishedAlert: Bool = false
    @Published var alertMessage: String = ""

    // MARK: - Private

    private var remainingSeconds: Int = 25 * 60
    private var timer: AnyCancellable?

    // MARK: - Actions

    func start() {
        guard !isRunning else { return }

        if phase == .idle {
            remainingSeconds = focusDuration
            phase = .focus
        }
        isRunning = true
        startTimer()
    }

    func pause() {
        guard isRunning else { return }
        isRunning = false
        timer?.cancel()
        timer = nil
    }

    func reset() {
        timer?.cancel()
        timer = nil
        isRunning = false
        phase = .idle
        cycleCount = 0
        remainingSeconds = focusDuration
        updateDisplay()
    }

    func skip() {
        timer?.cancel()
        timer = nil
        isRunning = false

        // Move to next phase and auto-start
        switch phase {
        case .focus:
            cycleCount += 1
            phase = .shortBreak
            remainingSeconds = breakDuration
        case .shortBreak:
            phase = .focus
            remainingSeconds = focusDuration
        default:
            break
        }
        updateDisplay()
        start()
    }

    // MARK: - Timer

    private func startTimer() {
        timer?.cancel()
        timer = Timer.publish(every: 1, on: .main, in: .common)
            .autoconnect()
            .sink { [weak self] _ in
                self?.tick()
            }
    }

    private func tick() {
        guard remainingSeconds > 0 else { return }
        remainingSeconds -= 1
        updateDisplay()

        if remainingSeconds == 0 {
            timer?.cancel()
            timer = nil
            isRunning = false
            HapticManager.timerFinished()
            transitionToNextPhase()
        }
    }

    private func transitionToNextPhase() {
        switch phase {
        case .focus:
            cycleCount += 1
            phase = .shortBreak
            remainingSeconds = breakDuration
            alertMessage = "Focus session #\(cycleCount) complete! Take a break."
            showFinishedAlert = true
        case .shortBreak:
            phase = .focus
            remainingSeconds = focusDuration
            alertMessage = "Break is over! Time to focus."
            showFinishedAlert = true
        default:
            break
        }
        updateDisplay()
    }

    private func updateDisplay() {
        displayMinutes = remainingSeconds / 60
        displaySeconds = remainingSeconds % 60
    }
}
