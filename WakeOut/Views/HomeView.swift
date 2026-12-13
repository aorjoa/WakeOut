import SwiftUI

struct HomeView: View {
    @Environment(WorkoutStore.self) private var store

    let onSelectProgram: (WorkoutProgram) -> Void
    let onStartProgramDirectly: (WorkoutProgram) -> Void

    private var filteredPrograms: [WorkoutProgram] {
        if store.bodyweightOnly {
            return WorkoutCatalog.allPrograms.filter { !$0.requiresDumbbell }
        }
        return WorkoutCatalog.allPrograms
    }

    var body: some View {
        NavigationStack {
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 24) {
                    headerBar
                    heroCard
                    Trainer3DShowcaseCard()
                    quickFocusRow
                    programsSection
                }
                .padding(.horizontal, 18)
                .padding(.top, 10)
                .padding(.bottom, 96)
            }
            .background(AorColor.canvasBackground.ignoresSafeArea())
            .navigationBarHidden(true)
        }
    }

    // MARK: - Top Brand Header

    private var headerBar: some View {
        HStack(alignment: .center, spacing: 12) {
            ZStack {
                RoundedRectangle(cornerRadius: 13, style: .continuous)
                    .fill(AorColor.coralAccent)
                    .frame(width: 44, height: 44)
                Image(systemName: "bolt.heart.fill")
                    .font(.system(size: 21, weight: .bold))
                    .foregroundStyle(.white)
            }

            VStack(alignment: .leading, spacing: 2) {
                Text("WakeOut")
                    .font(AorFont.display(24, weight: .heavy))
                    .foregroundStyle(AorColor.textPrimary)
                Text("ปั้นแขน & หน้าท้อง ง่ายๆ")
                    .font(AorFont.thaiBody(14, weight: .medium))
                    .foregroundStyle(AorColor.textSecondary)
                    .lineLimit(1)
            }

            Spacer()

            // Streak badge
            HStack(spacing: 5) {
                Image(systemName: "flame.fill")
                    .font(.system(size: 15, weight: .bold))
                    .foregroundStyle(AorColor.coralAccent)
                Text("\(store.currentStreakDays) วัน")
                    .font(AorFont.thaiBody(15, weight: .bold))
                    .foregroundStyle(AorColor.coralAccentDark)
            }
            .padding(.horizontal, 13)
            .padding(.vertical, 8)
            .background(Capsule().fill(AorColor.coralSoft))
        }
    }

    // MARK: - Warm Gradient Hero Card

    private var heroCard: some View {
        let featured = WorkoutCatalog.armAndAbsComboProgram

        return VStack(alignment: .leading, spacing: 16) {
            FlowTagLayout(spacing: 8) {
                PastelPill(
                    text: store.didWorkoutToday ? "วันนี้เล่นครบแล้ว!" : "พร้อมลุยวันนี้",
                    icon: store.didWorkoutToday ? "checkmark.circle.fill" : "sparkles",
                    tint: store.didWorkoutToday ? AorColor.mintTint : AorColor.coralSoft,
                    ink: store.didWorkoutToday ? AorColor.mintInk : AorColor.coralAccentDark
                )

                PastelPill(
                    text: "โค้ช 3D + เสียงไทย",
                    icon: "cube.fill",
                    tint: AorColor.skyTint,
                    ink: AorColor.skyInk
                )
            }

            VStack(alignment: .leading, spacing: 8) {
                Text("ปั้นแขนแน่น + ซิกแพคชัด")
                    .font(AorFont.thaiTitle(26, weight: .bold))
                    .foregroundStyle(AorColor.textPrimary)
                    .thaiLineSpacing(5)

                Text("มีภาพแอนิเมชันสอนทีละจังหวะ พร้อมเสียงโค้ชไทย บอกจุดเกร็งกล้ามเนื้อชัด ทำตามง่าย")
                    .font(AorFont.thaiBody(15.5, weight: .regular))
                    .foregroundStyle(AorColor.textSecondary)
                    .thaiLineSpacing(5)
            }

            // 7-day check strip
            HStack(spacing: 6) {
                ForEach(store.lastSevenDaysStatus, id: \.date) { day in
                    VStack(spacing: 6) {
                        ZStack {
                            Circle()
                                .fill(day.completed ? AorColor.coralAccent : (day.isToday ? AorColor.coralSoft : AorColor.subtleSurface))
                                .frame(width: 34, height: 34)
                            if day.completed {
                                Image(systemName: "checkmark")
                                    .font(.system(size: 13, weight: .bold))
                                    .foregroundStyle(.white)
                            } else if day.isToday {
                                Circle()
                                    .fill(AorColor.coralAccent)
                                    .frame(width: 7, height: 7)
                            }
                        }
                        Text(day.label)
                            .font(AorFont.thaiBody(13, weight: day.isToday ? .bold : .medium))
                            .foregroundStyle(day.isToday ? AorColor.coralAccentDark : AorColor.textSecondary)
                    }
                    .frame(maxWidth: .infinity)
                }
            }
            .padding(.vertical, 10)
            .padding(.horizontal, 6)
            .background(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(.white.opacity(0.9))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .strokeBorder(AorColor.borderSubtle, lineWidth: 1)
            )

            PrimaryCoralButton(
                title: "เริ่มชุดแนะนำ (\(featured.estimatedMinutes) นาที)",
                icon: "play.fill"
            ) {
                onStartProgramDirectly(featured)
            }
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [Color(hex: 0xFFF6F4), Color(hex: 0xFFFFFF), Color(hex: 0xF4FBF7)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
        )
        .overlay(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .strokeBorder(AorColor.coralAccent.opacity(0.24), lineWidth: 1.25)
        )
        .shadow(color: Color(hex: 0x1C1C1E, alpha: 0.04), radius: 6, x: 0, y: 2)
    }

    // MARK: - Focus Quick Cards (Arms vs Abs)

    private var quickFocusRow: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("เลือกโฟกัสกล้ามเนื้อ")
                .font(AorFont.thaiTitle(20, weight: .bold))
                .foregroundStyle(AorColor.textPrimary)

            HStack(spacing: 12) {
                focusShortcutCard(
                    title: "ปั้นกล้ามแขน",
                    subtitle: "หน้าแขน • หลังแขน",
                    countText: "6 ท่า",
                    tint: AorColor.peachTint,
                    ink: AorColor.peachInk,
                    sampleExercise: WorkoutCatalog.bicepCurl
                ) {
                    onSelectProgram(store.bodyweightOnly ? WorkoutCatalog.armBodyweightProgram : WorkoutCatalog.armBuilderProgram)
                }

                focusShortcutCard(
                    title: "ปั้นกล้ามท้อง",
                    subtitle: "ท้องบน • ล่าง • เอว",
                    countText: "6 ท่า",
                    tint: AorColor.skyTint,
                    ink: AorColor.skyInk,
                    sampleExercise: WorkoutCatalog.abCrunch
                ) {
                    onSelectProgram(WorkoutCatalog.absSculptProgram)
                }
            }
        }
    }

    private func focusShortcutCard(
        title: String,
        subtitle: String,
        countText: String,
        tint: Color,
        ink: Color,
        sampleExercise: Exercise,
        action: @escaping () -> Void
    ) -> some View {
        Button {
            Haptic.light()
            action()
        } label: {
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    PastelPill(text: countText, tint: tint, ink: ink)
                    Spacer()
                    Image(systemName: "arrow.up.right")
                        .font(.system(size: 13, weight: .bold))
                        .foregroundStyle(ink)
                        .frame(width: 30, height: 30)
                        .background(Circle().fill(tint.opacity(0.7)))
                }

                ExerciseAnimationView(exercise: sampleExercise, compact: true, showControls: false)
                    .frame(height: 94)

                VStack(alignment: .leading, spacing: 4) {
                    Text(title)
                        .font(AorFont.thaiTitle(18, weight: .bold))
                        .foregroundStyle(AorColor.textPrimary)
                    Text(subtitle)
                        .font(AorFont.thaiBody(13.5, weight: .medium))
                        .foregroundStyle(AorColor.textSecondary)
                        .lineLimit(1)
                }
            }
            .padding(14)
            .aorCard(radius: 18, borderColor: AorColor.borderCard, lineWidth: 1.25)
        }
        .buttonStyle(ScalePressButtonStyle())
    }

    // MARK: - Guided Programs List

    private var programsSection: some View {
        @Bindable var bindableStore = store

        return VStack(alignment: .leading, spacing: 14) {
            HStack(alignment: .center) {
                Text("โปรแกรมฝึกสำเร็จรูป")
                    .font(AorFont.thaiTitle(20, weight: .bold))
                    .foregroundStyle(AorColor.textPrimary)

                Spacer()

                Button {
                    Haptic.light()
                    bindableStore.bodyweightOnly.toggle()
                } label: {
                    HStack(spacing: 6) {
                        Image(systemName: store.bodyweightOnly ? "checkmark.circle.fill" : "circle")
                            .font(.system(size: 15, weight: .semibold))
                        Text("ไม่ใช้ดัมเบล")
                            .font(AorFont.thaiBody(14, weight: .semibold))
                    }
                    .foregroundStyle(store.bodyweightOnly ? AorColor.coralAccentDark : AorColor.textSecondary)
                    .padding(.horizontal, 13)
                    .padding(.vertical, 8)
                    .background(Capsule().fill(store.bodyweightOnly ? AorColor.coralSoft : AorColor.subtleSurface))
                    .overlay(
                        Capsule().strokeBorder(
                            store.bodyweightOnly ? AorColor.coralAccent.opacity(0.45) : .clear,
                            lineWidth: 1
                        )
                    )
                }
                .buttonStyle(.plain)
            }

            VStack(spacing: 14) {
                ForEach(filteredPrograms) { program in
                    ProgramCard(
                        program: program,
                        onTapCard: { onSelectProgram(program) },
                        onTapStart: { onStartProgramDirectly(program) }
                    )
                }
            }
        }
    }
}

private struct ProgramCard: View {
    let program: WorkoutProgram
    let onTapCard: () -> Void
    let onTapStart: () -> Void

    var body: some View {
        Button {
            Haptic.light()
            onTapCard()
        } label: {
            VStack(alignment: .leading, spacing: 14) {
                // Clean full-width top badge row so titles never feel cramped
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

                    Spacer()
                }

                // Visual thumbnail + generous readable text column
                HStack(alignment: .top, spacing: 14) {
                    if let first = program.items.first?.exercise {
                        ExerciseAnimationView(exercise: first, compact: true, showControls: false)
                            .frame(width: 90, height: 90)
                    }

                    VStack(alignment: .leading, spacing: 6) {
                        Text(program.thaiTitle)
                            .font(AorFont.thaiTitle(18.5, weight: .bold))
                            .foregroundStyle(AorColor.textPrimary)
                            .multilineTextAlignment(.leading)
                            .thaiLineSpacing(3)

                        Text(program.subtitleThai)
                            .font(AorFont.thaiBody(14.5, weight: .regular))
                            .foregroundStyle(AorColor.textSecondary)
                            .lineLimit(3)
                            .multilineTextAlignment(.leading)
                            .thaiLineSpacing(4)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }

                Divider().overlay(AorColor.borderSubtle)

                HStack {
                    HStack(spacing: 12) {
                        Label("\(program.estimatedMinutes) นาที", systemImage: "clock.fill")
                        Label("\(program.items.count) ท่า • \(program.totalSets) เซ็ต", systemImage: "repeat")
                    }
                    .font(AorFont.thaiBody(14, weight: .semibold))
                    .foregroundStyle(AorColor.textSecondary)

                    Spacer()

                    Button {
                        Haptic.medium()
                        onTapStart()
                    } label: {
                        HStack(spacing: 6) {
                            Image(systemName: "play.fill")
                                .font(.system(size: 12, weight: .bold))
                            Text("เริ่มเลย")
                                .font(AorFont.thaiBody(15, weight: .bold))
                        }
                        .foregroundStyle(.white)
                        .padding(.horizontal, 18)
                        .padding(.vertical, 10)
                        .background(Capsule().fill(AorColor.coralAccent))
                    }
                    .buttonStyle(ScalePressButtonStyle())
                }
            }
            .padding(16)
            .aorCard(radius: 18, borderColor: AorColor.borderCard, lineWidth: 1.25)
        }
        .buttonStyle(ScalePressButtonStyle())
    }
}
