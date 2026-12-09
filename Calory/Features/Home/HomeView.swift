import SwiftUI

struct HomeView: View {
    @Environment(Router.self) private var router
    @State private var viewModel: HomeViewModel
    
    init(foodRepository: FoodRepository) {
        _viewModel = State(initialValue: HomeViewModel(
            foodRepository: foodRepository
        ))
    }
    
    var body: some View {
        NavigationStack{
            List {
                Section {
                    SummaryView()
                }
                
                Section {
                    ForEach(viewModel.foodEntries) { i in
                        Text("Grams: \(i.grams)")
                    }
                } header: {
                    HStack(alignment: .firstTextBaseline) {
                        Text(.homeEntriesTitle)
                            .font(.title2.bold())
                            .foregroundStyle(.black)
                        Spacer()
                        Text(.homeEntriesSubtitle(gram: 0))
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                }
            }
            .listStyle(.insetGrouped)
            .navigationTitle(.homeTitle)
            .navigationSubtitle(viewModel.todayDate)
            .toolbar {
                Menu {
                    Button(.homeMenuSettings, systemImage: .iconSettings) {
                        router.push(.settings)
                    }
                    Divider()
                    Button(.homeMenuFeedback, systemImage: .iconFeedback) {
                        
                    }
                    Button(.homeMenuPrivacy, systemImage: .iconPrivacy) {
                        
                    }
                    Divider()
                    Label(.homeMenuVersion(version: "1.0 (1)"), systemImage: .iconInfo)
                } label: {
                    Label(.homeMenuMore, systemImage: .iconMore)
                }
            }
            .safeAreaInset(edge: .bottom) {
                Button {
                    router.present(.addFood)
                } label: {
                    Label(.homeButtonAddFood, systemImage: .iconAdd)
                        .font(.headline)
                }
                .buttonStyle(.glass)
                .controlSize(.large)
            }
        }
        .task {
            await viewModel.load()
        }
    }
}

#Preview {
    let dependencies = AppDependencies.preview()
    
    HomeView(
        foodRepository: dependencies.foodRepository
    )
}
