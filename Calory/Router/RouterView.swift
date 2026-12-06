import SwiftUI

struct RouterView: View {
    @State private var router = Router()
    
    var dependencies: AppDependencies
    
    var body: some View {
        NavigationStack(path: $router.path) {
            HomeView(
                foodRepository: dependencies.foodRepository
            )
            .navigationDestination(for: Route.self) { route in
                destination(for: route)
            }
        }
        .sheet(item: $router.sheet) { sheet in
            sheetContainer(for: sheet)
        }
        .environment(router)
    }
    
    @ViewBuilder
    private func sheetContainer(for sheet: Sheet) -> some View {
        switch sheet {
        case .addFood:
            NavigationStack {
                AddFoodView()
            }
        case .sendFeedback:
            // TODO: Implement.
            EmptyView()
        }
    }
    
    @ViewBuilder
    private func destination(for route: Route) -> some View {
        switch route {
        case .addFood:
            AddFoodView()
        case .sendFeedback:
            // TODO: Implement.
            EmptyView()
        }
    }
}
