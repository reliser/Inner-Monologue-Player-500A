//
//  Models.swift
//  InnerMonologuePlayer
//
//  Created by Claude on 10/11/25.
//

import Foundation

// MARK: - NoteStatus
enum NoteStatus: String, Codable, CaseIterable, Identifiable {
    case active
    case archived

    var id: String { rawValue }
}

// MARK: - IMNote
struct IMNote: Identifiable, Codable, Hashable {
    var id: UUID = UUID()
    var date: Date = Date()
    var text: String
    var tags: [String] = []
    var isSensitive: Bool = false
    var status: NoteStatus = .active
    var createdAt: Date = Date()
    var updatedAt: Date = Date()
}

// MARK: - IMPlaybackSession
struct IMPlaybackSession: Identifiable, Codable, Hashable {
    var id: UUID = UUID()
    var startedAt: Date = Date()
    var endedAt: Date? = nil
    var noteIDs: [UUID] = []
    var secondsListened: Int = 0
    var skippedCount: Int = 0
    var completedCount: Int = 0
}

// MARK: - IMPreferences
struct IMPreferences: Codable {
    // Voice
    var voiceIdentifier: String? = nil
    var speechRate: Float = 0.45
    var speechPitch: Float = 1.0
    var prependDateStamp: Bool = true
    var gapBetweenNotesSec: Int = 3

    // MARK: - Premium: Advanced Voice (Commented Out)
    // var voiceVolume: Float = 1.0 // Premium only
    // var voicePreDelay: Int = 2 // Premium only (delay before first note)

    // Queue builder defaults
    var excludeSensitiveInPlayback: Bool = true
    var defaultLookbackDays: Int = 14
    var minChars: Int = 0
    var maxChars: Int? = 600

    // Playback windows & reminders
    var allowedHours: [Int] = Array(7...22)
    var reminderTimes: [String] = ["09:00", "20:30"]

    // Theme
    var backgroundHex: String = "#FFFFFF"
    var accentBlueHex: String = "#2563EB"

    // MARK: - Premium: Theme Customization (Commented Out)
    // var selectedTheme: AppTheme = .classic // Premium only
    // var customBackgroundHex: String = "#F5F7FA" // Premium only
    // var customAccentHex: String = "#667eea" // Premium only

    // Library
    var tagLibrary: [String] = ["work", "worry", "idea", "gratitude", "plan", "random"]
}

// MARK: - App Theme (Premium Feature - Commented Out)
/*
enum AppTheme: String, Codable, CaseIterable {
    case classic = "Classic"
    case midnight = "Midnight"
    case sunset = "Sunset"
    case forest = "Forest"
    case ocean = "Ocean"
    case custom = "Custom"

    var backgroundGradient: [String] {
        switch self {
        case .classic:
            return ["#f5f7fa", "#e8ecf3"]
        case .midnight:
            return ["#0f0c29", "#302b63", "#24243e"]
        case .sunset:
            return ["#ff9a56", "#ff6a88", "#ffecd2"]
        case .forest:
            return ["#134e5e", "#71b280"]
        case .ocean:
            return ["#00467f", "#a5cc82"]
        case .custom:
            return ["#f5f7fa", "#e8ecf3"] // Will use custom colors
        }
    }

    var accentColor: String {
        switch self {
        case .classic:
            return "#667eea"
        case .midnight:
            return "#BB86FC"
        case .sunset:
            return "#ff6a88"
        case .forest:
            return "#71b280"
        case .ocean:
            return "#4facfe"
        case .custom:
            return "#667eea" // Will use custom color
        }
    }
}
*/
