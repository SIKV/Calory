import SwiftUI

struct SummaryView: View {
    var body: some View {
        VStack {
            HStack {
                VStack(alignment: .leading) {
                    Text(.homeSummaryTitle)
                        .font(.subheadline.bold())
                        .foregroundStyle(.secondary)
                    Text("0")
                        .font(.system(size: 50, weight: .black))
                    Text(.homeSummarySubtitle(entries: 0))
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                Spacer()
                DonutRingView(
                    segments: [
                        .init(value: 0, color: .indigo),
                        .init(value: 0, color: .orange),
                        .init(value: 0, color: .cyan),
                    ]
                )
                .frame(width: 100, height: 100)
            }
            Divider()
            HStack {
                MacronutrientStatView(
                    title: .macronutrientProtein,
                    value: 0,
                    unit: .macronutrientUnit,
                    color: Macronutrient.protein.color,
                )
                Spacer()
                MacronutrientStatView(
                    title: .macronutrientFat,
                    value: 0,
                    unit: .macronutrientUnit,
                    color: Macronutrient.fat.color
                )
                Spacer()
                MacronutrientStatView(
                    title: .macronutrientCarbs,
                    value: 0,
                    unit: .macronutrientUnit,
                    color: Macronutrient.carbs.color
                )
            }
            .padding()
        }
    }
}

#Preview {
    SummaryView()
        .padding()
}
