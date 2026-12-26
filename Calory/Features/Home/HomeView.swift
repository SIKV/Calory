import SwiftUI

struct HomeView: View {
    @Environment(Router.self) private var router
    @Environment(\.scenePhase) private var scenePhase

    @Environment(\.horizontalSizeClass) private var hSize
    @Environment(\.verticalSizeClass) private var vSize
    
    @State private var viewModel: HomeViewModel
    
    init(
        appSettings: AppSettings,
        foodRepository: FoodRepository,
        feedbackService: FeedbackService
    ) {
        _viewModel = State(initialValue: HomeViewModel(
            appSettings: appSettings,
            foodRepository: foodRepository,
            feedbackService: feedbackService
        ))
    }
    
    var body: some View {
        Group {
            if hSize == .regular || vSize == .compact { // iPad, Duo open, or any phone in landscape.
                splitView
            } else {
                phonePortraitView
            }
        }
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
                        Task { await viewModel.sendFeedback() }
                    }
                    Button(.homeMenuPrivacy, systemImage: .iconPrivacy) {
                        Task { await viewModel.openPrivacyPolicy() }
                    }
                    Divider()
                    Label(.homeMenuVersion(version: viewModel.appVersion), systemImage: .iconInfo)
                } label: {
                    Label(.homeMenuMore, systemImage: .iconMore)
                }
            }
        }
        .alert(Text(.commonErrorTitle), isPresented: $viewModel.showFeedbackError) {
            Button(.feedbackButtonCopyEmail) { viewModel.copyFeedbackEmail() }
            Button(.commonCancel, role: .cancel) {}
        } message: {
            Text(.feedbackErrorDescription(email: viewModel.getFeedbackEmail()))
        }
        .alert(Text(.commonErrorTitle), isPresented: $viewModel.showError) {
            Button(.commonOk, role: .cancel) {}
        } message: {
            Text(.commonErrorDescription)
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
            await viewModel.trackCurrentDay()
        }
        .task(id: viewModel.logicalDay) {
            await viewModel.observe()
        }
        .onChange(of: scenePhase) { _, phase in
            if phase == .active {
                viewModel.refreshDay()
            }
        }
    }
    
    @ViewBuilder
    private var splitView: some View {
        HStack(alignment: .top) {
            List {
                Section {
                    SummaryView(
                        totals: viewModel.totals
                    )
                }
            }
            .padding(.trailing, Spacing.xs)
            
            if viewModel.foodEntries.isEmpty {
                NoFoodLoggedView()
                    .listRowBackground(Color.clear)
                    .padding(.leading, Spacing.xs)
            } else {
                List {
                    foodEntriesView
                }
                .padding(.leading, Spacing.xs)
            }
        }
        .listStyle(.insetGrouped)
        .padding(.horizontal, Spacing.xs * 2)
        .background(Color(.systemGroupedBackground).ignoresSafeArea())
    }
    
    @ViewBuilder
    private var phonePortraitView: some View {
        List {
            Section {
                SummaryView(
                    totals: viewModel.totals
                )
            }
            
            if viewModel.foodEntries.isEmpty {
                NoFoodLoggedView()
                    .listRowBackground(Color.clear)
            } else {
                foodEntriesView
            }
        }
        .listStyle(.insetGrouped)
    }
    
    @ViewBuilder
    private var foodEntriesView: some View {
        Section {
            ForEach(viewModel.foodEntries) { food in
                FoodEntryView(food: food)
            }
            .onDelete { offsets in
                if let index = offsets.first {
                    let id = viewModel.foodEntries[index].id
                    Task { await viewModel.deleteFood(id: id) }
                }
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
}

#Preview {
    let dependencies = AppDependencies.preview()
    
    HomeView(
        appSettings: dependencies.appSettings,
        foodRepository: dependencies.foodRepository,
        feedbackService: dependencies.feedbackService
    )
}
