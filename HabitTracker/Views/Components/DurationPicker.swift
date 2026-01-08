import SwiftUI

struct DurationPicker: View {
    @Binding var goalLengthInDays: Int
    @State private var selectedPreset: Int?
    @State private var customDays: String = ""
    @State private var showCustomInput: Bool = false

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Goal Length")
                .font(.headline)

            // Preset options
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    ForEach(AppConstants.goalLengthPresets, id: \.self) { preset in
                        PresetButton(
                            days: preset,
                            isSelected: goalLengthInDays == preset && !showCustomInput
                        ) {
                            goalLengthInDays = preset
                            selectedPreset = preset
                            showCustomInput = false
                        }
                    }

                    // Custom option
                    PresetButton(
                        days: nil,
                        isSelected: showCustomInput
                    ) {
                        showCustomInput = true
                        selectedPreset = nil
                    }
                }
            }

            // Custom input field
            if showCustomInput {
                HStack {
                    TextField("Custom days", text: $customDays)
                        .keyboardType(.numberPad)
                        .textFieldStyle(.roundedBorder)
                        .frame(width: 100)
                        .onChange(of: customDays) { oldValue, newValue in
                            if let days = Int(newValue), days > 0 {
                                goalLengthInDays = days
                            }
                        }

                    Text("days")
                        .foregroundStyle(.secondary)
                }
            }

            Text("\(goalLengthInDays) days (\(goalLengthInDays / 7) weeks)")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .onAppear {
            if !AppConstants.goalLengthPresets.contains(goalLengthInDays) {
                showCustomInput = true
                customDays = "\(goalLengthInDays)"
            }
        }
    }
}

struct PresetButton: View {
    let days: Int?
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 4) {
                if let days = days {
                    Text("\(days)")
                        .font(.title3)
                        .fontWeight(.semibold)
                    Text("days")
                        .font(.caption2)
                } else {
                    Image(systemName: "ellipsis")
                        .font(.title3)
                    Text("Custom")
                        .font(.caption2)
                }
            }
            .frame(width: 70, height: 60)
            .background(isSelected ? Color.blue : Color(.systemGray6))
            .foregroundStyle(isSelected ? .white : .primary)
            .cornerRadius(12)
        }
    }
}

#Preview {
    DurationPicker(goalLengthInDays: .constant(30))
        .padding()
}
