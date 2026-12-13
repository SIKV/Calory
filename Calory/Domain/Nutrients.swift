struct Nutrients: Equatable {
    var kcal: Double
    var protein: Double
    var fat: Double
    var carbs: Double

    static let zero = Nutrients(kcal: 0, protein: 0, fat: 0, carbs: 0)

    func scaled(by factor: Double) -> Nutrients {
        Nutrients(
            kcal: kcal * factor,
            protein: protein * factor,
            fat: fat * factor,
            carbs: carbs * factor
        )
    }
}
