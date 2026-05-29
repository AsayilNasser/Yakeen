import SwiftUI
import SwiftData

struct HistoryView: View {
    @Query(sort: \DhikrEntry.date, order: .reverse)
    private var entries: [DhikrEntry]

    @Environment(\.modelContext) private var modelContext

    var body: some View {
        NavigationStack {
            Group {
                if entries.isEmpty {
                    emptyState
                } else {
                    list
                }
            }
            .navigationTitle("History")
        }
    }

    // MARK: - List

    private var list: some View {
        List {
            ForEach(entries) { entry in
                row(for: entry)
                    .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                        Button(role: .destructive) {
                            deleteEntry(entry)
                        } label: {
                            Label("Delete", systemImage: "trash")
                        }
                        .accessibilityLabel("Delete \(entry.name)")
                        .accessibilityHint(String(localized: "Removes this entry from history permanently"))
                    }
            }
        }
        .listStyle(.insetGrouped)
        .accessibilityLabel(String(localized: "Dhikr history list"))
    }

    @ViewBuilder
    private func row(for entry: DhikrEntry) -> some View {
        HStack(spacing: 14) {
            VStack(alignment: .leading, spacing: 5) {
                Text(entry.name)
                    .font(.body.weight(.medium))
                    .lineLimit(1)

                Text(entry.date.formatted(date: .abbreviated, time: .shortened))
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Spacer()

            VStack(alignment: .trailing, spacing: 2) {
                Text("\(entry.count)")
                    .font(.title2.weight(.bold))
                    .monospacedDigit()
                    .foregroundStyle(.tint)

                Text("reps")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.vertical, 6)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(
            String(format: String(localized: "%@, %lld repetitions, %@"),
                entry.name,
                Int64(entry.count),
                entry.date.formatted(date: .long, time: .shortened))
        )
        .accessibilityHint(String(localized: "Swipe left to reveal the delete button"))
    }

    // MARK: - Empty state

    private var emptyState: some View {
        VStack(spacing: 16) {
            Image(systemName: "clock.arrow.circlepath")
                .font(.system(size: 64))
                .foregroundStyle(.secondary)
                .accessibilityHidden(true)

            Text("No History Yet")
                .font(.title3.weight(.semibold))

            Text("Complete a dhikr session and save it\nto see your entries here.")
                .font(.body)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel(String(localized: "No history yet. Complete a dhikr session and save it to see your entries here."))
    }

    // MARK: - Actions

    private func deleteEntry(_ entry: DhikrEntry) {
        let name = entry.name
        modelContext.delete(entry)
        try? modelContext.save()
        UIAccessibility.post(
            notification: .announcement,
            argument: String(format: String(localized: "%@ deleted"), name)
        )
    }
}
