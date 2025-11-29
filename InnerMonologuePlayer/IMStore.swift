//
//  IMStore.swift
//  InnerMonologuePlayer
//
//  Created by Claude on 10/11/25.
//

import Foundation
import SwiftUI

@MainActor
final class IMStore: ObservableObject {
    @Published var notes: [IMNote] = [] {
        didSet { Persistence.saveNotes(notes) }
    }
    @Published var sessions: [IMPlaybackSession] = [] {
        didSet { Persistence.saveSessions(sessions) }
    }
    @Published var prefs: IMPreferences = Persistence.loadPrefs() {
        didSet { Persistence.savePrefs(prefs) }
    }

    init() {
        self.notes = Persistence.loadNotes()
        self.sessions = Persistence.loadSessions()
        self.prefs = Persistence.loadPrefs()

        #if DEBUG
        // Add sample data if empty in Debug mode
        if notes.isEmpty {
            addSampleData()
        }
        #endif
    }

    #if DEBUG
    private func addSampleData() {
        let sampleNotes = [
            IMNote(
                date: Date().addingTimeInterval(-3600 * 2), // 2 hours ago
                text: "Need to finish the presentation for tomorrow's meeting. Feeling a bit anxious about it but I think I have all the material ready.",
                tags: ["work", "worry"],
                isSensitive: false
            ),
            IMNote(
                date: Date().addingTimeInterval(-3600 * 5), // 5 hours ago
                text: "Had a great conversation with Sarah today. She gave me an interesting idea about restructuring the project workflow.",
                tags: ["work", "idea"],
                isSensitive: false
            ),
            IMNote(
                date: Date().addingTimeInterval(-3600 * 24), // Yesterday
                text: "Really grateful for the support from the team today. Everyone stepped up when we needed it most.",
                tags: ["gratitude", "work"],
                isSensitive: false
            ),
            IMNote(
                date: Date().addingTimeInterval(-3600 * 24 - 1800), // Yesterday
                text: "Personal note: Need to remember to call mom this weekend. She mentioned wanting to talk about the family reunion.",
                tags: ["plan", "random"],
                isSensitive: true
            ),
            IMNote(
                date: Date().addingTimeInterval(-3600 * 24 * 2), // 2 days ago
                text: "Worried about the deadline next week. Maybe I'm overthinking this, but it feels like there's not enough time.",
                tags: ["worry", "work"],
                isSensitive: false
            ),
            IMNote(
                date: Date().addingTimeInterval(-3600 * 24 * 3), // 3 days ago
                text: "Quick idea: What if we automated the reporting process? Could save hours each week.",
                tags: ["idea", "work"],
                isSensitive: false
            ),
            IMNote(
                date: Date().addingTimeInterval(-3600 * 24 * 4), // 4 days ago
                text: "Today was surprisingly productive. Finished three tasks I'd been putting off for weeks. Feel accomplished!",
                tags: ["gratitude"],
                isSensitive: false
            ),
            IMNote(
                date: Date().addingTimeInterval(-3600 * 24 * 5), // 5 days ago
                text: "Random thought: Why do we always schedule meetings at the times when creativity is at its peak? Need to propose a change to the team schedule.",
                tags: ["random", "work", "idea"],
                isSensitive: false
            ),
            IMNote(
                date: Date().addingTimeInterval(-3600 * 24 * 7), // 1 week ago
                text: "Need to plan weekend activities. Maybe hiking or visiting that new cafe downtown.",
                tags: ["plan", "random"],
                isSensitive: false
            ),
            IMNote(
                date: Date().addingTimeInterval(-3600 * 24 * 10), // 10 days ago
                text: "Feeling anxious about the upcoming changes at work. Change is hard but maybe it's for the best.",
                tags: ["worry", "work"],
                isSensitive: false
            ),
            IMNote(
                date: Date().addingTimeInterval(-3600 * 24 * 12), // 12 days ago
                text: "Grateful for quiet mornings like this. Coffee, sunrise, and no rush. These moments matter.",
                tags: ["gratitude"],
                isSensitive: false
            ),
            IMNote(
                date: Date().addingTimeInterval(-3600 * 24 * 14), // 2 weeks ago
                text: "Started reading that book everyone recommended. Already have three ideas for how to apply the concepts to our project.",
                tags: ["idea", "random"],
                isSensitive: false
            ),
            IMNote(
                date: Date().addingTimeInterval(-3600 * 24 * 20), // 20 days ago
                text: "Private reflection: Still processing what happened last month. Taking it one day at a time.",
                tags: ["random"],
                isSensitive: true,
                status: .archived
            ),
            IMNote(
                date: Date().addingTimeInterval(-3600 * 24 * 25), // 25 days ago
                text: "Team lunch was fun today. Building connections outside of work stuff is really important.",
                tags: ["gratitude", "work"],
                isSensitive: false,
                status: .archived
            ),
            IMNote(
                date: Date().addingTimeInterval(-3600 * 24 * 30), // 30 days ago
                text: "Big idea: What if we created a mentorship program? Would help new team members and give seniors a chance to develop leadership skills.",
                tags: ["idea", "work", "plan"],
                isSensitive: false,
                status: .archived
            )
        ]

        notes = sampleNotes

        // Add sample session
        let sampleSession = IMPlaybackSession(
            startedAt: Date().addingTimeInterval(-3600 * 48),
            endedAt: Date().addingTimeInterval(-3600 * 48 + 600),
            noteIDs: Array(sampleNotes.prefix(5).map { $0.id }),
            secondsListened: 600,
            skippedCount: 1,
            completedCount: 4
        )
        sessions = [sampleSession]
    }
    #endif

    // MARK: - Note Operations
    func add(_ note: IMNote) {
        notes.insert(note, at: 0)
    }

    func update(_ note: IMNote) {
        if let index = notes.firstIndex(where: { $0.id == note.id }) {
            var updatedNote = note
            updatedNote.updatedAt = Date()
            notes[index] = updatedNote
        }
    }

    func delete(_ id: UUID) {
        notes.removeAll { $0.id == id }
    }

    // MARK: - Queue Building
    func buildQueue(
        lookbackDays: Int,
        includeTags: Set<String>,
        excludeSensitive: Bool,
        minChars: Int,
        maxChars: Int?,
        shuffle: Bool
    ) -> [UUID] {
        let since = Calendar.current.date(byAdding: .day, value: -lookbackDays, to: Date()) ?? .distantPast
        var eligible = notes.filter { note in
            note.status == .active &&
            note.date >= since &&
            (includeTags.isEmpty || !Set(note.tags).isDisjoint(with: includeTags)) &&
            note.text.count >= minChars &&
            (maxChars == nil || note.text.count <= maxChars!)
        }
        if excludeSensitive {
            eligible.removeAll { $0.isSensitive }
        }
        var ids = eligible.map { $0.id }
        if shuffle {
            ids.shuffle()
        }
        return ids
    }

    func logSession(_ session: IMPlaybackSession) {
        sessions.insert(session, at: 0)
    }
}

// MARK: - Persistence
enum Persistence {
    static let notesURL = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        .appendingPathComponent("notes.json")
    static let sessionsURL = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        .appendingPathComponent("sessions.json")
    static let prefsURL = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        .appendingPathComponent("prefs.json")

    static func loadNotes() -> [IMNote] {
        guard let data = try? Data(contentsOf: notesURL),
              let notes = try? JSONDecoder().decode([IMNote].self, from: data) else {
            return []
        }
        return notes
    }

    static func saveNotes(_ notes: [IMNote]) {
        if let data = try? JSONEncoder().encode(notes) {
            try? data.write(to: notesURL)
        }
    }

    static func loadSessions() -> [IMPlaybackSession] {
        guard let data = try? Data(contentsOf: sessionsURL),
              let sessions = try? JSONDecoder().decode([IMPlaybackSession].self, from: data) else {
            return []
        }
        return sessions
    }

    static func saveSessions(_ sessions: [IMPlaybackSession]) {
        if let data = try? JSONEncoder().encode(sessions) {
            try? data.write(to: sessionsURL)
        }
    }

    static func loadPrefs() -> IMPreferences {
        guard let data = try? Data(contentsOf: prefsURL),
              let prefs = try? JSONDecoder().decode(IMPreferences.self, from: data) else {
            return IMPreferences()
        }
        return prefs
    }

    static func savePrefs(_ prefs: IMPreferences) {
        if let data = try? JSONEncoder().encode(prefs) {
            try? data.write(to: prefsURL)
        }
    }
}
