//
//  LibraryView.swift
//  InnerMonologuePlayer
//
//  Created by Claude on 10/11/25.
//

import SwiftUI

struct LibraryView: View {
    @EnvironmentObject var store: IMStore
    @State private var searchText: String = ""
    @State private var selectedStatus: NoteStatus = .active
    @State private var selectedTagFilter: Set<String> = []
    @State private var dateRange: DateRangeFilter = .sevenDays
    @State private var showingFilterSheet: Bool = false
    @State private var editingNote: IMNote? = nil
    @State private var showingEditSheet: Bool = false

    enum DateRangeFilter: String, CaseIterable {
        case sevenDays = "7 days"
        case thirtyDays = "30 days"
        case ninetyDays = "90 days"
        case all = "All time"

        var days: Int? {
            switch self {
            case .sevenDays: return 7
            case .thirtyDays: return 30
            case .ninetyDays: return 90
            case .all: return nil
            }
        }
    }

    var body: some View {
        NavigationView {
            ZStack {
                // Background
                LinearGradient(
                    colors: [
                        Color(hex: "f5f7fa"),
                        Color(hex: "e8ecf3")
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()

                VStack(spacing: 0) {
                    // Header
                    VStack(spacing: 16) {
                        HStack {
                            VStack(alignment: .leading, spacing: 4) {
                                Text("Library")
                                    .font(.largeTitle)
                                    .fontWeight(.bold)

                                Text("\(filteredNotes.count) thoughts")
                                    .font(.subheadline)
                                    .foregroundColor(.secondary)
                            }

                            Spacer()

                            Button(action: { showingFilterSheet = true }) {
                                ZStack {
                                    Circle()
                                        .fill(Color.white)
                                        .frame(width: 44, height: 44)
                                        .shadow(color: .black.opacity(0.1), radius: 8, x: 0, y: 4)

                                    Image(systemName: "line.3.horizontal.decrease.circle.fill")
                                        .font(.title3)
                                        .foregroundStyle(
                                            LinearGradient(
                                                colors: [Color(hex: "667eea"), Color(hex: "764ba2")],
                                                startPoint: .topLeading,
                                                endPoint: .bottomTrailing
                                            )
                                        )
                                }
                            }
                        }

                        // Search bar
                        HStack {
                            Image(systemName: "magnifyingglass")
                                .foregroundColor(.gray)
                            TextField("Search thoughts...", text: $searchText)
                        }
                        .padding(12)
                        .background(
                            RoundedRectangle(cornerRadius: 12)
                                .fill(Color.white)
                                .shadow(color: .black.opacity(0.05), radius: 8, x: 0, y: 4)
                        )

                        // Status filter
                        Picker("Status", selection: $selectedStatus) {
                            ForEach(NoteStatus.allCases) { status in
                                Text(status.rawValue.capitalized)
                                    .tag(status)
                            }
                        }
                        .pickerStyle(.segmented)
                    }
                    .padding(20)
                    .background(Color.clear)

                    // Notes list
                    if filteredNotes.isEmpty {
                        emptyState
                    } else {
                        ScrollView {
                            LazyVStack(spacing: 12) {
                                ForEach(groupedNotes.keys.sorted(by: >), id: \.self) { date in
                                    Section {
                                        ForEach(groupedNotes[date] ?? []) { note in
                                            LibraryNoteRow(note: note) {
                                                editingNote = note
                                                showingEditSheet = true
                                            }
                                            .environmentObject(store)
                                        }
                                    } header: {
                                        HStack {
                                            Text(dateHeaderText(for: date))
                                                .font(.headline)
                                                .fontWeight(.semibold)
                                                .foregroundColor(.primary)

                                            Spacer()

                                            Text("\(groupedNotes[date]?.count ?? 0)")
                                                .font(.subheadline)
                                                .fontWeight(.semibold)
                                                .foregroundColor(.white)
                                                .padding(.horizontal, 8)
                                                .padding(.vertical, 4)
                                                .background(
                                                    Capsule()
                                                        .fill(Color(hex: "667eea"))
                                                )
                                        }
                                        .padding(.horizontal, 20)
                                        .padding(.vertical, 8)
                                    }
                                }
                            }
                            .padding(.top, 8)
                            .padding(.bottom, 20)
                        }
                    }
                }
            }
            .navigationBarHidden(true)
            .sheet(isPresented: $showingFilterSheet) {
                FilterSheet(
                    selectedTags: $selectedTagFilter,
                    dateRange: $dateRange,
                    availableTags: store.prefs.tagLibrary
                )
            }
            .sheet(item: $editingNote, content: { note in
                AddEditNoteSheet(note: note)
                    .environmentObject(store)
            })
        }
    }

    private var filteredNotes: [IMNote] {
        store.notes.filter { note in
            // Status filter
            guard note.status == selectedStatus else { return false }

            // Search filter
            if !searchText.isEmpty {
                let searchLower = searchText.lowercased()
                guard note.text.lowercased().contains(searchLower) ||
                      note.tags.contains(where: { $0.lowercased().contains(searchLower) }) else {
                    return false
                }
            }

            // Tag filter
            if !selectedTagFilter.isEmpty {
                guard !Set(note.tags).isDisjoint(with: selectedTagFilter) else { return false }
            }

            // Date range filter
            if let days = dateRange.days {
                let cutoffDate = Calendar.current.date(byAdding: .day, value: -days, to: Date()) ?? .distantPast
                guard note.date >= cutoffDate else { return false }
            }

            return true
        }
    }

    private var groupedNotes: [Date: [IMNote]] {
        Dictionary(grouping: filteredNotes) { note in
            Calendar.current.startOfDay(for: note.date)
        }
    }

    private func dateHeaderText(for date: Date) -> String {
        let calendar = Calendar.current
        if calendar.isDateInToday(date) {
            return "Today"
        } else if calendar.isDateInYesterday(date) {
            return "Yesterday"
        } else {
            let formatter = DateFormatter()
            formatter.dateFormat = "MMMM d, yyyy"
            return formatter.string(from: date)
        }
    }

    private var emptyState: some View {
        VStack(spacing: 20) {
            Image(systemName: "tray.fill")
                .font(.system(size: 60))
                .foregroundStyle(
                    LinearGradient(
                        colors: [Color(hex: "667eea"), Color(hex: "764ba2")],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )

            Text("No thoughts found")
                .font(.title2)
                .fontWeight(.semibold)

            Text("Try adjusting your filters or search terms")
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
        }
        .padding(40)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

// MARK: - Library Note Row
struct LibraryNoteRow: View {
    let note: IMNote
    let onEdit: () -> Void
    @EnvironmentObject var store: IMStore
    @State private var showingDeleteAlert: Bool = false

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 8) {
                    HStack(spacing: 8) {
                        Text(note.date, style: .time)
                            .font(.caption)
                            .fontWeight(.semibold)
                            .foregroundColor(Color(hex: "667eea"))
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(
                                RoundedRectangle(cornerRadius: 6)
                                    .fill(Color(hex: "667eea").opacity(0.1))
                            )

                        if note.isSensitive {
                            HStack(spacing: 4) {
                                Image(systemName: "lock.fill")
                                    .font(.caption2)
                                Text("Sensitive")
                                    .font(.caption2)
                                    .fontWeight(.medium)
                            }
                            .foregroundColor(.white)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 4)
                            .background(
                                RoundedRectangle(cornerRadius: 6)
                                    .fill(Color(hex: "f093fb"))
                            )
                        }

                        Spacer()

                        Text("\(note.text.count) chars")
                            .font(.caption2)
                            .foregroundColor(.secondary)
                    }

                    Text(note.text)
                        .font(.body)
                        .foregroundColor(.primary)
                        .lineLimit(3)
                        .fixedSize(horizontal: false, vertical: true)

                    if !note.tags.isEmpty {
                        FlowLayout(spacing: 6) {
                            ForEach(note.tags, id: \.self) { tag in
                                Text(tag)
                                    .font(.caption2)
                                    .fontWeight(.medium)
                                    .foregroundColor(.white)
                                    .padding(.horizontal, 8)
                                    .padding(.vertical, 4)
                                    .background(
                                        RoundedRectangle(cornerRadius: 6)
                                            .fill(tagColor(for: tag))
                                    )
                            }
                        }
                    }
                }
            }

            // Actions
            HStack(spacing: 12) {
                Button(action: onEdit) {
                    Label("Edit", systemImage: "pencil")
                        .font(.caption)
                        .fontWeight(.medium)
                        .foregroundColor(Color(hex: "667eea"))
                }

                Button(action: {
                    var updatedNote = note
                    updatedNote.status = note.status == .active ? .archived : .active
                    store.update(updatedNote)
                }) {
                    Label(
                        note.status == .active ? "Archive" : "Unarchive",
                        systemImage: note.status == .active ? "archivebox" : "arrow.up.bin"
                    )
                    .font(.caption)
                    .fontWeight(.medium)
                    .foregroundColor(Color(hex: "764ba2"))
                }

                Spacer()

                Button(action: { showingDeleteAlert = true }) {
                    Image(systemName: "trash")
                        .font(.caption)
                        .foregroundColor(Color(hex: "f093fb"))
                }
            }
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(.white)
                .shadow(color: .black.opacity(0.06), radius: 10, x: 0, y: 4)
        )
        .padding(.horizontal, 20)
        .alert("Delete Thought", isPresented: $showingDeleteAlert) {
            Button("Cancel", role: .cancel) { }
            Button("Delete", role: .destructive) {
                store.delete(note.id)
            }
        } message: {
            Text("Are you sure you want to delete this thought? This action cannot be undone.")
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

// MARK: - Filter Sheet
struct FilterSheet: View {
    @Binding var selectedTags: Set<String>
    @Binding var dateRange: LibraryView.DateRangeFilter
    let availableTags: [String]
    @Environment(\.dismiss) var dismiss

    var body: some View {
        NavigationView {
            ZStack {
                Color(hex: "f5f7fa").ignoresSafeArea()

                ScrollView {
                    VStack(alignment: .leading, spacing: 24) {
                        // Date range
                        VStack(alignment: .leading, spacing: 12) {
                            Label("Date Range", systemImage: "calendar")
                                .font(.headline)
                                .foregroundColor(.primary)

                            ForEach(LibraryView.DateRangeFilter.allCases, id: \.self) { range in
                                Button(action: { dateRange = range }) {
                                    HStack {
                                        Text(range.rawValue)
                                            .foregroundColor(.primary)
                                        Spacer()
                                        if dateRange == range {
                                            Image(systemName: "checkmark.circle.fill")
                                                .foregroundColor(Color(hex: "667eea"))
                                        }
                                    }
                                    .padding()
                                    .background(
                                        RoundedRectangle(cornerRadius: 12)
                                            .fill(.white)
                                    )
                                }
                            }
                        }

                        // Tags
                        VStack(alignment: .leading, spacing: 12) {
                            Label("Filter by Tags", systemImage: "tag.fill")
                                .font(.headline)
                                .foregroundColor(.primary)

                            FlowLayout(spacing: 8) {
                                ForEach(availableTags, id: \.self) { tag in
                                    TagChip(
                                        tag: tag,
                                        isSelected: selectedTags.contains(tag),
                                        onTap: {
                                            if selectedTags.contains(tag) {
                                                selectedTags.remove(tag)
                                            } else {
                                                selectedTags.insert(tag)
                                            }
                                        }
                                    )
                                }
                            }

                            if !selectedTags.isEmpty {
                                Button(action: { selectedTags.removeAll() }) {
                                    Text("Clear all tags")
                                        .font(.subheadline)
                                        .foregroundColor(Color(hex: "f093fb"))
                                }
                                .padding(.top, 8)
                            }
                        }
                    }
                    .padding(20)
                }
            }
            .navigationTitle("Filters")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
        }
    }
}

#Preview {
    LibraryView()
        .environmentObject(IMStore())
}
