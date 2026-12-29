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
        #expect(repository.added.map(\.kcal) == [300])
        #expect(!viewModel.showError)
    }

    @Test func failedSaveShowsErrorAndKeepsInput() async {
        let viewModel = makeViewModel(FakeFoodRepository(failsOnAdd: true))

        #expect(await viewModel.save() == false)
        #expect(viewModel.showError)
        #expect(viewModel.gramsText == "150")
        #expect(viewModel.canSave)
    }

    @Test(arguments: ["12,5,3", "1,234.5", "inf", "nan", "1e2", "0x1F", "-5", "abc", ".", "1001"])
    func invalidCaloriesBlockSaving(text: String) async {
        let repository = FakeFoodRepository()
        let viewModel = makeViewModel(repository)
        viewModel.proteinText = "10"
        viewModel.kcalText = text

        #expect(viewModel.isInvalid(.calories))
        #expect(!viewModel.canSave)
        #expect(await viewModel.save() == false)
        #expect(repository.added.isEmpty)
    }

    @Test(arguments: ["12.5", "12,5", " 12 ", "12,", ",5", "0", "1000", ""])
    func validCaloriesAllowSaving(text: String) {
        let viewModel = makeViewModel(FakeFoodRepository())
        viewModel.proteinText = "10"
        viewModel.kcalText = text

        #expect(!viewModel.isInvalid(.calories))
        #expect(viewModel.canSave)
    }

    @Test func valuesAboveTheLimitAreInvalid() {
        let viewModel = makeViewModel(FakeFoodRepository())
        viewModel.gramsText = "10001"
        viewModel.proteinText = "101"

        #expect(viewModel.isInvalid(.grams))
        #expect(viewModel.isInvalid(.protein))
        #expect(!viewModel.canSave)
    }
}
