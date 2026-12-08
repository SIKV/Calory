import SwiftUI

enum Macronutrient {
    case protein
    case fat
    case carbs
    
    var color: Color {
        switch self {
        case .protein: .indigo
        case .fat: .orange
        case .carbs: .cyan
        }
    }
    
    static let frameSize: CGFloat = 10
}
