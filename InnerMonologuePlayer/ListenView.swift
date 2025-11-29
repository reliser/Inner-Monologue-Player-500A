//
//  ListenView.swift
//  InnerMonologuePlayer
//
//  Created by Claude on 10/11/25.
//

import SwiftUI
import AVFoundation

struct ListenView: View {
    @EnvironmentObject var store: IMStore
    @StateObject private var player = SpeechPlayer()

    @State private var lookbackDays: Int = 14
    @State private var selectedTags: Set<String> = []
    @State private var excludeSensitive: Bool = true
    @State private var minChars: Int = 0
    @State private var maxChars: Int = 600
    @State private var shuffle: Bool = false
    @State private var speechRate: Float = 0.45
    @State private var speechPitch: Float = 1.0
    @State private var prependDate: Bool = true
    @State private var gapSeconds: Int = 3

    @State private var queue: [UUID] = []
    @State private var currentIndex: Int = 0
    @State private var sessionStartTime: Date?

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
                                Image(systemName: "headphones.circle.fill")
                                    .font(.title)
                                    .foregroundStyle(
                                        LinearGradient(
                                            colors: [Color(hex: "667eea"), Color(hex: "764ba2")],
                                            startPoint: .topLeading,
                                            endPoint: .bottomTrailing
                                        )
                                    )

                                VStack(alignment: .leading) {
                                    Text("Listen")
                                        .font(.largeTitle)
                                        .fontWeight(.bold)

                                    Text("Hear your thoughts")
                                        .font(.subheadline)
                                        .foregroundColor(.secondary)
                                }

                                Spacer()
                            }
                        }
                        .padding(.horizontal, 20)
                        .padding(.top, 20)

                        // Queue builder
                        VStack(spacing: 16) {
                            Label("Queue Builder", systemImage: "list.bullet")
                                .font(.headline)
                                .foregroundColor(.primary)
                                .frame(maxWidth: .infinity, alignment: .leading)

                            // Lookback days
                            VStack(alignment: .leading, spacing: 8) {
                                HStack {
                                    Text("Lookback")
                                        .font(.subheadline)
                                        .fontWeight(.medium)
                                    Spacer()
                                    Text("\(lookbackDays) days")
                                        .font(.subheadline)
                                        .foregroundColor(.secondary)
                                }
                                Slider(value: Binding(
                                    get: { Double(lookbackDays) },
                                    set: { lookbackDays = Int($0) }
                                ), in: 1...90, step: 1)
                                .tint(Color(hex: "667eea"))
                            }

                            Divider()

                            // Tags filter
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Include Tags")
                                    .font(.subheadline)
                                    .fontWeight(.medium)

                                TagSelectionView(
                                    availableTags: store.prefs.tagLibrary,
                                    selectedTags: $selectedTags
                                )
                            }

                            Divider()

                            // Length filter
                            VStack(alignment: .leading, spacing: 8) {
                                HStack {
                                    Text("Max Length")
                                        .font(.subheadline)
                                        .fontWeight(.medium)
                                    Spacer()
                                    Text("\(maxChars) chars")
                                        .font(.subheadline)
                                        .foregroundColor(.secondary)
                                }
                                Slider(value: Binding(
                                    get: { Double(maxChars) },
                                    set: { maxChars = Int($0) }
                                ), in: 50...1000, step: 50)
                                .tint(Color(hex: "667eea"))
                            }

                            Divider()

                            // Options
                            Toggle("Exclude sensitive", isOn: $excludeSensitive)
                                .tint(Color(hex: "f093fb"))

                            Toggle("Shuffle queue", isOn: $shuffle)
                                .tint(Color(hex: "4facfe"))

                            // Build button
                            Button(action: buildQueue) {
                                HStack {
                                    Image(systemName: "list.bullet.circle.fill")
                                    Text("Build Queue")
                                        .fontWeight(.semibold)
                                }
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 12)
                                .background(
                                    LinearGradient(
                                        colors: [Color(hex: "667eea"), Color(hex: "764ba2")],
                                        startPoint: .leading,
                                        endPoint: .trailing
                                    )
                                )
                                .foregroundColor(.white)
                                .cornerRadius(12)
                            }
                        }
                        .padding(20)
                        .background(
                            RoundedRectangle(cornerRadius: 20)
                                .fill(.white)
                                .shadow(color: .black.opacity(0.06), radius: 10, x: 0, y: 4)
                        )
                        .padding(.horizontal, 20)

                        // Voice settings
                        VStack(spacing: 16) {
                            Label("Voice Settings", systemImage: "waveform")
                                .font(.headline)
                                .foregroundColor(.primary)
                                .frame(maxWidth: .infinity, alignment: .leading)

                            VStack(alignment: .leading, spacing: 8) {
                                HStack {
                                    Text("Speech Rate")
                                        .font(.subheadline)
                                        .fontWeight(.medium)
                                    Spacer()
                                    Text(String(format: "%.2f", speechRate))
                                        .font(.subheadline)
                                        .foregroundColor(.secondary)
                                        .monospacedDigit()
                                }
                                Slider(value: $speechRate, in: 0.2...1.0, step: 0.05)
                                    .tint(Color(hex: "764ba2"))
                            }

                            VStack(alignment: .leading, spacing: 8) {
                                HStack {
                                    Text("Speech Pitch")
                                        .font(.subheadline)
                                        .fontWeight(.medium)
                                    Spacer()
                                    Text(String(format: "%.2f", speechPitch))
                                        .font(.subheadline)
                                        .foregroundColor(.secondary)
                                        .monospacedDigit()
                                }
                                Slider(value: $speechPitch, in: 0.5...2.0, step: 0.1)
                                    .tint(Color(hex: "764ba2"))
                            }

                            VStack(alignment: .leading, spacing: 8) {
                                HStack {
                                    Text("Gap Between Notes")
                                        .font(.subheadline)
                                        .fontWeight(.medium)
                                    Spacer()
                                    Text("\(gapSeconds)s")
                                        .font(.subheadline)
                                        .foregroundColor(.secondary)
                                }
                                Slider(value: Binding(
                                    get: { Double(gapSeconds) },
                                    set: { gapSeconds = Int($0) }
                                ), in: 1...10, step: 1)
                                .tint(Color(hex: "764ba2"))
                            }

                            Toggle("Prepend date", isOn: $prependDate)
                                .tint(Color(hex: "764ba2"))
                        }
                        .padding(20)
                        .background(
                            RoundedRectangle(cornerRadius: 20)
                                .fill(.white)
                                .shadow(color: .black.opacity(0.06), radius: 10, x: 0, y: 4)
                        )
                        .padding(.horizontal, 20)

                        // Playback controls
                        if !queue.isEmpty {
                            VStack(spacing: 16) {
                                // Progress
                                VStack(spacing: 8) {
                                    HStack {
                                        Text("Queue Progress")
                                            .font(.subheadline)
                                            .fontWeight(.medium)
                                            .foregroundColor(.secondary)
                                        Spacer()
                                        Text("\(currentIndex + 1) / \(queue.count)")
                                            .font(.headline)
                                            .fontWeight(.bold)
                                            .monospacedDigit()
                                            .foregroundStyle(
                                                LinearGradient(
                                                    colors: [Color(hex: "667eea"), Color(hex: "764ba2")],
                                                    startPoint: .leading,
                                                    endPoint: .trailing
                                                )
                                            )
                                    }

                                    ProgressView(value: Double(currentIndex + 1), total: Double(queue.count))
                                        .tint(Color(hex: "667eea"))
                                }

                                // Current note preview
                                if let currentNote = currentNote {
                                    VStack(alignment: .leading, spacing: 8) {
                                        HStack {
                                            Text("Now Playing")
                                                .font(.caption)
                                                .fontWeight(.semibold)
                                                .foregroundColor(.secondary)
                                            Spacer()
                                            Text(currentNote.date, style: .date)
                                                .font(.caption2)
                                                .foregroundColor(.secondary)
                                        }

                                        Text(currentNote.text)
                                            .font(.body)
                                            .foregroundColor(.primary)
                                            .lineLimit(3)
                                            .padding(12)
                                            .background(
                                                RoundedRectangle(cornerRadius: 12)
                                                    .fill(Color(hex: "f5f7fa"))
                                            )
                                    }
                                }

                                // Control buttons
                                HStack(spacing: 16) {
                                    Button(action: previousNote) {
                                        Image(systemName: "backward.fill")
                                            .font(.title2)
                                            .foregroundColor(.white)
                                            .frame(width: 50, height: 50)
                                            .background(
                                                Circle()
                                                    .fill(Color(hex: "764ba2"))
                                            )
                                    }
                                    .disabled(currentIndex == 0)
                                    .opacity(currentIndex == 0 ? 0.5 : 1.0)

                                    Button(action: togglePlayPause) {
                                        Image(systemName: player.isPlaying ? "pause.fill" : "play.fill")
                                            .font(.title)
                                            .foregroundColor(.white)
                                            .frame(width: 70, height: 70)
                                            .background(
                                                Circle()
                                                    .fill(
                                                        LinearGradient(
                                                            colors: [Color(hex: "667eea"), Color(hex: "764ba2")],
                                                            startPoint: .topLeading,
                                                            endPoint: .bottomTrailing
                                                        )
                                                    )
                                                    .shadow(color: Color(hex: "667eea").opacity(0.4), radius: 15, x: 0, y: 8)
                                            )
                                    }

                                    Button(action: nextNote) {
                                        Image(systemName: "forward.fill")
                                            .font(.title2)
                                            .foregroundColor(.white)
                                            .frame(width: 50, height: 50)
                                            .background(
                                                Circle()
                                                    .fill(Color(hex: "764ba2"))
                                            )
                                    }
                                    .disabled(currentIndex >= queue.count - 1)
                                    .opacity(currentIndex >= queue.count - 1 ? 0.5 : 1.0)
                                }

                                Button(action: stopPlayback) {
                                    Text("Stop & Save Session")
                                        .fontWeight(.semibold)
                                        .foregroundColor(Color(hex: "f093fb"))
                                        .frame(maxWidth: .infinity)
                                        .padding(.vertical, 12)
                                        .background(
                                            RoundedRectangle(cornerRadius: 12)
                                                .stroke(Color(hex: "f093fb"), lineWidth: 2)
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
                        } else {
                            // Empty state
                            VStack(spacing: 16) {
                                Image(systemName: "music.note.list")
                                    .font(.system(size: 48))
                                    .foregroundStyle(
                                        LinearGradient(
                                            colors: [Color(hex: "667eea"), Color(hex: "764ba2")],
                                            startPoint: .topLeading,
                                            endPoint: .bottomTrailing
                                        )
                                    )

                                Text("No queue built yet")
                                    .font(.headline)
                                    .foregroundColor(.primary)

                                Text("Build a queue from the last two weeks and press Play")
                                    .font(.subheadline)
                                    .foregroundColor(.secondary)
                                    .multilineTextAlignment(.center)
                            }
                            .padding(40)
                            .frame(maxWidth: .infinity)
                            .background(
                                RoundedRectangle(cornerRadius: 20)
                                    .fill(.white)
                                    .shadow(color: .black.opacity(0.05), radius: 10, x: 0, y: 5)
                            )
                            .padding(.horizontal, 20)
                        }
                    }
                    .padding(.bottom, 20)
                }
            }
            .navigationBarHidden(true)
            .onAppear {
                loadPreferences()
            }
        }
    }

    private var currentNote: IMNote? {
        guard currentIndex < queue.count else { return nil }
        let noteId = queue[currentIndex]
        return store.notes.first { $0.id == noteId }
    }

    private func loadPreferences() {
        lookbackDays = store.prefs.defaultLookbackDays
        excludeSensitive = store.prefs.excludeSensitiveInPlayback
        maxChars = store.prefs.maxChars ?? 600
        speechRate = store.prefs.speechRate
        speechPitch = store.prefs.speechPitch
        prependDate = store.prefs.prependDateStamp
        gapSeconds = store.prefs.gapBetweenNotesSec
    }

    private func buildQueue() {
        queue = store.buildQueue(
            lookbackDays: lookbackDays,
            includeTags: selectedTags,
            excludeSensitive: excludeSensitive,
            minChars: minChars,
            maxChars: maxChars,
            shuffle: shuffle
        )
        currentIndex = 0
        sessionStartTime = nil

        // Haptic feedback
        let generator = UIImpactFeedbackGenerator(style: .medium)
        generator.impactOccurred()
    }

    private func togglePlayPause() {
        if player.isPlaying {
            player.pause()
        } else {
            if sessionStartTime == nil {
                sessionStartTime = Date()
            }
            playCurrentNote()
        }
    }

    private func playCurrentNote() {
        guard let note = currentNote else { return }

        var text = note.text
        if prependDate {
            let formatter = DateFormatter()
            formatter.dateFormat = "MMMM d"
            let dateString = formatter.string(from: note.date)
            text = "\(dateString): \(text)"
        }

        player.speak(text: text, rate: speechRate, pitch: speechPitch) {
            // After finishing, wait gap then play next
            DispatchQueue.main.asyncAfter(deadline: .now() + Double(gapSeconds)) {
                nextNote()
            }
        }
    }

    private func nextNote() {
        player.stop()
        if currentIndex < queue.count - 1 {
            currentIndex += 1
            playCurrentNote()
        } else {
            // Queue finished
            stopPlayback()
        }
    }

    private func previousNote() {
        player.stop()
        if currentIndex > 0 {
            currentIndex -= 1
            if player.isPlaying {
                playCurrentNote()
            }
        }
    }

    private func stopPlayback() {
        player.stop()

        // Save session
        if let startTime = sessionStartTime {
            let session = IMPlaybackSession(
                startedAt: startTime,
                endedAt: Date(),
                noteIDs: queue,
                secondsListened: Int(Date().timeIntervalSince(startTime)),
                skippedCount: 0,
                completedCount: currentIndex + 1
            )
            store.logSession(session)
        }

        // Reset
        queue = []
        currentIndex = 0
        sessionStartTime = nil
    }
}

// MARK: - Speech Player
class SpeechPlayer: NSObject, ObservableObject, AVSpeechSynthesizerDelegate {
    @Published var isPlaying: Bool = false

    private let synthesizer = AVSpeechSynthesizer()
    private var completion: (() -> Void)?

    override init() {
        super.init()
        synthesizer.delegate = self
    }

    func speak(text: String, rate: Float, pitch: Float, completion: @escaping () -> Void) {
        self.completion = completion

        let utterance = AVSpeechUtterance(string: text)
        utterance.rate = rate
        utterance.pitchMultiplier = pitch
        utterance.voice = AVSpeechSynthesisVoice(language: "en-US")

        isPlaying = true
        synthesizer.speak(utterance)
    }

    func pause() {
        synthesizer.pauseSpeaking(at: .word)
        isPlaying = false
    }

    func resume() {
        synthesizer.continueSpeaking()
        isPlaying = true
    }

    func stop() {
        synthesizer.stopSpeaking(at: .immediate)
        isPlaying = false
    }

    // MARK: - AVSpeechSynthesizerDelegate
    func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didFinish utterance: AVSpeechUtterance) {
        isPlaying = false
        completion?()
        completion = nil
    }
}

#Preview {
    ListenView()
        .environmentObject(IMStore())
}
