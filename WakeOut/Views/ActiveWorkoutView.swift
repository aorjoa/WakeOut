import Combine
import SwiftUI

enum WorkoutPlayerPhase {
    case demonstrating
    case preparing(secondsRemaining: Int)
    case activeExercise
    case resting(secondsRemaining: Int, totalRest: Int, isBetweenSets: Bool)
    case completed
}

struct ActiveWorkoutView: View {
    @Environment(WorkoutStore.self) private var store

    let program: WorkoutProgram
    let onExit: () -> Void

    @State private var currentIndex: Int = 0
    @State private var currentSet: Int = 1
    @State private var phase: WorkoutPlayerPhase = .activeExercise
    @State private var exerciseSecondsRemaining: Int = 0
    @State private var exerciseTotalSeconds: Int = 30
    @State private var completedReps: Int = 0
    @State private var isFirstHalfPhase: Bool = true
    @State private var phaseResetToken: Int = 0
    @State private var isPaused: Bool = false
    @State private var elapsedSessionSeconds: Int = 0
    @State private var completedSetsCount: Int = 0
    @State private var completedExercisesCount: Int = 0
    @State private var completedArmsCount: Int = 0
    @State private var completedAbsCount: Int = 0
    @State private var completedCalories: Int = 0
    @State private var showExitConfirm: Bool = false
    @State private var showGuideSheet: Bool = false
    @State private var didSaveSession: Bool = false
    @State private var isCompletingRepTransition: Bool = false

    private let ticker = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

    private var currentItem: ProgramExerciseItem {
        program.items[min(currentIndex, max(0, program.items.count - 1))]
    }

    private var nextItem: ProgramExerciseItem? {
        let next = currentIndex + 1
        return next < program.items.count ? program.items[next] : nil
    }

    private var hasMoreSetsInCurrentExercise: Bool {
        currentSet < currentItem.sets
    }

    private var isRepExercise: Bool {
        if case .reps = currentItem.target { return true }
        return false
    }

    private var isAutoCountingRepsNow: Bool {
        if case .activeExercise = phase, isRepExercise, store.autoPaceEnabled, !isPaused {
            return true
        }
        return false
    }

    var body: some View {
        ZStack {
            AorColor.canvasBackground.ignoresSafeArea()

            switch phase {
            case .demonstrating:
                activeExerciseContent(isDemonstrating: true, preparingRemaining: nil)
            case .preparing(let prepRemaining):
                activeExerciseContent(isDemonstrating: false, preparingRemaining: prepRemaining)
            case .activeExercise:
                activeExerciseContent(isDemonstrating: false, preparingRemaining: nil)
            case .resting(let remaining, let total, let isBetweenSets):
                restingContent(remaining: remaining, total: total, isBetweenSets: isBetweenSets)
            case .completed:
                completedContent
            }
        }
        .onAppear {
            ThaiVoiceCoach.shared.configureAudioSession()
            setupExercise(at: 0, setNumber: 1, playFullDemo: true)
        }
        .onDisappear {
            ThaiVoiceCoach.shared.stop()
        }
        .onReceive(ticker) { _ in
            handleTick()
        }
        .alert("หยุดการฝึกชั่วคราว?", isPresented: $showExitConfirm) {
            Button("ฝึกต่อ", role: .cancel) {}
            Button("ออกจากการฝึก", role: .destructive) {
                ThaiVoiceCoach.shared.stop()
                onExit()
            }
        } message: {
            Text("คุณกำลังทำได้ดีเลย หากออกตอนนี้ความคืบหน้าของรอบนี้จะไม่ถูกบันทึก")
        }
        .sheet(isPresented: $showGuideSheet, onDismiss: {
            isPaused = false
        }) {
            ExerciseDetailSheet(exercise: currentItem.exercise)
                .presentationDragIndicator(.visible)
        }
    }

    // MARK: - Top Control Bar (Shows BOTH Exercise X/Y AND Set S/N!)

    private var topBar: some View {
        @Bindable var bindableStore = store

        return VStack(spacing: 10) {
            HStack(spacing: 10) {
                Button {
                    Haptic.light()
                    showExitConfirm = true
                } label: {
                    Image(systemName: "xmark")
                        .font(.system(size: 16, weight: .bold))
                        .foregroundStyle(AorColor.textPrimary)
                        .frame(width: 40, height: 40)
                        .background(Circle().fill(.white))
                        .overlay(Circle().strokeBorder(AorColor.borderSubtle, lineWidth: 1))
                }

                Spacer()

                HStack(spacing: 8) {
                    Text("ท่าที่ \(currentIndex + 1)/\(program.items.count)")
                        .font(AorFont.thaiBody(14.5, weight: .bold))
                        .foregroundStyle(AorColor.textPrimary)

                    Text("•")
                        .foregroundStyle(AorColor.textTertiary)

                    Text("เซ็ต \(currentSet)/\(currentItem.sets)")
                        .font(AorFont.thaiBody(14.5, weight: .bold))
                        .foregroundStyle(AorColor.coralAccentDark)
                }
                .padding(.horizontal, 14)
                .padding(.vertical, 8)
                .background(Capsule().fill(.white))
                .overlay(Capsule().strokeBorder(AorColor.borderSubtle, lineWidth: 1))

                Spacer()

                Button {
                    Haptic.light()
                    bindableStore.voiceCoachEnabled.toggle()
                    if store.voiceCoachEnabled {
                        ThaiVoiceCoach.shared.playCue(.startExercise, enabled: true)
                        ThaiVoiceCoach.shared.playVoice(.coachEnabled, enabled: true)
                    } else {
                        ThaiVoiceCoach.shared.stop()
                        if case .demonstrating = phase {
                            beginActivePhaseNow()
                        }
                    }
                } label: {
                    HStack(spacing: 5) {
                        Image(systemName: store.voiceCoachEnabled ? "speaker.wave.2.fill" : "speaker.slash.fill")
                            .font(.system(size: 15, weight: .bold))
                        Text(store.voiceCoachEnabled ? "เสียงเปิด" : "ปิดเสียง")
                            .font(AorFont.thaiBody(13, weight: .bold))
                    }
                    .foregroundStyle(store.voiceCoachEnabled ? AorColor.coralAccentDark : AorColor.textTertiary)
                    .padding(.horizontal, 12)
                    .frame(height: 40)
                    .background(Capsule().fill(store.voiceCoachEnabled ? AorColor.coralSoft : .white))
                    .overlay(
                        Capsule().strokeBorder(
                            store.voiceCoachEnabled ? AorColor.coralAccent.opacity(0.4) : AorColor.borderSubtle,
                            lineWidth: 1
                        )
                    )
                }
            }

            // Overall Exercise Progress Bar
            HStack(spacing: 6) {
                ForEach(0..<program.items.count, id: \.self) { idx in
                    Capsule()
                        .fill(idx < currentIndex ? AorColor.successGreen : (idx == currentIndex ? AorColor.coralAccent : AorColor.borderSubtle))
                        .frame(height: 6)
                }
            }
        }
    }

    // MARK: - Active / Demo / Preparing Exercise Screen

    private func activeExerciseContent(isDemonstrating: Bool, preparingRemaining: Int?) -> some View {
        let exercise = currentItem.exercise
        let syncedCycle: Double?
        if isDemonstrating {
            syncedCycle = 3.2
        } else if isRepExercise && store.autoPaceEnabled {
            syncedCycle = store.paceTempo.secondsPerRep
        } else {
            syncedCycle = nil
        }

        return VStack(spacing: 0) {
            topBar
                .padding(.horizontal, 18)
                .padding(.top, 10)
                .padding(.bottom, 10)

            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 14) {
                    // Exercise Title, Set Pills & Quick Guide Button
                    HStack(alignment: .top, spacing: 10) {
                        VStack(alignment: .leading, spacing: 6) {
                            FlowTagLayout(spacing: 6) {
                                PastelPill(
                                    text: "เซ็ตที่ \(currentSet) / \(currentItem.sets)",
                                    icon: "repeat",
                                    tint: AorColor.coralSoft,
                                    ink: AorColor.coralAccentDark
                                )
                                PastelPill(
                                    text: exercise.category.thaiTitle,
                                    tint: exercise.category.tintColor,
                                    ink: exercise.category.inkColor
                                )
                                if let firstMuscle = exercise.primaryMuscles.first {
                                    PastelPill(
                                        text: "เน้น \(firstMuscle.shortThaiName)",
                                        tint: AorColor.lavenderTint,
                                        ink: AorColor.lavenderInk
                                    )
                                }
                            }

                            Text(exercise.thaiName)
                                .font(AorFont.thaiTitle(25, weight: .bold))
                                .foregroundStyle(AorColor.textPrimary)
                                .thaiLineSpacing(3)
                        }

                        Spacer(minLength: 4)

                        Button {
                            Haptic.light()
                            isPaused = true
                            showGuideSheet = true
                        } label: {
                            HStack(spacing: 5) {
                                Image(systemName: "questionmark.circle.fill")
                                    .font(.system(size: 16))
                                Text("วิธีทำ")
                                    .font(AorFont.thaiBody(14.5, weight: .bold))
                            }
                            .foregroundStyle(AorColor.skyInk)
                            .padding(.horizontal, 14)
                            .padding(.vertical, 10)
                            .background(Capsule().fill(AorColor.skyTint))
                        }
                        .buttonStyle(ScalePressButtonStyle())
                    }

                    // Live 3D Visual Exercise Animator (locked 1:1 with Auto-Pace rep counting!)
                    ExerciseAnimationView(
                        exercise: exercise,
                        compact: false,
                        showControls: true,
                        externalPaused: isPaused,
                        customCycleDuration: syncedCycle,
                        phaseResetToken: phaseResetToken,
                        onPhaseBeat: { firstHalf in
                            handlePhaseBeat(isFirstHalf: firstHalf)
                        },
                        onRepCompleted: {
                            handleAutoRepCompleted()
                        }
                    )
                    .frame(height: 255)

                    // Breathing Reminder Banner (matches voice narration!)
                    HStack(spacing: 9) {
                        Image(systemName: "wind")
                            .font(.system(size: 16, weight: .bold))
                            .foregroundStyle(AorColor.skyInk)
                        Text(exercise.phaseCue.breathingCue)
                            .font(AorFont.thaiBody(14.5, weight: .bold))
                            .foregroundStyle(AorColor.skyInk)
                            .multilineTextAlignment(.leading)
                        Spacer(minLength: 0)
                    }
                    .padding(.vertical, 10)
                    .padding(.horizontal, 14)
                    .background(
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .fill(AorColor.skyTint.opacity(0.55))
                    )
                }
                .padding(.horizontal, 18)
                .padding(.bottom, 12)
            }

            // Docked bottom action area
            VStack(spacing: 0) {
                Divider().overlay(AorColor.borderSubtle)
                Group {
                    if isDemonstrating {
                        demonstratingControlsSection(exercise: exercise)
                    } else if let prepRemaining = preparingRemaining {
                        preparingControlsSection(secondsRemaining: prepRemaining)
                    } else {
                        switch currentItem.target {
                        case .duration:
                            timerControlsSection
                        case .reps(let count):
                            repsControlsSection(count: count)
                        }
                    }
                }
                .padding(.horizontal, 18)
                .padding(.top, 14)
                .padding(.bottom, 18)
            }
            .background(AorColor.cardSurface)
        }
    }

    // MARK: - Coach Demo & Rhythm Explanation Dock (100% Matching Gemini Voice Script!)

    private func demonstratingControlsSection(exercise: Exercise) -> some View {
        VStack(spacing: 14) {
            HStack(spacing: 14) {
                ZStack {
                    Circle()
                        .fill(AorColor.coralSoft)
                        .frame(width: 68, height: 68)
                    Image(systemName: "waveform.circle.fill")
                        .font(.system(size: 36, weight: .bold))
                        .foregroundStyle(AorColor.coralAccent)
                        .symbolEffect(.pulse, options: .repeating)
                }

                VStack(alignment: .leading, spacing: 5) {
                    PastelPill(
                        text: "โค้ชกำลังอธิบายจังหวะ 1 รอบ",
                        icon: "speaker.wave.2.fill",
                        tint: AorColor.lavenderTint,
                        ink: AorColor.lavenderInk
                    )
                    Text(exercise.phaseCue.demoSummaryThai)
                        .font(AorFont.thaiTitle(15, weight: .bold))
                        .foregroundStyle(AorColor.textPrimary)
                        .thaiLineSpacing(3)
                    Text("ฟังจบแล้วจะเริ่มนับเซ็ตที่ \(currentSet)/\(currentItem.sets) อัตโนมัติ")
                        .font(AorFont.thaiBody(13.5, weight: .medium))
                        .foregroundStyle(AorColor.textSecondary)
                }
                Spacer(minLength: 0)
            }

            PrimaryCoralButton(title: "เข้าใจแล้ว เริ่มนับเลย!", icon: "play.fill") {
                ThaiVoiceCoach.shared.stop()
                beginActivePhaseNow()
            }
        }
    }

    // MARK: - Preparing 3-2-1 Ready Dock

    private func preparingControlsSection(secondsRemaining: Int) -> some View {
        VStack(spacing: 14) {
            HStack(spacing: 16) {
                ZStack {
                    Circle()
                        .fill(AorColor.coralSoft)
                        .frame(width: 80, height: 80)
                    Circle()
                        .stroke(AorColor.coralAccent, lineWidth: 5)
                        .frame(width: 80, height: 80)
                    Text("\(secondsRemaining)")
                        .font(AorFont.numeric(38, weight: .heavy))
                        .foregroundStyle(AorColor.coralAccentDark)
                }

                VStack(alignment: .leading, spacing: 5) {
                    PastelPill(
                        text: "เตรียมลุยเซ็ตที่ \(currentSet) / \(currentItem.sets)",
                        icon: "figure.stand",
                        tint: AorColor.lavenderTint,
                        ink: AorColor.lavenderInk
                    )
                    Text(currentItem.exercise.phaseCue.demoSummaryThai)
                        .font(AorFont.thaiBody(14.5, weight: .bold))
                        .foregroundStyle(AorColor.textPrimary)
                        .thaiLineSpacing(3)
                }
                Spacer(minLength: 0)
            }

            PrimaryCoralButton(title: "พร้อมแล้ว เริ่มทันที!", icon: "play.fill") {
                beginActivePhaseNow()
            }
        }
    }

    // MARK: - Timed Exercise Dock

    private var timerControlsSection: some View {
        let progress = exerciseTotalSeconds > 0
            ? Double(exerciseSecondsRemaining) / Double(exerciseTotalSeconds)
            : 0

        return VStack(spacing: 14) {
            HStack(spacing: 18) {
                ZStack {
                    Circle()
                        .stroke(AorColor.subtleSurface, lineWidth: 11)
                        .frame(width: 104, height: 104)

                    Circle()
                        .trim(from: 0, to: CGFloat(progress))
                        .stroke(
                            AorColor.coralAccent,
                            style: StrokeStyle(lineWidth: 11, lineCap: .round)
                        )
                        .rotationEffect(.degrees(-90))
                        .frame(width: 104, height: 104)
                        .animation(.linear(duration: 0.9), value: exerciseSecondsRemaining)

                    Text(formattedTime(exerciseSecondsRemaining))
                        .font(AorFont.numeric(26, weight: .heavy))
                        .foregroundStyle(AorColor.textPrimary)
                }

                VStack(alignment: .leading, spacing: 6) {
                    Text(isPaused ? "หยุดชั่วคราว" : "เซ็ตที่ \(currentSet)/\(currentItem.sets) • เกร็งค้างไว้!")
                        .font(AorFont.thaiTitle(18.5, weight: .bold))
                        .foregroundStyle(AorColor.coralAccent)
                    Text(hasMoreSetsInCurrentExercise ? "ครบเวลาแล้วจะพักก่อนลุยเซ็ตถัดไป" : "เซ็ตสุดท้ายของท่านี้แล้ว สู้ๆ!")
                        .font(AorFont.thaiBody(14, weight: .medium))
                        .foregroundStyle(AorColor.textSecondary)
                        .thaiLineSpacing(3)
                }
                Spacer(minLength: 0)
            }

            HStack(spacing: 12) {
                SecondaryOutlineButton(
                    title: isPaused ? "เล่นต่อ" : "หยุดพัก",
                    icon: isPaused ? "play.fill" : "pause.fill"
                ) {
                    isPaused.toggle()
                }

                PrimaryCoralButton(title: "จบเซ็ตนี้ ✓", icon: "checkmark") {
                    completeCurrentSet()
                }
            }
        }
    }

    // MARK: - Rep Exercise Dock (Auto-Pace Counter + Tempo Picker + Manual Fallback)

    private func repsControlsSection(count: Int) -> some View {
        @Bindable var bindableStore = store

        return VStack(spacing: 12) {
            HStack(spacing: 8) {
                Button {
                    Haptic.light()
                    bindableStore.autoPaceEnabled.toggle()
                    if store.autoPaceEnabled {
                        phaseResetToken += 1
                    }
                } label: {
                    HStack(spacing: 5) {
                        Image(systemName: store.autoPaceEnabled ? "metronome.fill" : "hand.tap.fill")
                            .font(.system(size: 13, weight: .bold))
                        Text(store.autoPaceEnabled ? "ช่วยนับจังหวะ" : "โหมดนับเอง")
                            .font(AorFont.thaiBody(13.5, weight: .bold))
                    }
                    .foregroundStyle(store.autoPaceEnabled ? AorColor.coralAccentDark : AorColor.textSecondary)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 7)
                    .background(Capsule().fill(store.autoPaceEnabled ? AorColor.coralSoft : AorColor.subtleSurface))
                    .overlay(
                        Capsule().strokeBorder(
                            store.autoPaceEnabled ? AorColor.coralAccent.opacity(0.45) : .clear,
                            lineWidth: 1
                        )
                    )
                }
                .buttonStyle(.plain)

                Spacer()

                if store.autoPaceEnabled {
                    HStack(spacing: 4) {
                        ForEach(PaceTempo.allCases) { tempo in
                            let selected = (store.paceTempo == tempo)
                            Button {
                                Haptic.light()
                                bindableStore.paceTempo = tempo
                            } label: {
                                Text(tempo.thaiLabel)
                                    .font(AorFont.thaiBody(13, weight: .bold))
                                    .foregroundStyle(selected ? .white : AorColor.textSecondary)
                                    .padding(.horizontal, 11)
                                    .padding(.vertical, 6)
                                    .background(Capsule().fill(selected ? AorColor.coralAccent : .clear))
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(3)
                    .background(Capsule().fill(AorColor.subtleSurface))
                }
            }

            if store.autoPaceEnabled {
                let repProgress = count > 0 ? min(1.0, Double(completedReps) / Double(count)) : 0
                let liveCueText = isPaused
                    ? "หยุดชั่วคราว"
                    : (isFirstHalfPhase ? currentItem.exercise.phaseCue.firstHalfPhase : currentItem.exercise.phaseCue.secondHalfPhase)

                HStack(spacing: 16) {
                    ZStack {
                        Circle()
                            .stroke(AorColor.subtleSurface, lineWidth: 10)
                            .frame(width: 96, height: 96)

                        Circle()
                            .trim(from: 0, to: CGFloat(repProgress))
                            .stroke(
                                AorColor.coralAccent,
                                style: StrokeStyle(lineWidth: 10, lineCap: .round)
                            )
                            .rotationEffect(.degrees(-90))
                            .frame(width: 96, height: 96)
                            .animation(.spring(response: 0.35, dampingFraction: 0.8), value: completedReps)

                        VStack(spacing: 0) {
                            Text("\(completedReps)")
                                .font(AorFont.numeric(32, weight: .heavy))
                                .foregroundStyle(AorColor.coralAccent)
                            Text("/ \(count) ครั้ง")
                                .font(AorFont.thaiBody(12.5, weight: .bold))
                                .foregroundStyle(AorColor.textSecondary)
                        }
                    }

                    VStack(alignment: .leading, spacing: 6) {
                        HStack(spacing: 7) {
                            Circle()
                                .fill(isPaused ? AorColor.textTertiary : (isFirstHalfPhase ? AorColor.skyInk : AorColor.coralAccent))
                                .frame(width: 10, height: 10)
                                .scaleEffect(!isFirstHalfPhase && !isPaused ? 1.25 : 0.9)
                                .animation(.easeInOut(duration: 0.25), value: isFirstHalfPhase)
                            Text(liveCueText)
                                .font(AorFont.thaiTitle(16, weight: .bold))
                                .foregroundStyle(isPaused ? AorColor.textSecondary : (isFirstHalfPhase ? AorColor.skyInk : AorColor.coralAccentDark))
                                .lineLimit(2)
                        }

                        Text(
                            hasMoreSetsInCurrentExercise
                                ? "เซ็ตที่ \(currentSet)/\(currentItem.sets) • ครบ \(count) ครั้งจะบอกพักก่อนลุยเซ็ตต่อไป"
                                : "เซ็ตสุดท้าย (\(currentSet)/\(currentItem.sets)) • ครบแล้วจะไปท่าถัดไป"
                        )
                        .font(AorFont.thaiBody(13, weight: .medium))
                        .foregroundStyle(AorColor.textSecondary)
                        .thaiLineSpacing(3)
                    }
                    Spacer(minLength: 0)
                }

                HStack(spacing: 12) {
                    SecondaryOutlineButton(
                        title: isPaused ? "เล่นต่อ" : "หยุดชั่วคราว",
                        icon: isPaused ? "play.fill" : "pause.fill"
                    ) {
                        isPaused.toggle()
                    }

                    PrimaryCoralButton(title: "จบเซ็ตนี้ ✓", icon: "checkmark") {
                        completeCurrentSet()
                    }
                }
            } else {
                HStack(alignment: .firstTextBaseline, spacing: 8) {
                    Text("เซ็ต \(currentSet)/\(currentItem.sets) • เป้าหมาย")
                        .font(AorFont.thaiBody(15.5, weight: .semibold))
                        .foregroundStyle(AorColor.textSecondary)
                    Text("\(count)")
                        .font(AorFont.numeric(44, weight: .heavy))
                        .foregroundStyle(AorColor.textPrimary)
                    Text("ครั้ง")
                        .font(AorFont.thaiTitle(22, weight: .bold))
                        .foregroundStyle(AorColor.coralAccent)
                }

                PrimaryCoralButton(title: "จบเซ็ตที่ \(currentSet) ✓", icon: "checkmark.circle.fill") {
                    completeCurrentSet()
                }

                if nextItem != nil {
                    Button {
                        Haptic.light()
                        skipToNextExercise()
                    } label: {
                        Text("ข้ามไปท่าถัดไป")
                            .font(AorFont.thaiBody(14.5, weight: .semibold))
                            .foregroundStyle(AorColor.textSecondary)
                            .padding(.vertical, 2)
                    }
                }
            }
        }
    }

    // MARK: - Rest Screen (Clearly Distinguishes Rest Between Sets vs Rest Before Next Exercise!)

    private func restingContent(remaining: Int, total: Int, isBetweenSets: Bool) -> some View {
        let progress = total > 0 ? Double(remaining) / Double(total) : 0
        let previewItem: ProgramExerciseItem? = isBetweenSets ? currentItem : nextItem

        return VStack(spacing: 20) {
            topBar

            Spacer()

            VStack(spacing: 14) {
                PastelPill(
                    text: isBetweenSets
                        ? "พักระหว่างเซ็ต • เตรียมเซ็ตที่ \(currentSet + 1)/\(currentItem.sets)"
                        : "จบครบ \(currentItem.sets) เซ็ตแล้ว! พักเตรียมท่าใหม่",
                    icon: "lungs.fill",
                    tint: AorColor.mintTint,
                    ink: AorColor.mintInk
                )

                ZStack {
                    Circle()
                        .stroke(AorColor.borderSubtle, lineWidth: 13)
                        .frame(width: 170, height: 170)

                    Circle()
                        .trim(from: 0, to: CGFloat(progress))
                        .stroke(
                            AorColor.mintInk,
                            style: StrokeStyle(lineWidth: 13, lineCap: .round)
                        )
                        .rotationEffect(.degrees(-90))
                        .frame(width: 170, height: 170)
                        .animation(.linear(duration: 0.9), value: remaining)

                    VStack(spacing: 2) {
                        Text("\(remaining)")
                            .font(AorFont.numeric(56, weight: .heavy))
                            .foregroundStyle(AorColor.textPrimary)
                        Text("วินาที")
                            .font(AorFont.thaiBody(16, weight: .semibold))
                            .foregroundStyle(AorColor.textSecondary)
                    }
                }
            }

            if let upcoming = previewItem {
                VStack(alignment: .leading, spacing: 12) {
                    Text(
                        isBetweenSets
                            ? "เซ็ตถัดไป (ท่าเดิม • เซ็ตที่ \(currentSet + 1) จาก \(currentItem.sets))"
                            : "ท่าถัดไป (เซ็ตที่ 1 จาก \(upcoming.sets) เซ็ต)"
                    )
                    .font(AorFont.thaiBody(14.5, weight: .bold))
                    .foregroundStyle(AorColor.textSecondary)

                    HStack(spacing: 14) {
                        ExerciseAnimationView(exercise: upcoming.exercise, compact: true, showControls: false)
                            .frame(width: 86, height: 86)

                        VStack(alignment: .leading, spacing: 5) {
                            Text(upcoming.exercise.thaiName)
                                .font(AorFont.thaiTitle(18.5, weight: .bold))
                                .foregroundStyle(AorColor.textPrimary)
                            Text(upcoming.target.thaiSummary)
                                .font(AorFont.thaiBody(16, weight: .bold))
                                .foregroundStyle(AorColor.coralAccent)
                            Text(upcoming.exercise.phaseCue.demoSummaryThai)
                                .font(AorFont.thaiBody(13.5, weight: .regular))
                                .foregroundStyle(AorColor.textSecondary)
                                .lineLimit(2)
                        }
                        Spacer(minLength: 0)
                    }
                }
                .padding(16)
                .aorCard(radius: 18, borderColor: AorColor.borderCard, lineWidth: 1.25)
            }

            Spacer()

            HStack(spacing: 12) {
                SecondaryOutlineButton(title: "+15 วินาที", icon: "plus") {
                    phase = .resting(
                        secondsRemaining: remaining + 15,
                        totalRest: max(total, remaining + 15),
                        isBetweenSets: isBetweenSets
                    )
                }

                PrimaryCoralButton(title: "ข้ามพัก ลุยต่อ!", icon: "forward.fill") {
                    advanceAfterRest(wasBetweenSets: isBetweenSets)
                }
            }
        }
        .padding(.horizontal, 18)
        .padding(.top, 10)
        .padding(.bottom, 22)
    }

    // MARK: - Celebration Complete Screen

    private var completedContent: some View {
        VStack(spacing: 24) {
            Spacer()

            ZStack {
                Circle()
                    .fill(AorColor.mintTint)
                    .frame(width: 124, height: 124)
                Circle()
                    .fill(AorColor.successGreen)
                    .frame(width: 90, height: 90)
                Image(systemName: "trophy.fill")
                    .font(.system(size: 40, weight: .bold))
                    .foregroundStyle(.white)
            }

            VStack(spacing: 10) {
                Text("เก่งมาก! จบครบทุกเซ็ตแล้ว")
                    .font(AorFont.thaiTitle(27, weight: .bold))
                    .foregroundStyle(AorColor.textPrimary)
                Text(program.thaiTitle)
                    .font(AorFont.thaiBody(17, weight: .medium))
                    .foregroundStyle(AorColor.textSecondary)
                    .multilineTextAlignment(.center)
            }

            HStack(spacing: 10) {
                completionStatBox(
                    value: "\(max(1, Int((Double(elapsedSessionSeconds) / 60.0).rounded()))) นาที",
                    label: "เวลาที่ใช้",
                    tint: AorColor.coralSoft,
                    ink: AorColor.coralAccentDark
                )
                completionStatBox(
                    value: "\(completedSetsCount) เซ็ต",
                    label: "\(completedExercisesCount) ท่าครบ",
                    tint: AorColor.mintTint,
                    ink: AorColor.mintInk
                )
                completionStatBox(
                    value: "~\(max(12, completedCalories))",
                    label: "แคลอรี่",
                    tint: AorColor.peachTint,
                    ink: AorColor.peachInk
                )
            }

            Spacer()

            PrimaryCoralButton(title: "เสร็จสิ้นและกลับหน้าหลัก", icon: "checkmark.circle.fill") {
                onExit()
            }
        }
        .padding(.horizontal, 20)
        .padding(.bottom, 28)
    }

    private func completionStatBox(value: String, label: String, tint: Color, ink: Color) -> some View {
        VStack(spacing: 6) {
            Text(value)
                .font(AorFont.thaiTitle(20, weight: .bold))
                .foregroundStyle(ink)
            Text(label)
                .font(AorFont.thaiBody(13.5, weight: .semibold))
                .foregroundStyle(ink.opacity(0.85))
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 18)
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(tint)
        )
    }

    // MARK: - Workout Engine & Multi-Set Progression Logic

    private func setupExercise(at index: Int, setNumber: Int, playFullDemo: Bool) {
        currentIndex = index
        currentSet = setNumber
        completedReps = 0
        isFirstHalfPhase = true
        isCompletingRepTransition = false
        isPaused = false
        phaseResetToken += 1

        let item = program.items[index]
        switch item.target {
        case .duration(let seconds):
            exerciseTotalSeconds = seconds
            exerciseSecondsRemaining = seconds
        case .reps:
            exerciseTotalSeconds = 0
            exerciseSecondsRemaining = 0
        }

        if store.autoPaceEnabled {
            if playFullDemo && store.voiceCoachEnabled {
                // Set 1 of a new exercise: Coach explains breathing + movement + "นับหนึ่ง... พร้อมแล้วเริ่มกันเลย!"
                phase = .demonstrating
                let startedIndex = index
                let startedSet = setNumber
                ThaiVoiceCoach.shared.playVoice(.exerciseStart(exerciseId: item.exercise.id), enabled: true) { completedNaturally in
                    guard completedNaturally,
                          currentIndex == startedIndex,
                          currentSet == startedSet,
                          case .demonstrating = phase else {
                        return
                    }
                    beginActivePhaseNow()
                }
            } else if playFullDemo {
                // Silent mode on Set 1: crisp 3-2-1 visual ready countdown
                phase = .preparing(secondsRemaining: 3)
            } else {
                // Set 2 / Set 3 right after rest countdown (3-2-1 already happened!): start immediately!
                beginActivePhaseNow()
            }
        } else {
            phase = .activeExercise
            ThaiVoiceCoach.shared.playCue(.startExercise, enabled: store.voiceCoachEnabled)
            if playFullDemo {
                ThaiVoiceCoach.shared.playVoice(.exerciseStart(exerciseId: item.exercise.id), enabled: store.voiceCoachEnabled)
            }
        }
    }

    private func beginActivePhaseNow() {
        phase = .activeExercise
        completedReps = 0
        isCompletingRepTransition = false
        phaseResetToken += 1
        Haptic.medium()
        ThaiVoiceCoach.shared.playCue(.startExercise, enabled: store.voiceCoachEnabled)
    }

    private func handlePhaseBeat(isFirstHalf: Bool) {
        isFirstHalfPhase = isFirstHalf
        guard isAutoCountingRepsNow, !isCompletingRepTransition else { return }
        if isFirstHalf {
            ThaiVoiceCoach.shared.playCue(.beatReturn, enabled: store.voiceCoachEnabled)
        } else {
            ThaiVoiceCoach.shared.playCue(.beatEffort, enabled: store.voiceCoachEnabled)
            Haptic.light()
        }
    }

    private func handleAutoRepCompleted() {
        guard isAutoCountingRepsNow, !isCompletingRepTransition else { return }
        guard case .reps(let targetCount) = currentItem.target else { return }

        completedReps += 1
        Haptic.medium()
        ThaiVoiceCoach.shared.playVoice(.repCount(completedReps), enabled: store.voiceCoachEnabled)

        if completedReps >= targetCount {
            isCompletingRepTransition = true
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.55) {
                if case .activeExercise = phase, isCompletingRepTransition {
                    isCompletingRepTransition = false
                    completeCurrentSet()
                }
            }
        }
    }

    private func completeCurrentSet() {
        Haptic.success()
        let item = currentItem
        completedSetsCount += 1
        completedCalories += item.exercise.caloriesEstimate

        if hasMoreSetsInCurrentExercise {
            // Still more sets left in THIS exercise! Rest and stay on the same exercise!
            let restSec = max(10, item.restAfterSeconds)
            phase = .resting(secondsRemaining: restSec, totalRest: restSec, isBetweenSets: true)
            ThaiVoiceCoach.shared.playCue(.completeSet, enabled: store.voiceCoachEnabled)
            ThaiVoiceCoach.shared.playVoice(.restStart, enabled: store.voiceCoachEnabled)
        } else {
            // Finished ALL sets of this exercise! Record completed exercise and move on!
            completedExercisesCount += 1
            if item.exercise.category == .arms {
                completedArmsCount += 1
            } else {
                completedAbsCount += 1
            }

            if currentIndex + 1 < program.items.count {
                let restSec = item.restAfterSeconds
                if restSec > 0 {
                    phase = .resting(secondsRemaining: restSec, totalRest: restSec, isBetweenSets: false)
                    ThaiVoiceCoach.shared.playCue(.completeSet, enabled: store.voiceCoachEnabled)
                    ThaiVoiceCoach.shared.playVoice(.restStart, enabled: store.voiceCoachEnabled)
                } else {
                    setupExercise(at: currentIndex + 1, setNumber: 1, playFullDemo: true)
                }
            } else {
                finishWorkout()
            }
        }
    }

    private func skipToNextExercise() {
        ThaiVoiceCoach.shared.stop()
        if currentIndex + 1 < program.items.count {
            setupExercise(at: currentIndex + 1, setNumber: 1, playFullDemo: true)
        } else {
            finishWorkout()
        }
    }

    private func advanceAfterRest(wasBetweenSets: Bool) {
        if wasBetweenSets && currentSet < currentItem.sets {
            setupExercise(at: currentIndex, setNumber: currentSet + 1, playFullDemo: false)
        } else if currentIndex + 1 < program.items.count {
            setupExercise(at: currentIndex + 1, setNumber: 1, playFullDemo: true)
        } else {
            finishWorkout()
        }
    }

    private func finishWorkout() {
        phase = .completed
        Haptic.success()
        ThaiVoiceCoach.shared.playCue(.workoutFinish, enabled: store.voiceCoachEnabled)
        ThaiVoiceCoach.shared.playVoice(.workoutComplete, enabled: store.voiceCoachEnabled)

        if !didSaveSession {
            didSaveSession = true
            store.recordSession(
                program: program,
                durationSeconds: max(30, elapsedSessionSeconds),
                completedCount: max(1, completedExercisesCount),
                armsCount: completedArmsCount,
                absCount: completedAbsCount,
                calories: max(12, completedCalories)
            )
        }
    }

    private func handleTick() {
        guard !isPaused else { return }

        switch phase {
        case .demonstrating:
            break

        case .preparing(let remaining):
            if remaining > 1 {
                let nextVal = remaining - 1
                phase = .preparing(secondsRemaining: nextVal)
                if nextVal <= 3 {
                    Haptic.light()
                    ThaiVoiceCoach.shared.playCue(.countdownTick, enabled: store.voiceCoachEnabled)
                }
            } else {
                beginActivePhaseNow()
            }

        case .activeExercise:
            elapsedSessionSeconds += 1
            if case .duration = currentItem.target {
                if exerciseSecondsRemaining > 1 {
                    exerciseSecondsRemaining -= 1
                    if exerciseSecondsRemaining == exerciseTotalSeconds / 2 && exerciseTotalSeconds >= 20 {
                        ThaiVoiceCoach.shared.playVoice(.halfway, enabled: store.voiceCoachEnabled)
                    } else if exerciseSecondsRemaining <= 3 {
                        Haptic.light()
                        ThaiVoiceCoach.shared.playCue(.countdownTick, enabled: store.voiceCoachEnabled)
                        ThaiVoiceCoach.shared.playVoice(.countdown(exerciseSecondsRemaining), enabled: store.voiceCoachEnabled)
                    } else if store.autoPaceEnabled && exerciseSecondsRemaining % 2 == 0 {
                        ThaiVoiceCoach.shared.playCue(.beatReturn, enabled: store.voiceCoachEnabled)
                    }
                } else {
                    completeCurrentSet()
                }
            }

        case .resting(let remaining, let total, let isBetweenSets):
            elapsedSessionSeconds += 1
            if remaining > 1 {
                let nextRemaining = remaining - 1
                phase = .resting(secondsRemaining: nextRemaining, totalRest: total, isBetweenSets: isBetweenSets)
                if nextRemaining <= 3 {
                    Haptic.light()
                    ThaiVoiceCoach.shared.playCue(.countdownTick, enabled: store.voiceCoachEnabled)
                    ThaiVoiceCoach.shared.playVoice(.countdown(nextRemaining), enabled: store.voiceCoachEnabled)
                }
            } else {
                advanceAfterRest(wasBetweenSets: isBetweenSets)
            }

        case .completed:
            break
        }
    }

    private func formattedTime(_ seconds: Int) -> String {
        let mins = seconds / 60
        let secs = seconds % 60
        return String(format: "%02d:%02d", mins, secs)
    }
}
