import SwiftUI

struct RootView: View {
    @State private var router = Router()
    
    var dependencies: AppDependencies
    
    var body: some View {
        NavigationStack(path: $router.path) {
            HomeView(
                foodRepository: dependencies.foodRepository
            )
            .navigationDestination(for: Route.self) { route in
                switch route {
                case .addFood: AddFoodView()
                }
            }
        }
        .environment(router)
    }
}
