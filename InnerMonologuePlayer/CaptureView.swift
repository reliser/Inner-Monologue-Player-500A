//
//  CaptureView.swift
//  InnerMonologuePlayer
//
//  Created by Claude on 10/11/25.
//

import SwiftUI

struct CaptureView: View {
    @EnvironmentObject var store: IMStore
    @State private var noteText: String = ""
    @State private var selectedTags: Set<String> = []
    @State private var isSensitive: Bool = false
    @State private var showingSaveAnimation: Bool = false

    private let gradientColors = [
        Color(hex: "667eea"),
        Color(hex: "764ba2"),
        Color(hex: "f093fb"),
        Color(hex: "4facfe")
    ]

    var body: some View {
        NavigationView {
            ZStack {
                // Animated gradient background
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
                        // Main capture card
                        VStack(spacing: 20) {
                            // Header with icon
                            HStack {
                                Image(systemName: "brain.head.profile")
                                    .font(.title2)
                                    .foregroundStyle(
                                        LinearGradient(
                                            colors: [Color(hex: "667eea"), Color(hex: "764ba2")],
                                            startPoint: .topLeading,
                                            endPoint: .bottomTrailing
                                        )
                                    )

                                Text("Capture Your Thoughts")
                                    .font(.title3)
                                    .fontWeight(.semibold)
                                    .foregroundColor(.primary)

                                Spacer()
                            }

                            // Text input
                            ZStack(alignment: .topLeading) {
                                if noteText.isEmpty {
                                    Text("Write as you think... no filters, no judgment")
                                        .foregroundColor(.gray.opacity(0.5))
                                        .padding(.horizontal, 8)
                                        .padding(.vertical, 12)
                                }

                                TextEditor(text: $noteText)
                                    .frame(minHeight: 180)
                                    .padding(4)
                                    .scrollContentBackground(.hidden)
                                    .background(Color.clear)
                            }
                            .background(
                                RoundedRectangle(cornerRadius: 16)
                                    .fill(Color.white.opacity(0.9))
                                    .shadow(color: .black.opacity(0.05), radius: 8, x: 0, y: 4)
                            )

                            // Tags section
                            VStack(alignment: .leading, spacing: 12) {
                                HStack {
                                    Image(systemName: "tag.fill")
                                        .foregroundColor(Color(hex: "667eea"))
                                        .font(.subheadline)
                                    Text("Tags")
                                        .font(.subheadline)
                                        .fontWeight(.medium)
                                        .foregroundColor(.secondary)
                                }

                                TagSelectionView(
                                    availableTags: store.prefs.tagLibrary,
                                    selectedTags: $selectedTags
                                )
                            }

                            // Sensitive toggle
                            HStack {
                                Image(systemName: isSensitive ? "lock.fill" : "lock.open.fill")
                                    .foregroundColor(isSensitive ? Color(hex: "f093fb") : .gray)
                                    .font(.subheadline)

                                Text("Mark as sensitive (exclude from playback)")
                                    .font(.subheadline)
                                    .foregroundColor(.secondary)

                                Spacer()

                                Toggle("", isOn: $isSensitive)
                                    .labelsHidden()
                                    .tint(Color(hex: "f093fb"))
                            }
                            .padding(.horizontal, 4)

                            // Save button
                            Button(action: saveNote) {
                                HStack {
                                    if showingSaveAnimation {
                                        ProgressView()
                                            .progressViewStyle(CircularProgressViewStyle(tint: .white))
                                            .scaleEffect(0.8)
                                    } else {
                                        Image(systemName: "checkmark.circle.fill")
                                        Text("Save Thought")
                                            .fontWeight(.semibold)
                                    }
                                }
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 16)
                                .background(
                                    LinearGradient(
                                        colors: [Color(hex: "667eea"), Color(hex: "764ba2")],
                                        startPoint: .leading,
                                        endPoint: .trailing
                                    )
                                )
                                .foregroundColor(.white)
                                .cornerRadius(16)
                                .shadow(color: Color(hex: "667eea").opacity(0.3), radius: 12, x: 0, y: 6)
                            }
                            .disabled(noteText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                            .opacity(noteText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? 0.5 : 1.0)
                        }
                        .padding(24)
                        .background(
                            RoundedRectangle(cornerRadius: 24)
                                .fill(.white)
                                .shadow(color: .black.opacity(0.08), radius: 20, x: 0, y: 10)
                        )
                        .padding(.horizontal, 20)
                        .padding(.top, 20)

                        // Recent notes section
                        if !todaysNotes.isEmpty {
                            VStack(alignment: .leading, spacing: 16) {
                                HStack {
                                    Image(systemName: "clock.fill")
                                        .foregroundColor(Color(hex: "4facfe"))
                                    Text("Today's Thoughts")
                                        .font(.headline)
                                        .fontWeight(.semibold)
                                }
                                .padding(.horizontal, 20)

                                ForEach(todaysNotes.prefix(5)) { note in
                                    RecentNoteRow(note: note)
                                        .environmentObject(store)
                                }
                            }
                            .padding(.bottom, 20)
                        } else {
                            // Empty state
                            VStack(spacing: 16) {
                                Image(systemName: "tray")
                                    .font(.system(size: 48))
                                    .foregroundStyle(
                                        LinearGradient(
                                            colors: [Color(hex: "4facfe"), Color(hex: "667eea")],
                                            startPoint: .topLeading,
                                            endPoint: .bottomTrailing
                                        )
                                    )

                                Text("No thoughts captured today")
                                    .font(.headline)
                                    .foregroundColor(.primary)

                                Text("Drop your inner monologue here. No polishing.")
                                    .font(.subheadline)
                                    .foregroundColor(.secondary)
                                    .multilineTextAlignment(.center)
                            }
                            .padding(40)
                            .frame(maxWidth: .infinity)
                            .background(
                                RoundedRectangle(cornerRadius: 20)
                                    .fill(Color.white)
                                    .shadow(color: .black.opacity(0.05), radius: 10, x: 0, y: 5)
                            )
                            .padding(.horizontal, 20)
                            .padding(.bottom, 20)
                        }
                    }
                }
            }
            .navigationTitle("")
            .navigationBarHidden(true)
        }
    }

    private var todaysNotes: [IMNote] {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        return store.notes.filter { note in
            calendar.isDate(note.date, inSameDayAs: today)
        }
    }

    private func saveNote() {
        let trimmedText = noteText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedText.isEmpty else { return }

        showingSaveAnimation = true

        // Haptic feedback
        let generator = UIImpactFeedbackGenerator(style: .medium)
        generator.impactOccurred()

        let newNote = IMNote(
            text: trimmedText,
            tags: Array(selectedTags),
            isSensitive: isSensitive
        )

        store.add(newNote)

        // Animate and clear
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            withAnimation(.spring()) {
                noteText = ""
                // Keep tags selected for convenience
                isSensitive = false
                showingSaveAnimation = false
            }
        }
    }
}

// MARK: - Tag Selection View
struct TagSelectionView: View {
    let availableTags: [String]
    @Binding var selectedTags: Set<String>

    var body: some View {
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
    }
}

// MARK: - Tag Chip
struct TagChip: View {
    let tag: String
    let isSelected: Bool
    let onTap: () -> Void

    private var tagColor: Color {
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

    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 4) {
                if isSelected {
                    Image(systemName: "checkmark")
                        .font(.caption2)
                        .fontWeight(.bold)
                }
                Text(tag)
                    .font(.subheadline)
                    .fontWeight(isSelected ? .semibold : .medium)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(isSelected ? tagColor : Color.gray.opacity(0.1))
            )
            .foregroundColor(isSelected ? .white : .primary)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(isSelected ? tagColor : Color.clear, lineWidth: 2)
            )
        }
        .buttonStyle(PlainButtonStyle())
    }
}

// MARK: - Recent Note Row
struct RecentNoteRow: View {
    let note: IMNote
    @EnvironmentObject var store: IMStore

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(note.date, style: .time)
                    .font(.caption)
                    .fontWeight(.medium)
                    .foregroundColor(Color(hex: "667eea"))
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(
                        RoundedRectangle(cornerRadius: 6)
                            .fill(Color(hex: "667eea").opacity(0.1))
                    )

                if note.isSensitive {
                    Image(systemName: "lock.fill")
                        .font(.caption2)
                        .foregroundColor(Color(hex: "f093fb"))
                }

                Spacer()
            }

            Text(note.text)
                .font(.subheadline)
                .foregroundColor(.primary)
                .lineLimit(2)

            if !note.tags.isEmpty {
                HStack(spacing: 6) {
                    ForEach(note.tags, id: \.self) { tag in
                        Text(tag)
                            .font(.caption2)
                            .fontWeight(.medium)
                            .foregroundColor(.white)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 3)
                            .background(
                                RoundedRectangle(cornerRadius: 4)
                                    .fill(Color(hex: "764ba2"))
                            )
                    }
                }
            }
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(.white)
                .shadow(color: .black.opacity(0.05), radius: 8, x: 0, y: 4)
        )
        .padding(.horizontal, 20)
    }
}

// MARK: - Flow Layout
struct FlowLayout: Layout {
    var spacing: CGFloat = 8

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let result = FlowResult(
            in: proposal.replacingUnspecifiedDimensions().width,
            subviews: subviews,
            spacing: spacing
        )
        return result.size
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let result = FlowResult(
            in: bounds.width,
            subviews: subviews,
            spacing: spacing
        )
        for (index, subview) in subviews.enumerated() {
            subview.place(at: CGPoint(x: bounds.minX + result.positions[index].x, y: bounds.minY + result.positions[index].y), proposal: .unspecified)
        }
    }

    struct FlowResult {
        var size: CGSize = .zero
        var positions: [CGPoint] = []

        init(in maxWidth: CGFloat, subviews: Subviews, spacing: CGFloat) {
            var x: CGFloat = 0
            var y: CGFloat = 0
            var lineHeight: CGFloat = 0

            for subview in subviews {
                let size = subview.sizeThatFits(.unspecified)

                if x + size.width > maxWidth && x > 0 {
                    x = 0
                    y += lineHeight + spacing
                    lineHeight = 0
                }

                positions.append(CGPoint(x: x, y: y))
                lineHeight = max(lineHeight, size.height)
                x += size.width + spacing
            }

            self.size = CGSize(width: maxWidth, height: y + lineHeight)
        }
    }
}

// MARK: - Color Extension
extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3: // RGB (12-bit)
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6: // RGB (24-bit)
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8: // ARGB (32-bit)
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (1, 1, 1, 0)
        }

        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue:  Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}

#Preview {
    CaptureView()
        .environmentObject(IMStore())
}
