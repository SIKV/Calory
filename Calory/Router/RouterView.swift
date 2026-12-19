import SwiftUI

struct RouterView: View {
    @State private var router = Router()
    let dependencies: AppDependencies
    
    var body: some View {
        NavigationStack(path: $router.path) {
            HomeView(
                appSettings: dependencies.appSettings,
                foodRepository: dependencies.foodRepository,
                feedbackService: dependencies.feedbackService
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
                AddFoodView(
                    appSettings: dependencies.appSettings,
                    foodRepository: dependencies.foodRepository
                )
            }
        }
    }
    
    @ViewBuilder
    private func destination(for route: Route) -> some View {
        switch route {
        case .settings:
            SettingsView(
                appSettings: dependencies.appSettings
            )
        }
    }
}
