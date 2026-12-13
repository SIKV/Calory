import SwiftUI

struct HomeView: View {
    @Environment(Router.self) private var router
    @State private var viewModel: HomeViewModel
    
    init(
        appSettings: AppSettings,
        foodRepository: FoodRepository
    ) {
        _viewModel = State(initialValue: HomeViewModel(
            appSettings: appSettings,
            foodRepository: foodRepository
        ))
    }
    
    var body: some View {
        List {
            Section {
                SummaryView(
                    totals: viewModel.totals
                )
            }
            
            Section {
                ForEach(viewModel.foodEntries) { food in
                    FoodEntryView(food: food)
                }
            } header: {
                HStack(alignment: .firstTextBaseline) {
                    Text(.homeEntriesTitle)
                        .font(.title2.bold())
                    
                    Spacer()
                    
                    Text(.homeEntriesSubtitle(grams: viewModel.totals.grams))
                        .foregroundStyle(.secondary)
                }
            }
        }
        .listStyle(.insetGrouped)
        .navigationTitle(.homeTitle)
        .toolbar {
            ToolbarItem(placement: .largeSubtitle) {
                TodayView(
                    dayStartHour: viewModel.dayStartHour
                )
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            ToolbarItem(placement: .topBarTrailing) {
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
        .task {
            await viewModel.load()
        }
    }
}

#Preview {
    let dependencies = AppDependencies.preview()
    
    HomeView(
        appSettings: dependencies.appSettings,
        foodRepository: dependencies.foodRepository
    )
}
