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
    var isInvalid = false
    @Binding var text: String
    var focus: FocusState<Field?>.Binding

    var body: some View {
        HStack {
            iconView
                .frame(width: 24)

            Text(title)
                .font(style.titleFont)

            // Don't color the field's text instead: once cleared and retyped, it keeps the old color.
            if isInvalid {
                Image(systemName: .iconWarning)
                    .foregroundStyle(.red)
                    .accessibilityLabel(Text(.addFoodInvalidValue))
            }

            TextField("0", text: $text)
                .focused(focus, equals: field)
                .keyboardType(.decimalPad)
                .multilineTextAlignment(.trailing)
                .font(style.valueFont)
                .monospacedDigit()

            Text(unit)
                .font(style.unitFont)
                .foregroundStyle(.secondary)
        }
        .containerShape(Rectangle())
        .onTapGesture {
            focus.wrappedValue = field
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
