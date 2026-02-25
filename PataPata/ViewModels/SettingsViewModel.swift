import SwiftUI
import Combine

// MARK: - Background Color Presets

struct BackgroundPreset: Identifiable {
    let id: Int
    let name: String
    let color: Color

    static let all: [BackgroundPreset] = [
        BackgroundPreset(id: 0, name: "Black",     color: Color(red: 0.08, green: 0.08, blue: 0.08)),
        BackgroundPreset(id: 1, name: "Orange",    color: Color(red: 0.80, green: 0.33, blue: 0.00)),
        BackgroundPreset(id: 2, name: "Beige",     color: Color(red: 0.78, green: 0.68, blue: 0.50)),
        BackgroundPreset(id: 3, name: "Turquoise", color: Color(red: 0.00, green: 0.50, blue: 0.50)),
        BackgroundPreset(id: 4, name: "Yellow",    color: Color(red: 0.80, green: 0.72, blue: 0.00)),
        BackgroundPreset(id: 5, name: "Brown",     color: Color(red: 0.36, green: 0.20, blue: 0.09)),
        BackgroundPreset(id: 6, name: "White",     color: Color(red: 0.96, green: 0.96, blue: 0.96)),
    ]
}

// MARK: - Settings ViewModel

/// Persists user settings via UserDefaults and applies them.
final class SettingsViewModel: ObservableObject {

    static let shared = SettingsViewModel()

    private enum Key {
        static let keepScreenOn = "keepScreenOn"
        static let hapticsEnabled = "hapticsEnabled"
        static let showMusicPlayer = "showMusicPlayer"
        static let backgroundColorIndex = "backgroundColorIndex"
        static let freeMessage = "freeMessage"
    }

    @Published var keepScreenOn: Bool {
        didSet {
            UserDefaults.standard.set(keepScreenOn, forKey: Key.keepScreenOn)
            applyIdleTimer()
        }
    }

    @Published var hapticsEnabled: Bool {
        didSet {
            UserDefaults.standard.set(hapticsEnabled, forKey: Key.hapticsEnabled)
        }
    }

    @Published var showMusicPlayer: Bool {
        didSet {
            UserDefaults.standard.set(showMusicPlayer, forKey: Key.showMusicPlayer)
        }
    }

    @Published var backgroundColorIndex: Int {
        didSet {
            UserDefaults.standard.set(backgroundColorIndex, forKey: Key.backgroundColorIndex)
        }
    }

    @Published var freeMessage: String {
        didSet {
            UserDefaults.standard.set(freeMessage, forKey: Key.freeMessage)
        }
    }

    var backgroundColor: Color {
        let presets = BackgroundPreset.all
        let idx = min(max(backgroundColorIndex, 0), presets.count - 1)
        return presets[idx].color
    }

    /// Whether the current background is light (Beige, Yellow, White)
    var isLightBackground: Bool {
        [2, 4, 6].contains(backgroundColorIndex)
    }

    /// Primary foreground color that contrasts with the background
    var foregroundPrimary: Color {
        switch backgroundColorIndex {
        case 0:        return Color(white: 0.50)        // Black → gray
        case 2, 4, 6: return Color.black.opacity(0.7)   // Beige, Yellow, White → dark
        default:       return Color.white.opacity(0.9)   // Orange, Turquoise, Brown → white
        }
    }

    /// Secondary (dimmer) foreground color
    var foregroundSecondary: Color {
        switch backgroundColorIndex {
        case 0:        return Color(white: 0.40)
        case 2, 4, 6: return Color.black.opacity(0.45)
        default:       return Color.white.opacity(0.6)
        }
    }

    init() {
        // Default values on first launch
        if UserDefaults.standard.object(forKey: Key.hapticsEnabled) == nil {
            UserDefaults.standard.set(true, forKey: Key.hapticsEnabled)
        }
        if UserDefaults.standard.object(forKey: Key.showMusicPlayer) == nil {
            UserDefaults.standard.set(true, forKey: Key.showMusicPlayer)
        }

        self.keepScreenOn = UserDefaults.standard.bool(forKey: Key.keepScreenOn)
        self.hapticsEnabled = UserDefaults.standard.bool(forKey: Key.hapticsEnabled)
        self.showMusicPlayer = UserDefaults.standard.bool(forKey: Key.showMusicPlayer)
        self.backgroundColorIndex = UserDefaults.standard.integer(forKey: Key.backgroundColorIndex)
        self.freeMessage = UserDefaults.standard.string(forKey: Key.freeMessage) ?? ""
        applyIdleTimer()
    }

    func applyIdleTimer() {
        UIApplication.shared.isIdleTimerDisabled = keepScreenOn
    }
}
