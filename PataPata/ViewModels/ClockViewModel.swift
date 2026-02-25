import Foundation
import Combine

/// Publishes the current hour, minute, and second as separate integers
/// so each digit pair can animate independently.
final class ClockViewModel: ObservableObject {
    @Published var hours: Int = 0
    @Published var minutes: Int = 0
    @Published var seconds: Int = 0
    @Published var dateString: String = ""

    private var timer: AnyCancellable?
    private let calendar = Calendar.current

    private lazy var dateFormatter: DateFormatter = {
        let f = DateFormatter()
        f.locale = Locale(identifier: "en_US_POSIX")
        f.dateFormat = "yyyy  MMM d  EEE"
        return f
    }()

    init() {
        updateTime()
        timer = Timer.publish(every: 0.2, on: .main, in: .common)
            .autoconnect()
            .sink { [weak self] _ in
                self?.updateTime()
            }
    }

    private func updateTime() {
        let now = Date()
        let h = calendar.component(.hour, from: now)
        let m = calendar.component(.minute, from: now)
        let s = calendar.component(.second, from: now)

        if s != seconds {
            hours = h
            minutes = m
            seconds = s
            dateString = dateFormatter.string(from: now).uppercased()
        }
    }
}
