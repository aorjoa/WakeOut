import SwiftUI

enum ProgramTheme: String {
    case coral
    case peach
    case sky
    case lavender
    case mint

    var tintColor: Color {
        switch self {
        case .coral: return AorColor.coralSoft
        case .peach: return AorColor.peachTint
        case .sky: return AorColor.skyTint
        case .lavender: return AorColor.lavenderTint
        case .mint: return AorColor.mintTint
        }
    }

    var inkColor: Color {
        switch self {
        case .coral: return AorColor.coralAccentDark
        case .peach: return AorColor.peachInk
        case .sky: return AorColor.skyInk
        case .lavender: return AorColor.lavenderInk
        case .mint: return AorColor.mintInk
        }
    }
}

struct ProgramExerciseItem: Identifiable, Hashable {
    let id: String
    let exercise: Exercise
    let sets: Int
    let target: ExerciseTargetMode
    let restAfterSeconds: Int

    init(
        exercise: Exercise,
        sets: Int? = nil,
        target: ExerciseTargetMode? = nil,
        restAfterSeconds: Int? = nil
    ) {
        self.id = "\(exercise.id)_\(UUID().uuidString.prefix(6))"
        self.exercise = exercise
        self.sets = max(1, sets ?? exercise.recommendedSets)
        self.target = target ?? exercise.defaultTarget
        self.restAfterSeconds = restAfterSeconds ?? exercise.restSeconds
    }
}

struct WorkoutProgram: Identifiable {
    let id: String
    let thaiTitle: String
    let subtitleThai: String
    let badgeThai: String
    let theme: ProgramTheme
    let focusLabel: String
    let difficulty: DifficultyLevel
    let requiresDumbbell: Bool
    let items: [ProgramExerciseItem]

    var totalSets: Int {
        items.reduce(0) { $0 + $1.sets }
    }

    var estimatedMinutes: Int {
        let totalSeconds = items.reduce(0) { partial, item in
            let work = item.target.estimatedSeconds * item.sets
            let rest = item.restAfterSeconds * item.sets
            return partial + work + rest
        }
        return max(3, Int((Double(totalSeconds) / 60.0).rounded()))
    }

    var totalCalories: Int {
        items.reduce(0) { $0 + ($1.exercise.caloriesEstimate * $1.sets) }
    }
}
