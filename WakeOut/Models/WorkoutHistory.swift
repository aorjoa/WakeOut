import Foundation

struct WorkoutSessionRecord: Identifiable, Codable, Hashable {
    let id: UUID
    let date: Date
    let programTitleThai: String
    let durationSeconds: Int
    let exercisesCompleted: Int
    let armsExercisesCount: Int
    let absExercisesCount: Int
    let caloriesEstimate: Int

    var durationMinutes: Int {
        max(1, Int((Double(durationSeconds) / 60.0).rounded()))
    }
}
