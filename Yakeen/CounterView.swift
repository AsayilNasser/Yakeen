import SwiftUI
import SwiftData

struct CounterView: View {
    let target: Int

    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    @AppStorage("audioMuted") private var isMuted = false

    @State private var count = 0
    @State private var isCompleted = false
    @State private var showSaveSheet = false
    @State private var dhikrName = ""
    @State private var isSaving = false

    var body: some View {
        ZStack {
            if isCompleted {
                completedBackground
            } else {
                countingScreen
            }
        }
        .sheet(isPresented: $showSaveSheet, onDismiss: {
            if !isSaving { dismiss() }
        }) {
            saveSheet
        }
        .onChange(of: isCompleted) { _, completed in
            guard completed else { return }
            if isMuted {
                HapticManager.shared.playLongCompletion()
            } else {
                AudioManager.shared.playCompletion()
                HapticManager.notification(.success)
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.7) {
                showSaveSheet = true
            }
        }
    }

    // MARK: - Counting screen

    private var countingScreen: some View {
        ZStack {
            Button(action: registerTap) {
                Color(.systemBackground)
                    .ignoresSafeArea()
            }
            .buttonStyle(.plain)
            .accessibilityLabel(String(format: String(localized: "Dhikr counter. %lld of %lld."), count, target))
            .accessibilityHint(String(localized: "Double tap to count one repetition"))
            .accessibilityAddTraits(.updatesFrequently)

            VStack {
                HStack {
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .font(.title)
                            .symbolRenderingMode(.hierarchical)
                            .foregroundStyle(.secondary)
                    }
                    .padding(20)
                    .accessibilityLabel(String(localized: "Close"))
                    .accessibilityHint(String(localized: "Returns to setup screen without saving"))

                    Spacer()
                }

                Spacer()

                VStack(spacing: 20) {
                    Text("\(count)")
                        .font(.system(size: 110, weight: .bold, design: .rounded))
                        .monospacedDigit()
                        .contentTransition(.numericText(countsDown: false))
                        .animation(.spring(duration: 0.25), value: count)

                    Text("of \(target)")
                        .font(.title2)
                        .foregroundStyle(.secondary)

                    GeometryReader { geo in
                        ZStack(alignment: .leading) {
                            Capsule()
                                .fill(Color(.systemGray5))
                                .frame(height: 10)
                            Capsule()
                                .fill(Color.accentColor)
                                .frame(
                                    width: geo.size.width * CGFloat(min(count, target)) / CGFloat(target),
                                    height: 10
                                )
                                .animation(.spring(duration: 0.25), value: count)
                        }
                    }
                    .frame(height: 10)
                    .padding(.horizontal, 40)
                    .padding(.top, 8)
                    .accessibilityHidden(true)
                }
                .allowsHitTesting(false)
                .accessibilityHidden(true)

                Spacer()

                Text("Tap anywhere to count")
                    .font(.footnote)
                    .foregroundStyle(.tertiary)
                    .padding(.bottom, 40)
                    .allowsHitTesting(false)
                    .accessibilityHidden(true)
            }
        }
    }

    // MARK: - Completed overlay

    private var completedBackground: some View {
        ZStack {
            Color(.systemBackground)
                .ignoresSafeArea()

            VStack(spacing: 24) {
                Image(systemName: "checkmark.circle.fill")
                    .font(.system(size: 90))
                    .foregroundStyle(.green)
                    .accessibilityHidden(true)

                Text("Completed!")
                    .font(.largeTitle.weight(.bold))

                Text("\(target) repetitions")
                    .font(.title3)
                    .foregroundStyle(.secondary)
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(String(format: String(localized: "Dhikr completed. %lld repetitions."), target))
        }
    }

    // MARK: - Save sheet

    private var saveSheet: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 28) {
                    Image(systemName: "checkmark.seal.fill")
                        .font(.system(size: 64))
                        .foregroundStyle(.tint)
                        .padding(.top, 16)
                        .accessibilityHidden(true)

                    VStack(spacing: 8) {
                        Text("Great Job!")
                            .font(.title2.weight(.bold))
                            .accessibilityAddTraits(.isHeader)

                        Text("You completed \(target) repetitions.\nName this dhikr to save it to your history.")
                            .font(.body)
                            .foregroundStyle(.secondary)
                            .multilineTextAlignment(.center)
                    }
                    .padding(.horizontal)

                    TextField("e.g. SubhanAllah, Alhamdulillah…", text: $dhikrName)
                        .textFieldStyle(.roundedBorder)
                        .submitLabel(.done)
                        .padding(.horizontal)
                        .accessibilityLabel(String(localized: "Dhikr name"))
                        .accessibilityHint(String(localized: "Enter the Arabic name or description of the dhikr you just completed"))

                    VStack(spacing: 12) {
                        Button {
                            saveDhikr()
                        } label: {
                            Text("Save to History")
                                .font(.body.weight(.semibold))
                                .foregroundStyle(.white)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 16)
                                .background(
                                    dhikrName.trimmingCharacters(in: .whitespaces).isEmpty
                                        ? Color(.systemGray3)
                                        : Color.accentColor,
                                    in: RoundedRectangle(cornerRadius: 14)
                                )
                        }
                        .disabled(dhikrName.trimmingCharacters(in: .whitespaces).isEmpty)
                        .accessibilityLabel(String(localized: "Save to history"))
                        .accessibilityHint({
                            let name = dhikrName.isEmpty
                                ? String(localized: "this dhikr")
                                : dhikrName
                            return String(format: String(localized: "Saves %@ with %lld repetitions"), name, Int64(target))
                        }())

                        Button {
                            showSaveSheet = false
                            dismiss()
                        } label: {
                            Text("Skip")
                                .font(.body)
                                .foregroundStyle(.secondary)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 16)
                        }
                        .accessibilityLabel(String(localized: "Skip saving"))
                        .accessibilityHint(String(localized: "Closes without adding an entry to history"))
                    }
                    .padding(.horizontal)
                    .padding(.bottom, 20)
                }
            }
            .navigationTitle("Save Dhikr")
            .navigationBarTitleDisplayMode(.inline)
            .interactiveDismissDisabled(true)
        }
    }

    // MARK: - Actions

    private func registerTap() {
        guard !isCompleted else { return }
        count += 1
        if isMuted {
            HapticManager.impact(style: .medium)
        } else {
            HapticManager.impact(style: .light)
            AudioManager.shared.playTap()
        }
        UIAccessibility.post(notification: .announcement, argument: "\(count)")
        if count >= target { isCompleted = true }
    }

    private func saveDhikr() {
        let name = dhikrName.trimmingCharacters(in: .whitespaces)
        guard !name.isEmpty else { return }
        isSaving = true
        let entry = DhikrEntry(name: name, count: target)
        modelContext.insert(entry)
        try? modelContext.save()
        showSaveSheet = false
        dismiss()
    }
}
