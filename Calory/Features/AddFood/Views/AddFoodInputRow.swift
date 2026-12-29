import SwiftUI

// MARK: - Leading icon

enum AddFoodRowIcon {
    case symbol(String, color: Color = .secondary)
    case dot(Color)
}

// MARK: - Style

enum AddFoodInputRowStyle {
    case prominent
    case regular

    var titleFont: Font { self == .prominent ? .headline : .body }
    var valueFont: Font { self == .prominent ? .title2.bold() : .body }
    var unitFont: Font { self == .prominent ? .title3 : .body }
}

// MARK: - Row view

struct AddFoodInputRow<Field: Hashable>: View {
    let icon: AddFoodRowIcon
    let title: LocalizedStringResource
    let unit: LocalizedStringResource
    var style: AddFoodInputRowStyle = .regular

    let field: Field
    /// Shown under the row when the entered value can't be used.
    var error: LocalizedStringResource?
    @Binding var text: String
    var focus: FocusState<Field?>.Binding

    private let iconWidth: CGFloat = 24

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.xs) {
            inputView

            if let error {
                Text(error)
                    .font(.footnote)
                    .foregroundStyle(.red)
                    .padding(.leading, iconWidth + Spacing.s)
            }
        }
        .containerShape(Rectangle())
        .onTapGesture {
            focus.wrappedValue = field
        }
    }

    private var inputView: some View {
        HStack(spacing: Spacing.s) {
            iconView
                .frame(width: iconWidth)

            Text(title)
                .font(style.titleFont)

            TextField("0", text: $text)
                .focused(focus, equals: field)
                .keyboardType(.decimalPad)
                .multilineTextAlignment(.trailing)
                .font(style.valueFont)
                .monospacedDigit()
                .accessibilityLabel(Text(title))

            Text(unit)
                .font(style.unitFont)
                .foregroundStyle(.secondary)
        }
    }

    @ViewBuilder
    private var iconView: some View {
        switch icon {
        case .symbol(let name, let color):
            Image(systemName: name)
                .foregroundStyle(color)
        case .dot(let color):
            Circle()
                .fill(color)
                .frame(width: Macronutrient.frameSize, height: Macronutrient.frameSize)
        }
    }
}
