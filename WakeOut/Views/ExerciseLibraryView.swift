import SwiftUI

enum LibraryFilter: String, CaseIterable, Identifiable {
    case all
    case arms
    case abs

    var id: String { rawValue }

    var thaiTitle: String {
        switch self {
        case .all: return "ทั้งหมด"
        case .arms: return "กล้ามแขน"
        case .abs: return "หน้าท้อง"
        }
    }

    var icon: String {
        switch self {
        case .all: return "square.grid.2x2.fill"
        case .arms: return "dumbbell.fill"
        case .abs: return "figure.core.training"
        }
    }

    var tint: Color {
        switch self {
        case .all: return AorColor.lavenderTint
        case .arms: return AorColor.peachTint
        case .abs: return AorColor.skyTint
        }
    }

    var ink: Color {
        switch self {
        case .all: return AorColor.lavenderInk
        case .arms: return AorColor.peachInk
        case .abs: return AorColor.skyInk
        }
    }
}

struct ExerciseLibraryView: View {
    let onSelectExercise: (Exercise) -> Void

    @State private var selectedFilter: LibraryFilter = .all
    @State private var bodyweightOnly: Bool = false

    private var filteredExercises: [Exercise] {
        WorkoutCatalog.allExercises.filter { exercise in
            let matchesCategory: Bool
            switch selectedFilter {
            case .all: matchesCategory = true
            case .arms: matchesCategory = (exercise.category == .arms)
            case .abs: matchesCategory = (exercise.category == .abs)
            }
            let matchesEquipment = !bodyweightOnly || exercise.equipment.isHomeBodyweightFriendly
            return matchesCategory && matchesEquipment
        }
    }

    var body: some View {
        NavigationStack {
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 18) {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("คลังท่าฝึกพร้อมภาพสอน")
                            .font(AorFont.thaiTitle(27, weight: .bold))
                            .foregroundStyle(AorColor.textPrimary)
                        Text("แตะที่ท่าฝึกเพื่อดูภาพเคลื่อนไหวช้าๆ เสียงพากย์ไทย และตำแหน่งกล้ามเนื้อ")
                            .font(AorFont.thaiBody(15.5, weight: .regular))
                            .foregroundStyle(AorColor.textSecondary)
                            .thaiLineSpacing(5)
                    }

                    // Pastel category strip (Aor UX signature)
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 10) {
                            ForEach(LibraryFilter.allCases) { filter in
                                categoryChip(filter)
                            }
                        }
                        .padding(.vertical, 2)
                    }

                    // Quick equipment toggle + count
                    HStack {
                        Text("พบ \(filteredExercises.count) ท่าฝึก")
                            .font(AorFont.thaiBody(15, weight: .semibold))
                            .foregroundStyle(AorColor.textSecondary)

                        Spacer()

                        Button {
                            Haptic.light()
                            bodyweightOnly.toggle()
                        } label: {
                            HStack(spacing: 6) {
                                Image(systemName: bodyweightOnly ? "checkmark.circle.fill" : "circle")
                                    .font(.system(size: 15))
                                Text("เฉพาะไม่ใช้ดัมเบล")
                                    .font(AorFont.thaiBody(14, weight: .semibold))
                            }
                            .foregroundStyle(bodyweightOnly ? AorColor.coralAccentDark : AorColor.textSecondary)
                            .padding(.horizontal, 13)
                            .padding(.vertical, 8)
                            .background(Capsule().fill(bodyweightOnly ? AorColor.coralSoft : AorColor.subtleSurface))
                        }
                        .buttonStyle(.plain)
                    }

                    // Exercise Cards
                    LazyVStack(spacing: 14) {
                        ForEach(filteredExercises) { exercise in
                            ExerciseLibraryRowCard(exercise: exercise) {
                                onSelectExercise(exercise)
                            }
                        }
                    }
                }
                .padding(.horizontal, 18)
                .padding(.top, 12)
                .padding(.bottom, 96)
            }
            .background(AorColor.canvasBackground.ignoresSafeArea())
            .navigationBarHidden(true)
        }
    }

    private func categoryChip(_ filter: LibraryFilter) -> some View {
        let isSelected = (selectedFilter == filter)
        return Button {
            Haptic.light()
            withAnimation(.easeInOut(duration: 0.18)) {
                selectedFilter = filter
            }
        } label: {
            HStack(spacing: 9) {
                ZStack {
                    Circle()
                        .fill(.white)
                        .frame(width: 36, height: 36)
                    Image(systemName: filter.icon)
                        .font(.system(size: 16, weight: .bold))
                        .foregroundStyle(filter.ink)
                }

                Text(filter.thaiTitle)
                    .font(AorFont.thaiBody(16, weight: .bold))
                    .foregroundStyle(filter.ink)
            }
            .padding(.leading, 9)
            .padding(.trailing, 16)
            .frame(height: 54)
            .background(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(filter.tint)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .strokeBorder(isSelected ? AorColor.coralAccent : .clear, lineWidth: 2.25)
            )
        }
        .buttonStyle(ScalePressButtonStyle())
    }
}

private struct ExerciseLibraryRowCard: View {
    let exercise: Exercise
    let onTap: () -> Void

    var body: some View {
        Button {
            Haptic.light()
            onTap()
        } label: {
            VStack(alignment: .leading, spacing: 12) {
                HStack(spacing: 8) {
                    PastelPill(
                        text: exercise.category.thaiTitle,
                        tint: exercise.category.tintColor,
                        ink: exercise.category.inkColor
                    )
                    PastelPill(
                        text: exercise.difficulty.thaiLabel,
                        tint: exercise.difficulty.tintColor,
                        ink: exercise.difficulty.inkColor
                    )
                    Spacer()
                    Image(systemName: "chevron.right")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundStyle(AorColor.textTertiary)
                }

                HStack(alignment: .top, spacing: 14) {
                    ExerciseAnimationView(exercise: exercise, compact: true, showControls: false)
                        .frame(width: 92, height: 92)

                    VStack(alignment: .leading, spacing: 6) {
                        Text(exercise.thaiName)
                            .font(AorFont.thaiTitle(18, weight: .bold))
                            .foregroundStyle(AorColor.textPrimary)
                            .multilineTextAlignment(.leading)

                        Text(exercise.shortTagline)
                            .font(AorFont.thaiBody(14, weight: .regular))
                            .foregroundStyle(AorColor.textSecondary)
                            .lineLimit(2)
                            .multilineTextAlignment(.leading)
                            .thaiLineSpacing(3)

                        HStack(spacing: 12) {
                            Label(exercise.defaultTarget.thaiSummary, systemImage: "repeat")
                                .foregroundStyle(AorColor.coralAccentDark)
                            Label(exercise.equipment.thaiLabel, systemImage: "hand.raised.fill")
                                .foregroundStyle(AorColor.textSecondary)
                        }
                        .font(AorFont.thaiBody(13, weight: .semibold))
                        .lineLimit(1)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
            }
            .padding(14)
            .aorCard(radius: 18, borderColor: AorColor.borderCard, lineWidth: 1.25)
        }
        .buttonStyle(ScalePressButtonStyle())
    }
}
