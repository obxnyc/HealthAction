import Foundation

struct MacroEstimate {
    var maintenanceCalories: Double
    var calories: Double
    var protein: Double
    var carbs: Double
    var fat: Double
}

/// Mifflin-St Jeor maintenance estimate plus a macro split.
///
/// The split is tuned to reproduce the user's pre-calculated plan exactly:
/// at 215 lb / 32 yo / 6'0.5" / moderately active, a 1.5 lb-per-week pace yields
/// ~3,055 maintenance, a 750 cal deficit → 2,300 cal, 215 g protein (1 g/lb),
/// 75 g fat (0.35 g/lb), and carbs (~190 g) filling the remaining calories.
enum Estimator {
    static func bmr(sex: Sex, weightLbs: Double, heightInches: Double, age: Int) -> Double {
        let kg = weightLbs * 0.45359237
        let cm = heightInches * 2.54
        let base = 10 * kg + 6.25 * cm - 5 * Double(age)
        return sex == .male ? base + 5 : base - 161
    }

    static func maintenance(sex: Sex, weightLbs: Double, heightInches: Double, age: Int, activity: ActivityLevel) -> Double {
        bmr(sex: sex, weightLbs: weightLbs, heightInches: heightInches, age: age) * activity.multiplier
    }

    static func estimate(sex: Sex,
                         weightLbs: Double,
                         heightInches: Double,
                         age: Int,
                         activity: ActivityLevel,
                         paceLbsPerWeek: Double) -> MacroEstimate {
        let maint = maintenance(sex: sex, weightLbs: weightLbs, heightInches: heightInches, age: age, activity: activity)
        let deficit = paceLbsPerWeek * 3500.0 / 7.0
        let calories = max(1200, maint - deficit)
        let protein = weightLbs.rounded()
        let fat = (weightLbs * 0.35).rounded()
        let remaining = calories - protein * 4 - fat * 9
        let carbs = max(0, remaining / 4).rounded()
        return MacroEstimate(maintenanceCalories: maint.rounded(),
                             calories: calories.rounded(),
                             protein: protein,
                             carbs: carbs,
                             fat: fat)
    }
}
