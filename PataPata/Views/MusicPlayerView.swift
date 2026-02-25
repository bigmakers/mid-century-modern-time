import SwiftUI

/// Compact music control bar displayed at the bottom of the main screen.
struct MusicPlayerView: View {
    @StateObject private var viewModel = MusicPlayerViewModel()

    var body: some View {
        HStack(spacing: 12) {
            artworkView
            songInfoView
            Spacer()
            playbackControls
            appLauncherButtons
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 8)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color(white: 0.13))
        )
        .padding(.horizontal, 16)
    }

    // MARK: - Artwork

    private var artworkView: some View {
        Group {
            if let artwork = viewModel.albumArtwork {
                Image(uiImage: artwork)
                    .resizable()
                    .aspectRatio(contentMode: .fill)
            } else {
                ZStack {
                    Color(white: 0.18)
                    Image(systemName: "music.note")
                        .font(.system(size: 16))
                        .foregroundColor(Color(white: 0.40))
                }
            }
        }
        .frame(width: 40, height: 40)
        .clipShape(RoundedRectangle(cornerRadius: 6))
    }

    // MARK: - Song Info

    private var songInfoView: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(viewModel.hasMusic ? viewModel.songTitle : "Not Playing")
                .font(.system(size: 13, weight: .medium))
                .foregroundColor(Color(white: 0.90))
                .lineLimit(1)

            Text(viewModel.hasMusic ? viewModel.artistName : "Open a music app to play")
                .font(.system(size: 11))
                .foregroundColor(Color(white: 0.50))
                .lineLimit(1)
        }
        .frame(maxWidth: 120, alignment: .leading)
    }

    // MARK: - Playback Controls

    private var playbackControls: some View {
        HStack(spacing: 16) {
            Button { viewModel.skipBackward() } label: {
                Image(systemName: "backward.fill")
                    .font(.system(size: 14))
                    .foregroundColor(Color(white: 0.75))
            }

            Button { viewModel.togglePlayPause() } label: {
                Image(systemName: viewModel.isPlaying ? "pause.fill" : "play.fill")
                    .font(.system(size: 18))
                    .foregroundColor(Color(white: 0.95))
            }

            Button { viewModel.skipForward() } label: {
                Image(systemName: "forward.fill")
                    .font(.system(size: 14))
                    .foregroundColor(Color(white: 0.75))
            }
        }
    }

    // MARK: - External App Launchers

    private var appLauncherButtons: some View {
        HStack(spacing: 10) {
            Divider()
                .frame(height: 24)
                .overlay(Color(white: 0.25))

            ForEach(ExternalMusicApp.allCases) { app in
                Button { app.open() } label: {
                    Image(systemName: app.iconName)
                        .font(.system(size: 13))
                        .foregroundColor(app.iconColor.opacity(0.8))
                }
            }
        }
    }
}
