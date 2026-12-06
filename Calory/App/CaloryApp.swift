import SwiftUI
import SwiftData

@main
struct CaloryApp: App {
    private let dependencies = AppDependencies.live()
    
    var body: some Scene {
        WindowGroup {
            RouterView(dependencies: dependencies)
        }
    }
}
