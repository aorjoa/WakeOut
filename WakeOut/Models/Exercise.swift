import SwiftUI

enum FocusCategory: String, CaseIterable, Identifiable, Codable {
    case arms
    case abs

    var id: String { rawValue }

    var thaiTitle: String {
        switch self {
        case .arms: return "กล้ามแขน"
        case .abs: return "หน้าท้อง"
        }
    }

    var sfSymbol: String {
        switch self {
        case .arms: return "dumbbell.fill"
        case .abs: return "figure.core.training"
        }
    }

    var tintColor: Color {
        switch self {
        case .arms: return AorColor.peachTint
        case .abs: return AorColor.skyTint
        }
    }

    var inkColor: Color {
        switch self {
        case .arms: return AorColor.peachInk
        case .abs: return AorColor.skyInk
        }
    }
}

enum DifficultyLevel: String, CaseIterable, Identifiable, Codable {
    case beginner
    case intermediate
    case advanced

    var id: String { rawValue }

    var thaiLabel: String {
        switch self {
        case .beginner: return "มือใหม่"
        case .intermediate: return "ระดับกลาง"
        case .advanced: return "เข้มข้น"
        }
    }

    var tintColor: Color {
        switch self {
        case .beginner: return AorColor.mintTint
        case .intermediate: return AorColor.lavenderTint
        case .advanced: return AorColor.coralSoft
        }
    }

    var inkColor: Color {
        switch self {
        case .beginner: return AorColor.mintInk
        case .intermediate: return AorColor.lavenderInk
        case .advanced: return AorColor.coralAccentDark
        }
    }
}

enum EquipmentType: String, CaseIterable, Identifiable, Codable {
    case bodyweight
    case chair
    case dumbbell

    var id: String { rawValue }

    var thaiLabel: String {
        switch self {
        case .bodyweight: return "ไม่ใช้อุปกรณ์"
        case .chair: return "ใช้เก้าอี้ 1 ตัว"
        case .dumbbell: return "ดัมเบล / ขวดน้ำ"
        }
    }

    var isHomeBodyweightFriendly: Bool {
        self != .dumbbell
    }
}

enum TargetMuscle: String, CaseIterable, Identifiable, Codable, Hashable {
    case biceps
    case triceps
    case forearms
    case shoulders
    case chest
    case upperAbs
    case lowerAbs
    case obliques

    var id: String { rawValue }

    var thaiName: String {
        switch self {
        case .biceps: return "หน้าแขน (Biceps)"
        case .triceps: return "หลังแขน (Triceps)"
        case .forearms: return "ท่อนแขน (Forearms)"
        case .shoulders: return "หัวไหล่ (Shoulders)"
        case .chest: return "หน้าอก (Chest)"
        case .upperAbs: return "หน้าท้องบน (Upper Abs)"
        case .lowerAbs: return "หน้าท้องล่าง (Lower Abs)"
        case .obliques: return "เอว / ท้องข้าง (Obliques)"
        }
    }

    var shortThaiName: String {
        switch self {
        case .biceps: return "หน้าแขน"
        case .triceps: return "หลังแขน"
        case .forearms: return "ท่อนแขน"
        case .shoulders: return "หัวไหล่"
        case .chest: return "หน้าอก"
        case .upperAbs: return "ท้องบน"
        case .lowerAbs: return "ท้องล่าง"
        case .obliques: return "ท้องข้าง"
        }
    }
}

enum ExerciseAnimationKind: String, Codable {
    case pushUp
    case diamondPushUp
    case chairDip
    case bicepCurl
    case hammerCurl
    case pikePushUp
    case abCrunch
    case legRaise
    case plankHold
    case bicycleCrunch
    case russianTwist
    case mountainClimber
}

enum ExerciseTargetMode: Codable, Hashable {
    case reps(count: Int)
    case duration(seconds: Int)

    var thaiSummary: String {
        switch self {
        case .reps(let count): return "\(count) ครั้ง"
        case .duration(let seconds): return "\(seconds) วินาที"
        }
    }

    var estimatedSeconds: Int {
        switch self {
        case .reps(let count): return max(25, count * 3)
        case .duration(let seconds): return seconds
        }
    }
}

struct ExercisePhaseCue: Hashable {
    /// Shown during phase 0.0 -> 0.5 (t: 0 -> 1 in Trainer3DAnimator)
    let firstHalfPhase: String
    /// Shown during phase 0.5 -> 1.0 (t: 1 -> 0 in Trainer3DAnimator)
    let secondHalfPhase: String
    /// Short breathing reminder banner
    let breathingCue: String
    /// Exact Thai rhythm summary matching the Gemini TTS demo narration
    let demoSummaryThai: String
}

struct Exercise: Identifiable, Hashable {
    let id: String
    let thaiName: String
    let englishName: String
    let shortTagline: String
    let category: FocusCategory
    let difficulty: DifficultyLevel
    let equipment: EquipmentType
    let primaryMuscles: [TargetMuscle]
    let secondaryMuscles: [TargetMuscle]
    let animationKind: ExerciseAnimationKind
    let defaultTarget: ExerciseTargetMode
    let recommendedSets: Int
    let restSeconds: Int
    let phaseCue: ExercisePhaseCue
    let stepsThai: [String]
    let proTipThai: String
    let avoidMistakeThai: String
    let caloriesEstimate: Int
}
