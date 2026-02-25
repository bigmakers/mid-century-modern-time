import UIKit
import AudioToolbox

/// Haptic feedback and sound manager
enum HapticManager {

    private static let lightImpact = UIImpactFeedbackGenerator(style: .rigid)
    private static let notification = UINotificationFeedbackGenerator()

    /// Prepare generators for low-latency feedback
    static func prepare() {
        guard SettingsViewModel.shared.hapticsEnabled else { return }
        lightImpact.prepare()
        notification.prepare()
    }

    /// Trigger a light "click" when a card lands
    static func flipLanded() {
        guard SettingsViewModel.shared.hapticsEnabled else { return }
        lightImpact.impactOccurred(intensity: 0.6)
    }

    /// Light tap for music control buttons
    static func buttonTap() {
        guard SettingsViewModel.shared.hapticsEnabled else { return }
        lightImpact.impactOccurred(intensity: 0.4)
    }

    /// Trigger a strong notification vibration + alarm sound (timer/pomodoro finished)
    static func timerFinished() {
        // Always play the alarm sound (even if haptics are off)
        AudioServicesPlayAlertSound(SystemSoundID(1005))  // system alarm tone

        guard SettingsViewModel.shared.hapticsEnabled else { return }
        notification.notificationOccurred(.error)
    }
}
