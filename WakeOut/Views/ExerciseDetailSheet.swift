import SwiftUI

struct ExerciseDetailSheet: View {
    @Environment(\.dismiss) private var dismiss

    let exercise: Exercise
    var onPracticeSingle: (() -> Void)? = nil

    @State private var isReadingAloud: Bool = false

    var body: some View {
        NavigationStack {
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 20) {
                    // Header Badges + Title
                    VStack(alignment: .leading, spacing: 10) {
                        FlowTagLayout(spacing: 8) {
                            PastelPill(
                                text: exercise.category.thaiTitle,
                                icon: exercise.category.sfSymbol,
                                tint: exercise.category.tintColor,
                                ink: exercise.category.inkColor
                            )
                            PastelPill(
                                text: exercise.difficulty.thaiLabel,
                                tint: exercise.difficulty.tintColor,
                                ink: exercise.difficulty.inkColor
                            )
                            PastelPill(
                                text: exercise.equipment.thaiLabel,
                                tint: AorColor.subtleSurface,
                                ink: AorColor.textSecondary
                            )
                        }

                        Text(exercise.thaiName)
                            .font(AorFont.thaiTitle(26, weight: .bold))
                            .foregroundStyle(AorColor.textPrimary)
                            .thaiLineSpacing(4)

                        Text("\(exercise.englishName) • \(exercise.shortTagline)")
                            .font(AorFont.thaiBody(15.5, weight: .regular))
                            .foregroundStyle(AorColor.textSecondary)
                            .thaiLineSpacing(5)
                    }

                    // Large Interactive 3D Animated Visualizer
                    ExerciseAnimationView(exercise: exercise, compact: false, showControls: true)
                        .frame(height: 290)

                    // Breathing guide + Listen in Thai button
                    HStack(spacing: 12) {
                        ZStack {
                            Circle()
                                .fill(AorColor.skyTint)
                                .frame(width: 40, height: 40)
                            Image(systemName: "wind")
                                .font(.system(size: 18, weight: .bold))
                                .foregroundStyle(AorColor.skyInk)
                        }

                        VStack(alignment: .leading, spacing: 3) {
                            Text("จังหวะหายใจที่ถูกต้อง")
                                .font(AorFont.thaiBody(13.5, weight: .semibold))
                                .foregroundStyle(AorColor.skyInk)
                            Text(exercise.phaseCue.breathingCue)
                                .font(AorFont.thaiBody(15.5, weight: .bold))
                                .foregroundStyle(AorColor.textPrimary)
                                .thaiLineSpacing(3)
                        }

                        Spacer(minLength: 4)

                        Button {
                            Haptic.light()
                            toggleReadAloud()
                        } label: {
                            HStack(spacing: 5) {
                                Image(systemName: isReadingAloud ? "stop.fill" : "speaker.wave.2.fill")
                                    .font(.system(size: 14, weight: .bold))
                                Text(isReadingAloud ? "หยุด" : "ฟังเสียง")
                                    .font(AorFont.thaiBody(13.5, weight: .bold))
                            }
                            .foregroundStyle(.white)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 9)
                            .background(Capsule().fill(isReadingAloud ? AorColor.textPrimary : AorColor.coralAccent))
                        }
                        .buttonStyle(ScalePressButtonStyle())
                    }
                    .padding(14)
                    .background(
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .fill(AorColor.skyTint.opacity(0.45))
                    )

                    // Quick prescription metrics
                    HStack(spacing: 10) {
                        metricTile(title: "เป้าหมาย", value: exercise.defaultTarget.thaiSummary)
                        metricTile(title: "แนะนำ", value: "\(exercise.recommendedSets) เซ็ต")
                        metricTile(title: "พักระหว่างเซ็ต", value: "\(exercise.restSeconds) วิ")
                    }

                    // Visual Anatomical Muscle Map
                    MuscleBodyMapView(
                        primaryMuscles: exercise.primaryMuscles,
                        secondaryMuscles: exercise.secondaryMuscles
                    )

                    // 3 Easy Visual Steps in Thai
                    VStack(alignment: .leading, spacing: 14) {
                        Text("วิธีทำง่ายๆ 3 ขั้นตอน")
                            .font(AorFont.thaiTitle(19, weight: .bold))
                            .foregroundStyle(AorColor.textPrimary)

                        VStack(alignment: .leading, spacing: 14) {
                            ForEach(Array(exercise.stepsThai.enumerated()), id: \.offset) { index, step in
                                HStack(alignment: .top, spacing: 13) {
                                    Text("\(index + 1)")
                                        .font(AorFont.numeric(15, weight: .bold))
                                        .foregroundStyle(.white)
                                        .frame(width: 30, height: 30)
                                        .background(Circle().fill(AorColor.coralAccent))
                                        .padding(.top, 2)

                                    Text(step)
                                        .font(AorFont.thaiBody(16, weight: .regular))
                                        .foregroundStyle(AorColor.textPrimary)
                                        .thaiLineSpacing(6)
                                        .fixedSize(horizontal: false, vertical: true)
                                }
                            }
                        }
                    }
                    .padding(18)
                    .aorCard(radius: 18, borderColor: AorColor.borderSubtle, lineWidth: 1)

                    // Pro Tip Card (Mint Tint + Ink)
                    HStack(alignment: .top, spacing: 13) {
                        Image(systemName: "lightbulb.fill")
                            .font(.system(size: 20))
                            .foregroundStyle(AorColor.mintInk)
                            .padding(.top, 2)

                        VStack(alignment: .leading, spacing: 5) {
                            Text("เคล็ดลับเห็นผลไว")
                                .font(AorFont.thaiTitle(16.5, weight: .bold))
                                .foregroundStyle(AorColor.mintInk)
                            Text(exercise.proTipThai)
                                .font(AorFont.thaiBody(15.5, weight: .regular))
                                .foregroundStyle(AorColor.mintInk.opacity(0.94))
                                .thaiLineSpacing(6)
                        }
                    }
                    .padding(16)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .fill(AorColor.mintTint.opacity(0.68))
                    )

                    // Common Mistake Card (Peach Tint + Ink)
                    HStack(alignment: .top, spacing: 13) {
                        Image(systemName: "exclamationmark.triangle.fill")
                            .font(.system(size: 19))
                            .foregroundStyle(AorColor.peachInk)
                            .padding(.top, 2)

                        VStack(alignment: .leading, spacing: 5) {
                            Text("ข้อควรระวัง (ป้องกันบาดเจ็บ)")
                                .font(AorFont.thaiTitle(16.5, weight: .bold))
                                .foregroundStyle(AorColor.peachInk)
                            Text(exercise.avoidMistakeThai)
                                .font(AorFont.thaiBody(15.5, weight: .regular))
                                .foregroundStyle(AorColor.peachInk.opacity(0.94))
                                .thaiLineSpacing(6)
                        }
                    }
                    .padding(16)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .fill(AorColor.peachTint.opacity(0.68))
                    )
                }
                .padding(.horizontal, 18)
                .padding(.top, 8)
                .padding(.bottom, 110)
            }
            .background(AorColor.canvasBackground.ignoresSafeArea())
            .onDisappear {
                if isReadingAloud {
                    ThaiVoiceCoach.shared.stop()
                    isReadingAloud = false
                }
            }
            .safeAreaInset(edge: .bottom) {
                if let onPracticeSingle {
                    VStack(spacing: 0) {
                        Divider().overlay(AorColor.borderSubtle)
                        PrimaryCoralButton(title: "ลองฝึกท่านี้เลย", icon: "play.fill") {
                            ThaiVoiceCoach.shared.stop()
                            onPracticeSingle()
                        }
                        .padding(.horizontal, 18)
                        .padding(.vertical, 12)
                    }
                    .background(.ultraThinMaterial)
                }
            }
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        ThaiVoiceCoach.shared.stop()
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

    private func toggleReadAloud() {
        if isReadingAloud {
            ThaiVoiceCoach.shared.stop()
            isReadingAloud = false
        } else {
            isReadingAloud = true
            ThaiVoiceCoach.shared.playVoice(.exerciseGuide(exerciseId: exercise.id), enabled: true) { _ in
                isReadingAloud = false
            }
        }
    }

    private func metricTile(title: String, value: String) -> some View {
        VStack(spacing: 4) {
            Text(title)
                .font(AorFont.thaiBody(13, weight: .medium))
                .foregroundStyle(AorColor.textSecondary)
            Text(value)
                .font(AorFont.thaiTitle(17, weight: .bold))
                .foregroundStyle(AorColor.textPrimary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 13)
        .aorCard(radius: 14, borderColor: AorColor.borderSubtle, lineWidth: 1)
    }
}
