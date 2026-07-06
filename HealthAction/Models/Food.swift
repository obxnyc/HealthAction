import Foundation

/// A food entry logged against a specific day. Macros are stored *per single
/// serving*; multiply by `servings` for the totals that count against targets.
struct LoggedFood: Identifiable, Codable, Hashable {
    var id: UUID = UUID()
    var name: String
    var servings: Double
    var calories: Double
    var protein: Double
    var carbs: Double
    var fat: Double

    var totalCalories: Double { calories * servings }
    var totalProtein: Double { protein * servings }
    var totalCarbs: Double { carbs * servings }
    var totalFat: Double { fat * servings }
}

/// A reusable food in the user's library, available for one-tap re-add.
/// Macros are per single serving.
struct SavedFood: Identifiable, Codable, Hashable {
    var id: UUID = UUID()
    var name: String
    var servingLabel: String = "1 serving"
    var calories: Double
    var protein: Double
    var carbs: Double
    var fat: Double

    func logged(servings: Double = 1) -> LoggedFood {
        LoggedFood(name: name, servings: servings, calories: calories, protein: protein, carbs: carbs, fat: fat)
    }
}

extension SavedFood {
    /// A starter library aimed at a high-protein cut. The user can edit, delete,
    /// or add to this from the food log.
    static let starterLibrary: [SavedFood] = [
        SavedFood(name: "Chicken Breast (cooked)", servingLabel: "6 oz", calories: 280, protein: 52, carbs: 0, fat: 6),
        SavedFood(name: "Sirloin Steak (cooked)", servingLabel: "6 oz", calories: 340, protein: 50, carbs: 0, fat: 14),
        SavedFood(name: "Ground Beef 93/7 (cooked)", servingLabel: "6 oz", calories: 310, protein: 46, carbs: 0, fat: 13),
        SavedFood(name: "Salmon (cooked)", servingLabel: "6 oz", calories: 350, protein: 40, carbs: 0, fat: 20),
        SavedFood(name: "Whole Egg", servingLabel: "1 large", calories: 72, protein: 6, carbs: 0.4, fat: 5),
        SavedFood(name: "Egg Whites", servingLabel: "1 cup", calories: 120, protein: 26, carbs: 2, fat: 0),
        SavedFood(name: "Greek Yogurt, Nonfat", servingLabel: "1 cup", calories: 150, protein: 25, carbs: 9, fat: 0),
        SavedFood(name: "Whey Protein", servingLabel: "1 scoop", calories: 120, protein: 25, carbs: 3, fat: 1.5),
        SavedFood(name: "Cottage Cheese, Lowfat", servingLabel: "1 cup", calories: 180, protein: 24, carbs: 8, fat: 5),
        SavedFood(name: "White Rice (cooked)", servingLabel: "1 cup", calories: 205, protein: 4, carbs: 45, fat: 0.4),
        SavedFood(name: "Jasmine Rice (cooked)", servingLabel: "1 cup", calories: 205, protein: 4, carbs: 45, fat: 0.4),
        SavedFood(name: "Sweet Potato (baked)", servingLabel: "1 medium", calories: 112, protein: 2, carbs: 26, fat: 0.1),
        SavedFood(name: "Oats, Dry", servingLabel: "1/2 cup", calories: 150, protein: 5, carbs: 27, fat: 3),
        SavedFood(name: "Whole Wheat Bread", servingLabel: "1 slice", calories: 80, protein: 4, carbs: 14, fat: 1),
        SavedFood(name: "Banana", servingLabel: "1 medium", calories: 105, protein: 1.3, carbs: 27, fat: 0.4),
        SavedFood(name: "Blueberries", servingLabel: "1 cup", calories: 84, protein: 1, carbs: 21, fat: 0.5),
        SavedFood(name: "Avocado", servingLabel: "1/2", calories: 120, protein: 1.5, carbs: 6, fat: 11),
        SavedFood(name: "Almonds", servingLabel: "1 oz", calories: 164, protein: 6, carbs: 6, fat: 14),
        SavedFood(name: "Peanut Butter", servingLabel: "2 tbsp", calories: 190, protein: 8, carbs: 7, fat: 16),
        SavedFood(name: "Olive Oil", servingLabel: "1 tbsp", calories: 119, protein: 0, carbs: 0, fat: 14),
        SavedFood(name: "Broccoli (cooked)", servingLabel: "1 cup", calories: 55, protein: 3.7, carbs: 11, fat: 0.6),
        SavedFood(name: "Mixed Greens Salad", servingLabel: "2 cups", calories: 20, protein: 2, carbs: 4, fat: 0.2)
    ]
}
