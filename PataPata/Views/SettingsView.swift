import SwiftUI

/// Settings screen presented as a sheet.
struct SettingsView: View {
    @ObservedObject var viewModel: SettingsViewModel
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationView {
            List {
                // MARK: - Message
                Section {
                    TextField("Enter message...", text: $viewModel.freeMessage)
                        .textFieldStyle(.roundedBorder)
                } header: {
                    Text("Message")
                } footer: {
                    Text("Displayed above the clock. Use for goals, store name, etc.")
                }

                // MARK: - Display
                Section {
                    Toggle(isOn: $viewModel.keepScreenOn) {
                        Label {
                            VStack(alignment: .leading, spacing: 2) {
                                Text("Keep Screen On")
                                Text("Prevent the display from sleeping")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                        } icon: {
                            Image(systemName: "sun.max.fill")
                                .foregroundColor(.yellow)
                        }
                    }
                } header: {
                    Text("Display")
                }

                // MARK: - Background Color
                Section {
                    VStack(alignment: .leading, spacing: 10) {
                        Text("Background Color")
                            .font(.subheadline)

                        HStack(spacing: 4) {
                            ForEach(BackgroundPreset.all) { preset in
                                Button {
                                    viewModel.backgroundColorIndex = preset.id
                                } label: {
                                    ZStack {
                                        Circle()
                                            .fill(preset.color)
                                            .frame(width: 34, height: 34)
                                            .overlay(
                                                Circle()
                                                    .stroke(
                                                        viewModel.backgroundColorIndex == preset.id
                                                            ? Color.accentColor : Color.white.opacity(0.3),
                                                        lineWidth: viewModel.backgroundColorIndex == preset.id ? 2.5 : 1
                                                    )
                                            )

                                        if viewModel.backgroundColorIndex == preset.id {
                                            Image(systemName: "checkmark")
                                                .font(.system(size: 12, weight: .bold))
                                                .foregroundColor(preset.id == 6 ? .black : .white)
                                        }
                                    }
                                    .frame(width: 44, height: 44)
                                    .contentShape(Rectangle())
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                    .padding(.vertical, 4)
                } header: {
                    Text("Appearance")
                }

                // MARK: - Feedback
                Section {
                    Toggle(isOn: $viewModel.hapticsEnabled) {
                        Label {
                            VStack(alignment: .leading, spacing: 2) {
                                Text("Haptics")
                                Text("Vibrate when cards flip")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                        } icon: {
                            Image(systemName: "iphone.radiowaves.left.and.right")
                                .foregroundColor(.blue)
                        }
                    }
                } header: {
                    Text("Feedback")
                }

                // MARK: - Music
                Section {
                    Toggle(isOn: $viewModel.showMusicPlayer) {
                        Label {
                            VStack(alignment: .leading, spacing: 2) {
                                Text("Music Controls")
                                Text("Show playback bar on main screen")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                        } icon: {
                            Image(systemName: "music.note.list")
                                .foregroundColor(.pink)
                        }
                    }
                } header: {
                    Text("Music")
                }
            }
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }
}
