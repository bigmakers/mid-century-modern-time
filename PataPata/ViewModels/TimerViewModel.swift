import Foundation
import Combine

enum TimerPhase {
    case idle
    case running
    case paused
    case finished
}

/// Manages a countdown timer with minute/second input, start/pause/reset.
final class TimerViewModel: ObservableObject {

    // MARK: - Published properties

    /// Picker-bound values (used when idle)
    @Published var inputMinutes: Int = 20
    @Published var inputSeconds: Int = 0

    /// Live countdown values
    @Published var displayMinutes: Int = 20
    @Published var displaySeconds: Int = 0

    @Published var phase: TimerPhase = .idle
    @Published var showFinishedAlert: Bool = false

    // MARK: - Private

    private var remainingSeconds: Int = 0
    private var timer: AnyCancellable?

    // MARK: - Actions

    func start() {
        switch phase {
        case .idle:
            remainingSeconds = inputMinutes * 60 + inputSeconds
            guard remainingSeconds > 0 else { return }
            phase = .running
            updateDisplay()
            startTimer()
        case .paused:
            phase = .running
            startTimer()
        default:
            break
        }
    }

    func pause() {
        guard phase == .running else { return }
        phase = .paused
        timer?.cancel()
        timer = nil
    }

    func reset() {
        timer?.cancel()
        timer = nil
        phase = .idle
        remainingSeconds = 0
        displayMinutes = inputMinutes
        displaySeconds = inputSeconds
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
            phase = .finished
            showFinishedAlert = true
            HapticManager.timerFinished()
        }
    }

    private func updateDisplay() {
        displayMinutes = remainingSeconds / 60
        displaySeconds = remainingSeconds % 60
    }
}
