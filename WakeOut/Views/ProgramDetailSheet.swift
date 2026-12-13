import SwiftUI

struct ProgramDetailSheet: View {
    @Environment(\.dismiss) private var dismiss

    let program: WorkoutProgram
    let onStart: () -> Void
    let onInspectExercise: (Exercise) -> Void

    var body: some View {
        NavigationStack {
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 20) {
                    // Program Header Card
                    VStack(alignment: .leading, spacing: 12) {
                        HStack(spacing: 8) {
                            PastelPill(
                                text: program.badgeThai,
                                tint: program.theme.tintColor,
                                ink: program.theme.inkColor
                            )
                            PastelPill(
                                text: program.difficulty.thaiLabel,
                                tint: program.difficulty.tintColor,
                                ink: program.difficulty.inkColor
                            )
                        }

                        Text(program.thaiTitle)
                            .font(AorFont.thaiTitle(25, weight: .bold))
                            .foregroundStyle(AorColor.textPrimary)
                            .thaiLineSpacing(4)

                        Text(program.subtitleThai)
                            .font(AorFont.thaiBody(15.5, weight: .regular))
                            .foregroundStyle(AorColor.textSecondary)
                            .thaiLineSpacing(5)

                        FlowTagLayout(spacing: 8) {
                            summaryPill(icon: "clock.fill", label: "\(program.estimatedMinutes) นาที")
                            summaryPill(icon: "list.bullet", label: "\(program.items.count) ท่า • \(program.totalSets) เซ็ต")
                            summaryPill(icon: "flame.fill", label: "~\(program.totalCalories) kcal")
                        }
                        .padding(.top, 4)
                    }
                    .padding(18)
                    .aorCard(radius: 20, borderColor: AorColor.borderSubtle, lineWidth: 1)

                    // Exercise List
                    VStack(alignment: .leading, spacing: 12) {
                        HStack {
                            Text("รายการท่าในโปรแกรม")
                                .font(AorFont.thaiTitle(19, weight: .bold))
                                .foregroundStyle(AorColor.textPrimary)
                            Spacer()
                            Text("แตะเพื่อดูวิธีทำ")
                                .font(AorFont.thaiBody(13.5, weight: .medium))
                                .foregroundStyle(AorColor.textTertiary)
                        }

                        VStack(spacing: 12) {
                            ForEach(Array(program.items.enumerated()), id: \.element.id) { index, item in
                                Button {
                                    Haptic.light()
                                    onInspectExercise(item.exercise)
                                } label: {
                                    HStack(spacing: 12) {
                                        Text("\(index + 1)")
                                            .font(AorFont.numeric(15, weight: .bold))
                                            .foregroundStyle(AorColor.coralAccentDark)
                                            .frame(width: 28, height: 28)
                                            .background(Circle().fill(AorColor.coralSoft))

                                        ExerciseAnimationView(exercise: item.exercise, compact: true, showControls: false)
                                            .frame(width: 72, height: 72)

                                        VStack(alignment: .leading, spacing: 4) {
                                            Text(item.exercise.thaiName)
                                                .font(AorFont.thaiTitle(16.5, weight: .bold))
                                                .foregroundStyle(AorColor.textPrimary)
                                                .multilineTextAlignment(.leading)

                                            HStack(spacing: 8) {
                                                Text("\(item.sets) เซ็ต × \(item.target.thaiSummary)")
                                                    .font(AorFont.thaiBody(14.5, weight: .bold))
                                                    .foregroundStyle(AorColor.coralAccent)
                                                Text("• \(item.exercise.category.thaiTitle)")
                                                    .font(AorFont.thaiBody(13.5, weight: .medium))
                                                    .foregroundStyle(AorColor.textSecondary)
                                            }
                                        }

                                        Spacer()

                                        Image(systemName: "info.circle")
                                            .font(.system(size: 18, weight: .semibold))
                                            .foregroundStyle(AorColor.textTertiary)
                                    }
                                    .padding(12)
                                    .aorCard(radius: 16, borderColor: AorColor.borderSubtle, lineWidth: 1)
                                }
                                .buttonStyle(ScalePressButtonStyle())
                            }
                        }
                    }
                }
                .padding(.horizontal, 18)
                .padding(.top, 8)
                .padding(.bottom, 110)
            }
            .background(AorColor.canvasBackground.ignoresSafeArea())
            .safeAreaInset(edge: .bottom) {
                VStack(spacing: 0) {
                    Divider().overlay(AorColor.borderSubtle)
                    PrimaryCoralButton(title: "เริ่มออกกำลังกายเลย", icon: "play.fill") {
                        onStart()
                    }
                    .padding(.horizontal, 18)
                    .padding(.vertical, 12)
                }
                .background(.ultraThinMaterial)
            }
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "xmark")
                            .font(.system(size: 14, weight: .bold))
                            .foregroundStyle(AorColor.textSecondary)
                            .frame(width: 34, height: 34)
                            .background(Circle().fill(AorColor.subtleSurface))
                    }
                }
            }
        }
    }

    private func summaryPill(icon: String, label: String) -> some View {
        HStack(spacing: 6) {
            Image(systemName: icon)
                .font(.system(size: 13, weight: .bold))
                .foregroundStyle(AorColor.coralAccent)
            Text(label)
                .font(AorFont.thaiBody(14, weight: .semibold))
                .foregroundStyle(AorColor.textPrimary)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 7)
        .background(Capsule().fill(AorColor.subtleSurface))
    }
}
