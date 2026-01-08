import SwiftUI

struct FrequencyPicker: View {
    @Binding var daysPerWeek: Int

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Days per Week")
                .font(.headline)

            Picker("Days per Week", selection: $daysPerWeek) {
                ForEach(1...7, id: \.self) { day in
                    Text("\(day)")
                        .tag(day)
                }
            }
            .pickerStyle(.segmented)

            Text("\(daysPerWeek) day\(daysPerWeek > 1 ? "s" : "") per week")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
    }
}

#Preview {
    FrequencyPicker(daysPerWeek: .constant(5))
        .padding()
}
