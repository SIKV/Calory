import SwiftUI

struct HomeView: View {
    @Environment(Router.self) private var router
    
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
                        
                    }
                    Divider()
                    Label(.homeMenuVersion(version: viewModel.appVersion), systemImage: .iconInfo)
                } label: {
                    Label(.homeMenuMore, systemImage: .iconMore)
                }
            }
        }
        .alert(Text(.feedbackErrorTitle), isPresented: $viewModel.showFeedbackError) {
            Button(.feedbackButtonCopyEmail) { viewModel.copyFeedbackEmail() }
            Button(.commonCancel, role: .cancel) {}
        } message: {
            Text(.feedbackErrorDescription(email: viewModel.getFeedbackEmail()))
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
            await viewModel.observe()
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
        }
        .listStyle(.insetGrouped)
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
