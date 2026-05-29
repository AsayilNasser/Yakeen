import SwiftUI

struct SetupView: View {
    @State private var targetText: String = "33"
    @State private var showCounter = false

    private var target: Int { Int(targetText) ?? 0 }
    private var isValid: Bool { target > 0 }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                Spacer()

                VStack(spacing: 28) {
                    Image(systemName: "circle.dotted.circle")
                        .font(.system(size: 72))
                        .foregroundStyle(.tint)
                        .accessibilityHidden(true)

                    VStack(spacing: 12) {
                        Text("Set Target Count")
                            .font(.title2.weight(.semibold))
                            .accessibilityAddTraits(.isHeader)

                        Text("How many repetitions would you like to count?")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 32)
                    }

                    TextField("33", text: $targetText)
                        .keyboardType(.numberPad)
                        .font(.system(size: 64, weight: .bold, design: .rounded))
                        .monospacedDigit()
                        .multilineTextAlignment(.center)
                        .padding(.vertical, 20)
                        .padding(.horizontal, 24)
                        .background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: 20))
                        .padding(.horizontal, 48)
                        .accessibilityLabel(String(localized: "Target dhikr count"))
                        .accessibilityHint(String(localized: "Enter the number of repetitions you want to complete"))
                        .accessibilityValue(targetText.isEmpty ? String(localized: "Empty") : targetText)
                }

                Spacer()
                Spacer()

                Button {
                    UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
                    showCounter = true
                } label: {
                    Text("Start")
                        .font(.title3.weight(.semibold))
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 18)
                        .background(isValid ? Color.accentColor : Color(.systemGray3), in: RoundedRectangle(cornerRadius: 18))
                }
                .disabled(!isValid)
                .padding(.horizontal, 32)
                .padding(.bottom, 40)
                .accessibilityLabel(String(localized: "Start dhikr counter"))
                .accessibilityHint(
                    isValid
                        ? String(format: String(localized: "Starts a counter with a target of %lld repetitions"), target)
                        : String(localized: "Enter a target count greater than zero to enable this button")
                )
            }
            .navigationTitle("Yakeen")
            .fullScreenCover(isPresented: $showCounter) {
                CounterView(target: target)
            }
        }
    }
}
