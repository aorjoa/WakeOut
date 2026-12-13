import Foundation
import Observation

enum PaceTempo: String, CaseIterable, Identifiable, Codable {
    case slow
    case normal
    case fast

    var id: String { rawValue }

    var thaiLabel: String {
        switch self {
        case .slow: return "ช้า"
        case .normal: return "ปกติ"
        case .fast: return "ไว"
        }
    }

    /// Seconds per full exercise repetition (synced with 3D Kai animation!)
    var secondsPerRep: Double {
        switch self {
        case .slow: return 3.4
        case .normal: return 2.5
        case .fast: return 1.85
        }
    }
}

@Observable
final class WorkoutStore {
    private let historyKey = "wakeout_workout_history_v1"
    private let voiceEnabledKey = "wakeout_voice_enabled_v1"
    private let bodyweightOnlyKey = "wakeout_bodyweight_only_v1"
    private let autoPaceEnabledKey = "wakeout_auto_pace_v1"
    private let paceTempoKey = "wakeout_pace_tempo_v1"

    var history: [WorkoutSessionRecord] = []
    var voiceCoachEnabled: Bool = true {
        didSet {
            UserDefaults.standard.set(voiceCoachEnabled, forKey: voiceEnabledKey)
        }
    }
    var bodyweightOnly: Bool = false {
        didSet {
            UserDefaults.standard.set(bodyweightOnly, forKey: bodyweightOnlyKey)
        }
    }
    var autoPaceEnabled: Bool = true {
        didSet {
            UserDefaults.standard.set(autoPaceEnabled, forKey: autoPaceEnabledKey)
        }
    }
    var paceTempo: PaceTempo = .normal {
        didSet {
            UserDefaults.standard.set(paceTempo.rawValue, forKey: paceTempoKey)
        }
    }

    init() {
        load()
    }

    func recordSession(
        program: WorkoutProgram,
        durationSeconds: Int,
        completedCount: Int,
        armsCount: Int,
        absCount: Int,
        calories: Int
    ) {
        let record = WorkoutSessionRecord(
            id: UUID(),
            date: Date(),
            programTitleThai: program.thaiTitle,
            durationSeconds: max(10, durationSeconds),
            exercisesCompleted: completedCount,
            armsExercisesCount: armsCount,
            absExercisesCount: absCount,
            caloriesEstimate: calories
        )
        history.insert(record, at: 0)
        save()
    }

    var totalSessions: Int {
        history.count
    }

    var totalMinutes: Int {
        history.reduce(0) { $0 + $1.durationMinutes }
    }

    var totalArmsExercises: Int {
        history.reduce(0) { $0 + $1.armsExercisesCount }
    }

    var totalAbsExercises: Int {
        history.reduce(0) { $0 + $1.absExercisesCount }
    }

    var didWorkoutToday: Bool {
        let calendar = Calendar.current
        return history.contains { calendar.isDateInToday($0.date) }
    }

    var currentStreakDays: Int {
        let calendar = Calendar.current
        let uniqueDays = Set(history.map { calendar.startOfDay(for: $0.date) })
        guard !uniqueDays.isEmpty else { return 0 }

        var streak = 0
        var checkDay = calendar.startOfDay(for: Date())

        if !uniqueDays.contains(checkDay) {
            guard let yesterday = calendar.date(byAdding: .day, value: -1, to: checkDay),
                  uniqueDays.contains(yesterday) else {
                return 0
            }
            checkDay = yesterday
        }

        while uniqueDays.contains(checkDay) {
            streak += 1
            guard let prev = calendar.date(byAdding: .day, value: -1, to: checkDay) else { break }
            checkDay = prev
        }
        return streak
    }

    var lastSevenDaysStatus: [(date: Date, label: String, completed: Bool, isToday: Bool)] {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        let activeDays = Set(history.map { calendar.startOfDay(for: $0.date) })
        let thaiDaySymbols = ["อา", "จ", "อ", "พ", "พฤ", "ศ", "ส"]

        return (-6...0).compactMap { offset in
            guard let date = calendar.date(byAdding: .day, value: offset, to: today) else { return nil }
            let weekday = calendar.component(.weekday, from: date) - 1
            let label = thaiDaySymbols[max(0, min(6, weekday))]
            return (date: date, label: label, completed: activeDays.contains(date), isToday: offset == 0)
        }
    }

    private func save() {
        if let data = try? JSONEncoder().encode(history) {
            UserDefaults.standard.set(data, forKey: historyKey)
        }
    }

    private func load() {
        if UserDefaults.standard.object(forKey: voiceEnabledKey) != nil {
            voiceCoachEnabled = UserDefaults.standard.bool(forKey: voiceEnabledKey)
        }
        if UserDefaults.standard.object(forKey: autoPaceEnabledKey) != nil {
            autoPaceEnabled = UserDefaults.standard.bool(forKey: autoPaceEnabledKey)
        }
        if let raw = UserDefaults.standard.string(forKey: paceTempoKey),
           let savedTempo = PaceTempo(rawValue: raw) {
            paceTempo = savedTempo
        }
        bodyweightOnly = UserDefaults.standard.bool(forKey: bodyweightOnlyKey)

        if let data = UserDefaults.standard.data(forKey: historyKey),
           let decoded = try? JSONDecoder().decode([WorkoutSessionRecord].self, from: data) {
            history = decoded
        }
    }
}
