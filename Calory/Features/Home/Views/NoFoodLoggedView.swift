import SwiftUI

struct NoFoodLoggedView: View {
    var body: some View {
        ContentUnavailableView(
            .homeNoFoodLoggedTitle,
            systemImage: .iconFood,
            description: Text(.homeNoFoodLoggedDescription)
                .font(.callout)
        )
    }
}

#Preview {
    NoFoodLoggedView()
}
