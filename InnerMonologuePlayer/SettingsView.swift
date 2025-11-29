//
//  SettingsView.swift
//  InnerMonologuePlayer
//
//  Created by Claude on 10/11/25.
//

import SwiftUI

struct SettingsView: View {
    @EnvironmentObject var store: IMStore
    @Environment(\.openURL) var openURL
    // @StateObject private var iapManager = IAPManager.shared
    @State private var showingExportSheet = false
    @State private var showingClearDataAlert = false
    // @State private var showingPremiumSheet = false
    @State private var exportMessage = ""

    private var appVersion: String {
        Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0.0"
    }

    var body: some View {
        NavigationView {
            ZStack {
                LinearGradient(
                    colors: [
                        Color(hex: "f5f7fa"),
                        Color(hex: "e8ecf3")
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()

                ScrollView {
                    VStack(spacing: 24) {
                        // Header
                        VStack(alignment: .leading, spacing: 8) {
                            HStack {
                                Image(systemName: "gearshape.fill")
                                    .font(.title)
                                    .foregroundStyle(
                                        LinearGradient(
                                            colors: [Color(hex: "667eea"), Color(hex: "764ba2")],
                                            startPoint: .topLeading,
                                            endPoint: .bottomTrailing
                                        )
                                    )

                                VStack(alignment: .leading) {
                                    Text("Settings")
                                        .font(.largeTitle)
                                        .fontWeight(.bold)

                                    Text("Customize your experience")
                                        .font(.subheadline)
                                        .foregroundColor(.secondary)
                                }

                                Spacer()
                            }
                        }
                        .padding(.horizontal, 20)
                        .padding(.top, 20)

                        // MARK: - Premium Banner (Commented Out)
                        /*
                        if !iapManager.isPremium {
                            Button(action: { showingPremiumSheet = true }) {
                                HStack(spacing: 16) {
                                    Image(systemName: "crown.fill")
                                        .font(.title2)
                                        .foregroundColor(.yellow)

                                    VStack(alignment: .leading, spacing: 4) {
                                        Text("Upgrade to Premium")
                                            .font(.headline)
                                            .fontWeight(.bold)
                                            .foregroundColor(.white)

                                        Text("Unlock themes & advanced voice")
                                            .font(.caption)
                                            .foregroundColor(.white.opacity(0.9))
                                    }

                                    Spacer()

                                    Image(systemName: "chevron.right")
                                        .foregroundColor(.white)
                                }
                                .padding(20)
                                .background(
                                    LinearGradient(
                                        colors: [Color(hex: "667eea"), Color(hex: "764ba2"), Color(hex: "f093fb")],
                                        startPoint: .leading,
                                        endPoint: .trailing
                                    )
                                )
                                .cornerRadius(20)
                                .shadow(color: Color(hex: "667eea").opacity(0.4), radius: 15, x: 0, y: 8)
                            }
                            .padding(.horizontal, 20)
                        } else {
                            HStack {
                                Image(systemName: "checkmark.seal.fill")
                                    .foregroundColor(Color(hex: "667eea"))
                                Text("Premium Active")
                                    .font(.headline)
                                    .fontWeight(.semibold)
                                Spacer()
                            }
                            .padding(16)
                            .background(
                                RoundedRectangle(cornerRadius: 16)
                                    .fill(Color(hex: "667eea").opacity(0.1))
                            )
                            .padding(.horizontal, 20)
                        }

                        // Premium: Theme Selection
                        if iapManager.isPremium {
                            VStack(spacing: 16) {
                                Label("Theme (Premium)", systemImage: "paintbrush.fill")
                                    .font(.headline)
                                    .foregroundColor(.primary)
                                    .frame(maxWidth: .infinity, alignment: .leading)

                                ScrollView(.horizontal, showsIndicators: false) {
                                    HStack(spacing: 12) {
                                        ForEach(AppTheme.allCases, id: \.self) { theme in
                                            ThemePreviewCard(
                                                theme: theme,
                                                isSelected: store.prefs.selectedTheme == theme,
                                                onSelect: {
                                                    var prefs = store.prefs
                                                    prefs.selectedTheme = theme
                                                    store.prefs = prefs
                                                }
                                            )
                                        }
                                    }
                                    .padding(.horizontal, 20)
                                }
                                .padding(.horizontal, -20)
                            }
                            .padding(20)
                            .background(
                                RoundedRectangle(cornerRadius: 20)
                                    .fill(.white)
                                    .shadow(color: .black.opacity(0.06), radius: 10, x: 0, y: 4)
                            )
                            .padding(.horizontal, 20)
                        }
                        */

                        // Voice Settings
                        VStack(spacing: 16) {
                            Label("Voice", systemImage: "waveform.circle.fill")
                                .font(.headline)
                                .foregroundColor(.primary)
                                .frame(maxWidth: .infinity, alignment: .leading)

                            VStack(alignment: .leading, spacing: 8) {
                                HStack {
                                    Text("Speech Rate")
                                        .font(.subheadline)
                                        .fontWeight(.medium)
                                    Spacer()
                                    Text(String(format: "%.2f", store.prefs.speechRate))
                                        .font(.subheadline)
                                        .foregroundColor(.secondary)
                                        .monospacedDigit()
                                }
                                Slider(value: Binding(
                                    get: { store.prefs.speechRate },
                                    set: { newValue in
                                        var prefs = store.prefs
                                        prefs.speechRate = newValue
                                        store.prefs = prefs
                                    }
                                ), in: 0.2...1.0, step: 0.05)
                                .tint(Color(hex: "667eea"))
                            }

                            VStack(alignment: .leading, spacing: 8) {
                                HStack {
                                    Text("Speech Pitch")
                                        .font(.subheadline)
                                        .fontWeight(.medium)
                                    Spacer()
                                    Text(String(format: "%.2f", store.prefs.speechPitch))
                                        .font(.subheadline)
                                        .foregroundColor(.secondary)
                                        .monospacedDigit()
                                }
                                Slider(value: Binding(
                                    get: { store.prefs.speechPitch },
                                    set: { newValue in
                                        var prefs = store.prefs
                                        prefs.speechPitch = newValue
                                        store.prefs = prefs
                                    }
                                ), in: 0.5...2.0, step: 0.1)
                                .tint(Color(hex: "667eea"))
                            }

                            VStack(alignment: .leading, spacing: 8) {
                                HStack {
                                    Text("Gap Between Notes")
                                        .font(.subheadline)
                                        .fontWeight(.medium)
                                    Spacer()
                                    Text("\(store.prefs.gapBetweenNotesSec)s")
                                        .font(.subheadline)
                                        .foregroundColor(.secondary)
                                }
                                Slider(value: Binding(
                                    get: { Double(store.prefs.gapBetweenNotesSec) },
                                    set: { newValue in
                                        var prefs = store.prefs
                                        prefs.gapBetweenNotesSec = Int(newValue)
                                        store.prefs = prefs
                                    }
                                ), in: 1...10, step: 1)
                                .tint(Color(hex: "667eea"))
                            }

                            // MARK: - Premium: Advanced Voice Controls (Commented Out)
                            /*
                            if iapManager.isPremium {
                                Divider()

                                VStack(alignment: .leading, spacing: 8) {
                                    HStack {
                                        Text("Volume (Premium)")
                                            .font(.subheadline)
                                            .fontWeight(.medium)
                                        Spacer()
                                        Text(String(format: "%.2f", store.prefs.voiceVolume))
                                            .font(.subheadline)
                                            .foregroundColor(.secondary)
                                            .monospacedDigit()
                                    }
                                    Slider(value: Binding(
                                        get: { store.prefs.voiceVolume },
                                        set: { newValue in
                                            var prefs = store.prefs
                                            prefs.voiceVolume = newValue
                                            store.prefs = prefs
                                        }
                                    ), in: 0.1...1.0, step: 0.1)
                                    .tint(Color(hex: "f093fb"))
                                }

                                VStack(alignment: .leading, spacing: 8) {
                                    HStack {
                                        Text("Pre-Delay (Premium)")
                                            .font(.subheadline)
                                            .fontWeight(.medium)
                                        Spacer()
                                        Text("\(store.prefs.voicePreDelay)s")
                                            .font(.subheadline)
                                            .foregroundColor(.secondary)
                                    }
                                    Slider(value: Binding(
                                        get: { Double(store.prefs.voicePreDelay) },
                                        set: { newValue in
                                            var prefs = store.prefs
                                            prefs.voicePreDelay = Int(newValue)
                                            store.prefs = prefs
                                        }
                                    ), in: 0...10, step: 1)
                                    .tint(Color(hex: "f093fb"))
                                }
                            }
                            */

                            Toggle("Prepend Date Stamp", isOn: Binding(
                                get: { store.prefs.prependDateStamp },
                                set: { newValue in
                                    var prefs = store.prefs
                                    prefs.prependDateStamp = newValue
                                    store.prefs = prefs
                                }
                            ))
                            .tint(Color(hex: "667eea"))
                        }
                        .padding(20)
                        .background(
                            RoundedRectangle(cornerRadius: 20)
                                .fill(.white)
                                .shadow(color: .black.opacity(0.06), radius: 10, x: 0, y: 4)
                        )
                        .padding(.horizontal, 20)

                        // Queue Defaults
                        VStack(spacing: 16) {
                            Label("Queue Defaults", systemImage: "list.bullet.circle.fill")
                                .font(.headline)
                                .foregroundColor(.primary)
                                .frame(maxWidth: .infinity, alignment: .leading)

                            VStack(alignment: .leading, spacing: 8) {
                                HStack {
                                    Text("Default Lookback")
                                        .font(.subheadline)
                                        .fontWeight(.medium)
                                    Spacer()
                                    Text("\(store.prefs.defaultLookbackDays) days")
                                        .font(.subheadline)
                                        .foregroundColor(.secondary)
                                }
                                Slider(value: Binding(
                                    get: { Double(store.prefs.defaultLookbackDays) },
                                    set: { newValue in
                                        var prefs = store.prefs
                                        prefs.defaultLookbackDays = Int(newValue)
                                        store.prefs = prefs
                                    }
                                ), in: 1...90, step: 1)
                                .tint(Color(hex: "764ba2"))
                            }

                            VStack(alignment: .leading, spacing: 8) {
                                HStack {
                                    Text("Max Characters")
                                        .font(.subheadline)
                                        .fontWeight(.medium)
                                    Spacer()
                                    Text("\(store.prefs.maxChars ?? 600)")
                                        .font(.subheadline)
                                        .foregroundColor(.secondary)
                                }
                                Slider(value: Binding(
                                    get: { Double(store.prefs.maxChars ?? 600) },
                                    set: { newValue in
                                        var prefs = store.prefs
                                        prefs.maxChars = Int(newValue)
                                        store.prefs = prefs
                                    }
                                ), in: 50...1000, step: 50)
                                .tint(Color(hex: "764ba2"))
                            }

                            Toggle("Exclude Sensitive by Default", isOn: Binding(
                                get: { store.prefs.excludeSensitiveInPlayback },
                                set: { newValue in
                                    var prefs = store.prefs
                                    prefs.excludeSensitiveInPlayback = newValue
                                    store.prefs = prefs
                                }
                            ))
                            .tint(Color(hex: "f093fb"))
                        }
                        .padding(20)
                        .background(
                            RoundedRectangle(cornerRadius: 20)
                                .fill(.white)
                                .shadow(color: .black.opacity(0.06), radius: 10, x: 0, y: 4)
                        )
                        .padding(.horizontal, 20)

                        // Tag Library
                        VStack(spacing: 16) {
                            Label("Tag Library", systemImage: "tag.fill")
                                .font(.headline)
                                .foregroundColor(.primary)
                                .frame(maxWidth: .infinity, alignment: .leading)

                            FlowLayout(spacing: 8) {
                                ForEach(store.prefs.tagLibrary, id: \.self) { tag in
                                    HStack(spacing: 4) {
                                        Text(tag)
                                            .font(.subheadline)
                                            .fontWeight(.medium)
                                    }
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 8)
                                    .background(
                                        RoundedRectangle(cornerRadius: 12)
                                            .fill(tagColor(for: tag))
                                    )
                                    .foregroundColor(.white)
                                }
                            }
                        }
                        .padding(20)
                        .background(
                            RoundedRectangle(cornerRadius: 20)
                                .fill(.white)
                                .shadow(color: .black.opacity(0.06), radius: 10, x: 0, y: 4)
                        )
                        .padding(.horizontal, 20)

                        // Statistics
                        VStack(spacing: 16) {
                            Label("Statistics", systemImage: "chart.bar.fill")
                                .font(.headline)
                                .foregroundColor(.primary)
                                .frame(maxWidth: .infinity, alignment: .leading)

                            HStack(spacing: 16) {
                                StatCard(
                                    title: "Total Notes",
                                    value: "\(store.notes.count)",
                                    color: Color(hex: "667eea")
                                )

                                StatCard(
                                    title: "Active",
                                    value: "\(store.notes.filter { $0.status == .active }.count)",
                                    color: Color(hex: "4facfe")
                                )

                                StatCard(
                                    title: "Sessions",
                                    value: "\(store.sessions.count)",
                                    color: Color(hex: "f093fb")
                                )
                            }
                        }
                        .padding(20)
                        .background(
                            RoundedRectangle(cornerRadius: 20)
                                .fill(.white)
                                .shadow(color: .black.opacity(0.06), radius: 10, x: 0, y: 4)
                        )
                        .padding(.horizontal, 20)

                        // Data Management
                        VStack(spacing: 12) {
                            Label("Data", systemImage: "externaldrive.fill")
                                .font(.headline)
                                .foregroundColor(.primary)
                                .frame(maxWidth: .infinity, alignment: .leading)

                            Button(action: exportData) {
                                HStack {
                                    Image(systemName: "square.and.arrow.up")
                                    Text("Export Data (JSON)")
                                        .fontWeight(.medium)
                                    Spacer()
                                }
                                .padding()
                                .background(
                                    RoundedRectangle(cornerRadius: 12)
                                        .fill(Color(hex: "4facfe").opacity(0.1))
                                )
                                .foregroundColor(Color(hex: "4facfe"))
                            }

                            Button(action: { showingClearDataAlert = true }) {
                                HStack {
                                    Image(systemName: "trash")
                                    Text("Clear All Data")
                                        .fontWeight(.medium)
                                    Spacer()
                                }
                                .padding()
                                .background(
                                    RoundedRectangle(cornerRadius: 12)
                                        .fill(Color.red.opacity(0.1))
                                )
                                .foregroundColor(.red)
                            }
                        }
                        .padding(20)
                        .background(
                            RoundedRectangle(cornerRadius: 20)
                                .fill(.white)
                                .shadow(color: .black.opacity(0.06), radius: 10, x: 0, y: 4)
                        )
                        .padding(.horizontal, 20)

                        // About
                        VStack(alignment: .leading, spacing: 12) {
                            Label("About", systemImage: "info.circle.fill")
                                .font(.headline)
                                .foregroundColor(.primary)

                            Text("Inner Monologue Player helps you capture and hear your own thinking. By listening to your thoughts read back in a calm voice, you can notice patterns and reduce cognitive fusion without judgment.")
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                                .fixedSize(horizontal: false, vertical: true)

                            Divider()

                            HStack {
                                Text("Version")
                                    .font(.subheadline)
                                    .foregroundColor(.secondary)
                                Spacer()
                                Text(appVersion)
                                    .font(.subheadline)
                                    .fontWeight(.medium)
                            }

                            HStack {
                                Text("Privacy")
                                    .font(.subheadline)
                                    .foregroundColor(.secondary)
                                Spacer()
                                Text("On-device only")
                                    .font(.subheadline)
                                    .fontWeight(.medium)
                                    .foregroundColor(Color(hex: "667eea"))
                            }

                            Divider()

                            // Privacy Policy
                            Button(action: {
                                if let url = URL(string: "https://docs.google.com/document/d/1M92dUSbnIITtFlVNyKbNqSj-vIB98us6BNy96K64Cfg/edit?usp=sharing") {
                                    openURL(url)
                                }
                            }) {
                                HStack {
                                    Text("Privacy Policy")
                                        .font(.subheadline)
                                        .foregroundColor(.primary)
                                    Spacer()
                                    Image(systemName: "arrow.up.right.square")
                                        .font(.subheadline)
                                        .foregroundColor(Color(hex: "667eea"))
                                }
                            }

                            // Terms of Service
                            Button(action: {
                                if let url = URL(string: "https://docs.google.com/document/d/1jVO9bp-eA90Elfv0IeYfGv8a94MG6DjKj2p5OuSkTdA/edit?usp=sharing") {
                                    openURL(url)
                                }
                            }) {
                                HStack {
                                    Text("Terms of Service")
                                        .font(.subheadline)
                                        .foregroundColor(.primary)
                                    Spacer()
                                    Image(systemName: "arrow.up.right.square")
                                        .font(.subheadline)
                                        .foregroundColor(Color(hex: "667eea"))
                                }
                            }
                        }
                        .padding(20)
                        .background(
                            RoundedRectangle(cornerRadius: 20)
                                .fill(.white)
                                .shadow(color: .black.opacity(0.06), radius: 10, x: 0, y: 4)
                        )
                        .padding(.horizontal, 20)
                    }
                    .padding(.bottom, 20)
                }
            }
            .navigationBarHidden(true)
            .alert("Clear All Data", isPresented: $showingClearDataAlert) {
                Button("Cancel", role: .cancel) { }
                Button("Clear", role: .destructive) {
                    store.notes = []
                    store.sessions = []
                }
            } message: {
                Text("This will permanently delete all your notes and sessions. This action cannot be undone.")
            }
            .alert("Export Complete", isPresented: $showingExportSheet) {
                Button("OK", role: .cancel) { }
            } message: {
                Text(exportMessage)
            }
            // MARK: - Premium Sheet (Commented Out)
            /*
            .fullScreenCover(isPresented: $showingPremiumSheet) {
                PremiumView()
            }
            */
        }
    }

    private func exportData() {
        // Create JSON export
        let encoder = JSONEncoder()
        encoder.outputFormatting = .prettyPrinted

        do {
            let notesData = try encoder.encode(store.notes)
            let sessionsData = try encoder.encode(store.sessions)

            // Save to documents directory
            let documentsURL = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]

            let notesURL = documentsURL.appendingPathComponent("notes_export.json")
            let sessionsURL = documentsURL.appendingPathComponent("sessions_export.json")

            try notesData.write(to: notesURL)
            try sessionsData.write(to: sessionsURL)

            exportMessage = "Data exported to:\n\(notesURL.path)\n\(sessionsURL.path)"
            showingExportSheet = true
        } catch {
            exportMessage = "Export failed: \(error.localizedDescription)"
            showingExportSheet = true
        }
    }

    private func tagColor(for tag: String) -> Color {
        switch tag {
        case "work": return Color(hex: "667eea")
        case "worry": return Color(hex: "f093fb")
        case "idea": return Color(hex: "4facfe")
        case "gratitude": return Color(hex: "ffeaa7")
        case "plan": return Color(hex: "74b9ff")
        case "random": return Color(hex: "a29bfe")
        default: return Color(hex: "dfe6e9")
        }
    }
}

// MARK: - Stat Card
struct StatCard: View {
    let title: String
    let value: String
    let color: Color

    var body: some View {
        VStack(spacing: 8) {
            Text(value)
                .font(.title2)
                .fontWeight(.bold)
                .foregroundColor(color)
                .monospacedDigit()

            Text(title)
                .font(.caption)
                .fontWeight(.medium)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 16)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(color.opacity(0.1))
        )
    }
}

// MARK: - Theme Preview Card (Commented Out - Premium Feature)
/*
struct ThemePreviewCard: View {
    let theme: AppTheme
    let isSelected: Bool
    let onSelect: () -> Void

    var body: some View {
        Button(action: onSelect) {
            VStack(spacing: 8) {
                // Theme preview
                ZStack {
                    if theme == .custom {
                        LinearGradient(
                            colors: [Color(hex: "f5f7fa"), Color(hex: "e8ecf3")],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    } else {
                        LinearGradient(
                            colors: theme.backgroundGradient.map { Color(hex: $0) },
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    }

                    if isSelected {
                        Image(systemName: "checkmark.circle.fill")
                            .font(.title)
                            .foregroundColor(.white)
                            .shadow(radius: 5)
                    }
                }
                .frame(width: 100, height: 100)
                .cornerRadius(16)
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(isSelected ? Color.white : Color.clear, lineWidth: 3)
                )

                Text(theme.rawValue)
                    .font(.caption)
                    .fontWeight(isSelected ? .bold : .medium)
                    .foregroundColor(.primary)
            }
        }
        .buttonStyle(PlainButtonStyle())
    }
}
*/

#Preview {
    SettingsView()
        .environmentObject(IMStore())
}
