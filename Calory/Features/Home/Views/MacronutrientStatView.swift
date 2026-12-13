import SwiftUI

struct MacronutrientStatView: View {
    let title: LocalizedStringResource
    let value: Int
    let unit: LocalizedStringResource
    let color: Color
    
    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.xs) {
            HStack {
                Circle()
                    .fill(color)
                    .frame(width: Macronutrient.frameSize, height: Macronutrient.frameSize)
                Text(title)
                    .font(.subheadline.bold())
                    .foregroundStyle(.secondary)
            }
            HStack(alignment: .firstTextBaseline, spacing: Spacing.xs) {
                Text("\(value)")
                    .font(.title2.bold())
                    .foregroundStyle(.primary)
                    .contentTransition(.numericText())
                Text(unit)
                    .font(.subheadline.bold())
                    .foregroundStyle(.secondary)
            }
        }
    }
}

#Preview {
    MacronutrientStatView(
        title: "Protein",
        value: 120,
        unit: "g",
        color: .indigo
    )
}
