//
//  AddEditNoteSheet.swift
//  InnerMonologuePlayer
//
//  Created by Claude on 10/11/25.
//

import SwiftUI

struct AddEditNoteSheet: View {
    @EnvironmentObject var store: IMStore
    @Environment(\.dismiss) var dismiss

    let note: IMNote?

    @State private var text: String
    @State private var selectedTags: Set<String>
    @State private var isSensitive: Bool
    @State private var status: NoteStatus

    init(note: IMNote? = nil) {
        self.note = note
        _text = State(initialValue: note?.text ?? "")
        _selectedTags = State(initialValue: Set(note?.tags ?? []))
        _isSensitive = State(initialValue: note?.isSensitive ?? false)
        _status = State(initialValue: note?.status ?? .active)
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
                        // Text editor
                        VStack(alignment: .leading, spacing: 12) {
                            Label("Your Thought", systemImage: "text.quote")
                                .font(.headline)
                                .foregroundColor(.primary)

                            ZStack(alignment: .topLeading) {
                                if text.isEmpty {
                                    Text("Write as you think...")
                                        .foregroundColor(.gray.opacity(0.5))
                                        .padding(.horizontal, 8)
                                        .padding(.vertical, 12)
                                }

                                TextEditor(text: $text)
                                    .frame(minHeight: 200)
                                    .padding(4)
                                    .scrollContentBackground(.hidden)
                            }
                            .background(
                                RoundedRectangle(cornerRadius: 16)
                                    .fill(Color.white)
                                    .shadow(color: .black.opacity(0.05), radius: 8, x: 0, y: 4)
                            )
                        }

                        // Tags
                        VStack(alignment: .leading, spacing: 12) {
                            Label("Tags", systemImage: "tag.fill")
                                .font(.headline)
                                .foregroundColor(.primary)

                            TagSelectionView(
                                availableTags: store.prefs.tagLibrary,
                                selectedTags: $selectedTags
                            )
                        }
                        .padding(16)
                        .background(
                            RoundedRectangle(cornerRadius: 16)
                                .fill(.white)
                                .shadow(color: .black.opacity(0.05), radius: 8, x: 0, y: 4)
                        )

                        // Options
                        VStack(spacing: 16) {
                            // Sensitive toggle
                            HStack {
                                Image(systemName: isSensitive ? "lock.fill" : "lock.open.fill")
                                    .foregroundColor(isSensitive ? Color(hex: "f093fb") : .gray)

                                VStack(alignment: .leading, spacing: 2) {
                                    Text("Sensitive")
                                        .font(.subheadline)
                                        .fontWeight(.medium)
                                    Text("Exclude from playback")
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                }

                                Spacer()

                                Toggle("", isOn: $isSensitive)
                                    .labelsHidden()
                                    .tint(Color(hex: "f093fb"))
                            }

                            Divider()

                            // Status picker (only show if editing)
                            if note != nil {
                                HStack {
                                    Image(systemName: status == .active ? "checkmark.circle.fill" : "archivebox.fill")
                                        .foregroundColor(Color(hex: "667eea"))

                                    VStack(alignment: .leading, spacing: 2) {
                                        Text("Status")
                                            .font(.subheadline)
                                            .fontWeight(.medium)
                                        Text("Active or archived")
                                            .font(.caption)
                                            .foregroundColor(.secondary)
                                    }

                                    Spacer()

                                    Picker("Status", selection: $status) {
                                        ForEach(NoteStatus.allCases) { s in
                                            Text(s.rawValue.capitalized).tag(s)
                                        }
                                    }
                                    .pickerStyle(.menu)
                                }
                            }
                        }
                        .padding(16)
                        .background(
                            RoundedRectangle(cornerRadius: 16)
                                .fill(.white)
                                .shadow(color: .black.opacity(0.05), radius: 8, x: 0, y: 4)
                        )
                    }
                    .padding(20)
                }
            }
            .navigationTitle(note == nil ? "New Thought" : "Edit Thought")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }

                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Save") {
                        saveNote()
                    }
                    .fontWeight(.semibold)
                    .disabled(text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
        }
    }

    private func saveNote() {
        let trimmedText = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedText.isEmpty else { return }

        if let existingNote = note {
            // Update existing note
            var updatedNote = existingNote
            updatedNote.text = trimmedText
            updatedNote.tags = Array(selectedTags)
            updatedNote.isSensitive = isSensitive
            updatedNote.status = status
            store.update(updatedNote)
        } else {
            // Create new note
            let newNote = IMNote(
                text: trimmedText,
                tags: Array(selectedTags),
                isSensitive: isSensitive,
                status: status
            )
            store.add(newNote)
        }

        // Haptic feedback
        let generator = UIImpactFeedbackGenerator(style: .medium)
        generator.impactOccurred()

        dismiss()
    }
}

#Preview {
    AddEditNoteSheet()
        .environmentObject(IMStore())
}
