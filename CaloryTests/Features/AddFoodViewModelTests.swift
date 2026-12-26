import Testing
@testable import Calory

@MainActor
struct AddFoodViewModelTests {
    
    private func makeViewModel(_ repository: FakeFoodRepository) -> AddFoodViewModel {
        let viewModel = AddFoodViewModel(appSettings: makeTestSettings(), foodRepository: repository)
        viewModel.gramsText = "150"
        viewModel.kcalText = "200"
        return viewModel
    }
    
    @Test func saveStoresScaledTotals() async {
        let repository = FakeFoodRepository()
        let viewModel = makeViewModel(repository)
        
        #expect(await viewModel.save())
        #expect(await repository.added.map(\.kcal) == [300])
        #expect(!viewModel.showError)
    }
    
    @Test func failedSaveShowsErrorAndKeepsInput() async {
        let viewModel = makeViewModel(FakeFoodRepository(failsOnAdd: true))
        
        #expect(await viewModel.save() == false)
        #expect(viewModel.showError)
        #expect(viewModel.gramsText == "150")
        #expect(viewModel.canSave)
    }
}
