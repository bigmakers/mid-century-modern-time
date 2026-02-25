import SwiftUI
import MediaPlayer

// MARK: - External Music App Launcher

enum ExternalMusicApp: String, CaseIterable, Identifiable {
    case spotify = "spotify://"
    case amazonMusic = "amznmp3://"
    case youtubeMusic = "youtubemusic://"

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .spotify: return "Spotify"
        case .amazonMusic: return "Amazon"
        case .youtubeMusic: return "YouTube"
        }
    }

    var iconName: String {
        switch self {
        case .spotify: return "waveform"
        case .amazonMusic: return "headphones"
        case .youtubeMusic: return "play.rectangle.fill"
        }
    }

    var iconColor: Color {
        switch self {
        case .spotify: return .green
        case .amazonMusic: return .cyan
        case .youtubeMusic: return .red
        }
    }

    func open() {
        guard let url = URL(string: rawValue),
              UIApplication.shared.canOpenURL(url) else { return }
        UIApplication.shared.open(url)
    }
}

// MARK: - Music Player ViewModel

/// Wraps MPMusicPlayerController.systemMusicPlayer for Apple Music control.
final class MusicPlayerViewModel: ObservableObject {

    @Published var songTitle: String = ""
    @Published var artistName: String = ""
    @Published var albumArtwork: UIImage?
    @Published var isPlaying: Bool = false
    @Published var hasMusic: Bool = false

    private let player = MPMusicPlayerController.systemMusicPlayer
    private var nowPlayingObserver: NSObjectProtocol?
    private var playbackStateObserver: NSObjectProtocol?

    init() {
        player.beginGeneratingPlaybackNotifications()

        nowPlayingObserver = NotificationCenter.default.addObserver(
            forName: .MPMusicPlayerControllerNowPlayingItemDidChange,
            object: player,
            queue: .main
        ) { [weak self] _ in
            self?.updateNowPlaying()
        }

        playbackStateObserver = NotificationCenter.default.addObserver(
            forName: .MPMusicPlayerControllerPlaybackStateDidChange,
            object: player,
            queue: .main
        ) { [weak self] _ in
            self?.updatePlaybackState()
        }

        updateNowPlaying()
        updatePlaybackState()
    }

    deinit {
        player.endGeneratingPlaybackNotifications()
        if let obs = nowPlayingObserver { NotificationCenter.default.removeObserver(obs) }
        if let obs = playbackStateObserver { NotificationCenter.default.removeObserver(obs) }
    }

    // MARK: - Actions

    func togglePlayPause() {
        if isPlaying {
            player.pause()
        } else {
            player.play()
        }
        HapticManager.buttonTap()
    }

    func skipForward() {
        player.skipToNextItem()
        HapticManager.buttonTap()
    }

    func skipBackward() {
        player.skipToPreviousItem()
        HapticManager.buttonTap()
    }

    // MARK: - State Updates

    private func updateNowPlaying() {
        guard let item = player.nowPlayingItem else {
            songTitle = ""
            artistName = ""
            albumArtwork = nil
            hasMusic = false
            return
        }
        songTitle = item.title ?? "Unknown"
        artistName = item.artist ?? ""
        albumArtwork = item.artwork?.image(at: CGSize(width: 60, height: 60))
        hasMusic = true
    }

    private func updatePlaybackState() {
        isPlaying = (player.playbackState == .playing)
    }
}
