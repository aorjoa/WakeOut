import SwiftUI

/// Upgraded 3D Exercise Visualizer powered by the real-time articulated Pixar-style SceneKit trainer.
/// - `compact == true`: Renders a crisp cached 3D snapshot of the trainer at the exercise's peak pose (silky 120fps scrolling).
/// - `compact == false`: Runs a live 60fps interactive 3D SceneKit rig with 360° finger-drag rotation,
///   real-time glowing target muscles, slow-motion (`0.5x ช้าๆ / 1x ปกติ`), Play/Pause, camera reset, and synced Thai phase cues.
struct ExerciseAnimationView: View {
    let exercise: Exercise
    var compact: Bool = false
    var showControls: Bool = true
    var externalPaused: Bool = false
    var customCycleDuration: Double? = nil
    var phaseResetToken: Int = 0
    var onPhaseBeat: ((Bool) -> Void)? = nil
    var onRepCompleted: (() -> Void)? = nil

    @State private var isPlaying: Bool = true
    @State private var isSlowMotion: Bool = false
    @State private var isEffortPhase: Bool = true
    @State private var cameraResetToken: Int = 0

    private var effectivePlaying: Bool {
        isPlaying && !externalPaused
    }

    var body: some View {
        if compact {
            Trainer3DThumbnailView(exercise: exercise)
        } else {
            ZStack {
                // Soft porcelain 3D studio stage gradient
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: [
                                Color(hex: 0xFFF7F5),
                                Color(hex: 0xFFFFFF),
                                exercise.category == .arms ? Color(hex: 0xFFF1E6) : Color(hex: 0xECF6FF)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )

                Trainer3DSceneView(
                    mode: .exercise(exercise),
                    isPlaying: effectivePlaying,
                    isSlowMotion: isSlowMotion,
                    customCycleDuration: customCycleDuration,
                    interactiveOrbit: true,
                    cameraResetToken: cameraResetToken,
                    phaseResetToken: phaseResetToken,
                    onPhaseUpdate: { phase in
                        let effort = (phase < 0.5)
                        isEffortPhase = effort
                        onPhaseBeat?(effort)
                    },
                    onRepCompleted: onRepCompleted
                )
                .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))

                if showControls {
                    VStack {
                        HStack(alignment: .top, spacing: 8) {
                            // Live synced Thai movement phase pill (100% aligned with 3D Kai motion & voice!)
                            HStack(spacing: 7) {
                                Circle()
                                    .fill(isEffortPhase ? AorColor.skyInk : AorColor.coralAccent)
                                    .frame(width: 8, height: 8)
                                Text(isEffortPhase ? exercise.phaseCue.firstHalfPhase : exercise.phaseCue.secondHalfPhase)
                                    .font(AorFont.thaiBody(13.5, weight: .bold))
                                    .foregroundStyle(isEffortPhase ? AorColor.skyInk : AorColor.coralAccentDark)
                                    .lineLimit(1)
                            }
                            .padding(.horizontal, 12)
                            .padding(.vertical, 7)
                            .background(
                                Capsule()
                                    .fill((isEffortPhase ? AorColor.skyTint : AorColor.coralSoft).opacity(0.95))
                            )
                            .overlay(
                                Capsule()
                                    .strokeBorder(.white, lineWidth: 1)
                            )

                            Spacer()

                            // Reset 360° camera angle button
                            Button {
                                Haptic.light()
                                cameraResetToken += 1
                            } label: {
                                Image(systemName: "arrow.triangle.2.circlepath.camera.fill")
                                    .font(.system(size: 13, weight: .bold))
                                    .foregroundStyle(AorColor.textSecondary)
                                    .frame(width: 34, height: 34)
                                    .background(Circle().fill(.white.opacity(0.92)))
                                    .overlay(Circle().strokeBorder(AorColor.borderSubtle, lineWidth: 1))
                            }
                            .buttonStyle(.plain)
                        }

                        Spacer()

                        HStack(spacing: 8) {
                            // 360° interactive hint pill
                            HStack(spacing: 5) {
                                Image(systemName: "rotate.3d")
                                    .font(.system(size: 12, weight: .bold))
                                    .foregroundStyle(AorColor.coralAccent)
                                Text("ลากหมุน 360° • มุมบน")
                                    .font(AorFont.thaiBody(12.5, weight: .semibold))
                                    .foregroundStyle(AorColor.textSecondary)
                            }
                            .padding(.horizontal, 10)
                            .padding(.vertical, 6)
                            .background(Capsule().fill(.white.opacity(0.92)))
                            .overlay(Capsule().strokeBorder(AorColor.borderSubtle, lineWidth: 1))

                            Spacer()

                            // Slow-motion toggle
                            Button {
                                Haptic.light()
                                isSlowMotion.toggle()
                            } label: {
                                Text(isSlowMotion ? "0.5x ช้าๆ" : "1x ปกติ")
                                    .font(AorFont.thaiBody(13, weight: .bold))
                                    .foregroundStyle(isSlowMotion ? AorColor.coralAccentDark : AorColor.textPrimary)
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 7)
                                    .background(
                                        Capsule().fill(isSlowMotion ? AorColor.coralSoft : .white.opacity(0.94))
                                    )
                                    .overlay(
                                        Capsule().strokeBorder(
                                            isSlowMotion ? AorColor.coralAccent.opacity(0.5) : AorColor.borderSubtle,
                                            lineWidth: 1
                                        )
                                    )
                            }
                            .buttonStyle(.plain)

                            // Play / Pause button
                            Button {
                                Haptic.light()
                                isPlaying.toggle()
                            } label: {
                                Image(systemName: isPlaying ? "pause.fill" : "play.fill")
                                    .font(.system(size: 14, weight: .bold))
                                    .foregroundStyle(AorColor.textPrimary)
                                    .frame(width: 34, height: 34)
                                    .background(Circle().fill(.white.opacity(0.94)))
                                    .overlay(Circle().strokeBorder(AorColor.borderSubtle, lineWidth: 1))
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(12)
                }
            }
            .overlay(
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .strokeBorder(AorColor.borderSubtle, lineWidth: 1)
            )
        }
    }
}

/// Interactive 360° A-Pose 3D Coach Showcase for the Home screen so users can inspect the full-body 3D trainer.
struct Trainer3DShowcaseCard: View {
    @State private var resetToken: Int = 0

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text("โค้ช 3D ส่วนตัวของคุณ")
                        .font(AorFont.thaiTitle(19, weight: .bold))
                        .foregroundStyle(AorColor.textPrimary)
                    Text("ใช้นิ้วลากหมุนดูรอบตัว 360° ได้เลย")
                        .font(AorFont.thaiBody(13.5, weight: .medium))
                        .foregroundStyle(AorColor.textSecondary)
                }

                Spacer()

                Button {
                    Haptic.light()
                    resetToken += 1
                } label: {
                    HStack(spacing: 5) {
                        Image(systemName: "rotate.3d")
                            .font(.system(size: 13, weight: .bold))
                        Text("รีเซ็ตมุม")
                            .font(AorFont.thaiBody(13, weight: .semibold))
                    }
                    .foregroundStyle(AorColor.coralAccentDark)
                    .padding(.horizontal, 11)
                    .padding(.vertical, 7)
                    .background(Capsule().fill(AorColor.coralSoft))
                }
                .buttonStyle(.plain)
            }

            ZStack(alignment: .bottomLeading) {
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: [Color(hex: 0xFFF5F2), Color(hex: 0xFFFFFF), Color(hex: 0xEEF5FF)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )

                Trainer3DSceneView(
                    mode: .aPoseShowcase,
                    isPlaying: true,
                    isSlowMotion: false,
                    interactiveOrbit: true,
                    cameraResetToken: resetToken
                )
                .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))

                HStack(spacing: 6) {
                    Circle().fill(AorColor.coralAccent).frame(width: 8, height: 8)
                    Text("3D Interactive • A-Pose")
                        .font(AorFont.thaiBody(12, weight: .bold))
                        .foregroundStyle(AorColor.textSecondary)
                }
                .padding(.horizontal, 10)
                .padding(.vertical, 6)
                .background(Capsule().fill(.white.opacity(0.92)))
                .overlay(Capsule().strokeBorder(AorColor.borderSubtle, lineWidth: 1))
                .padding(10)
            }
            .frame(height: 270)
            .overlay(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .strokeBorder(AorColor.borderSubtle, lineWidth: 1)
            )
        }
        .padding(16)
        .aorCard(radius: 20, borderColor: AorColor.borderCard, lineWidth: 1.25)
    }
}
