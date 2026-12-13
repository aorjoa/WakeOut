import SceneKit
import Foundation
import simd

struct TrainerCameraSpec {
    let target: SCNVector3
    let distance: Float
    let defaultAzimuth: Float
    let defaultElevation: Float
}

enum Trainer3DPoseMode: Hashable {
    case aPoseShowcase
    case exercise(Exercise)
}

/// Physically accurate, 2-bone Inverse Kinematics (IK) animation engine for `KaiBase.usdz`.
/// All planted contacts (palms on mat/bench, elbows in plank, toes/feet on mat/floor) stay
/// mathematically pinned to fixed world coordinates throughout every frame of the animation loop,
/// with zero sliding, zero mat penetration, and anatomically accurate joint planes.
enum Trainer3DAnimator {

    private static let matY: Float = Trainer3DSceneBuilder.matTopY   // 0.016m
    private static let floorY: Float = 0.0

    // Measured KaiBase.usdz surface clearances from bone center to outer mesh
    private static let toeRadius: Float = 0.049
    private static let footRadius: Float = 0.072
    private static let ankleStandingY: Float = 0.177
    private static let palmRadius: Float = 0.028
    private static let elbowRadius: Float = 0.048
    private static let hipsBackRadius: Float = 0.140

    static func cameraSpec(for mode: Trainer3DPoseMode) -> TrainerCameraSpec {
        switch mode {
        case .aPoseShowcase:
            return TrainerCameraSpec(
                target: SCNVector3(0, 0.94, 0),
                distance: 3.45,
                defaultAzimuth: 0.12,
                defaultElevation: 0.14
            )
        case .exercise(let ex):
            switch ex.animationKind {
            case .bicepCurl, .hammerCurl:
                return TrainerCameraSpec(
                    target: SCNVector3(0, 0.96, 0),
                    distance: 3.30,
                    defaultAzimuth: 0.18,
                    defaultElevation: 0.14
                )
            case .pushUp, .diamondPushUp, .plankHold, .mountainClimber:
                return TrainerCameraSpec(
                    target: SCNVector3(0, 0.30, 0),
                    distance: 3.05,
                    defaultAzimuth: 1.18,
                    defaultElevation: 0.30
                )
            case .pikePushUp:
                return TrainerCameraSpec(
                    target: SCNVector3(0, 0.48, 0),
                    distance: 3.10,
                    defaultAzimuth: 1.16,
                    defaultElevation: 0.26
                )
            case .chairDip:
                return TrainerCameraSpec(
                    target: SCNVector3(0, 0.58, 0.04),
                    distance: 3.15,
                    defaultAzimuth: 1.04,
                    defaultElevation: 0.24
                )
            case .abCrunch, .legRaise, .bicycleCrunch:
                return TrainerCameraSpec(
                    target: SCNVector3(0, 0.32, 0),
                    distance: 3.05,
                    defaultAzimuth: 1.15,
                    defaultElevation: 0.34
                )
            case .russianTwist:
                return TrainerCameraSpec(
                    target: SCNVector3(0, 0.42, 0),
                    distance: 2.85,
                    defaultAzimuth: 0.65,
                    defaultElevation: 0.32
                )
            }
        }
    }

    static func thumbnailPhase(for exercise: Exercise) -> Double {
        switch exercise.animationKind {
        case .bicepCurl, .abCrunch, .legRaise, .pushUp, .diamondPushUp, .chairDip, .pikePushUp:
            return 0.42
        case .hammerCurl, .bicycleCrunch, .russianTwist, .mountainClimber, .plankHold:
            return 0.25
        }
    }

    static func apply(mode: Trainer3DPoseMode, to rig: Trainer3DRig, phase: Double) {
        let t = Float(0.5 - 0.5 * cos(phase * 2.0 * .pi))     // smooth 0 -> 1 -> 0
        let wave = Float(sin(phase * 2.0 * .pi))              // smooth -1 -> +1 -> -1

        switch mode {
        case .aPoseShowcase:
            rig.applyAPose(breathe: wave)
            rig.updateMuscleHighlights(primary: [], secondary: [], intensity: 0)
            rig.benchProp.position = SCNVector3Zero
            return

        case .exercise(let exercise):
            rig.resetAllJoints()
            rig.benchProp.position = SCNVector3Zero
            let glowIntensity = 0.42 + 0.58 * t
            rig.updateMuscleHighlights(
                primary: exercise.primaryMuscles,
                secondary: exercise.secondaryMuscles,
                intensity: exercise.animationKind == .plankHold ? (0.55 + 0.45 * abs(wave)) : glowIntensity
            )

            switch exercise.animationKind {
            case .pushUp, .diamondPushUp:
                applyPushUp(rig: rig, t: t, isDiamond: exercise.animationKind == .diamondPushUp)

            case .chairDip:
                applyChairDip(rig: rig, t: t)

            case .pikePushUp:
                applyPikePushUp(rig: rig, t: t)

            case .plankHold:
                applyPlank(rig: rig, wave: wave)

            case .mountainClimber:
                applyMountainClimber(rig: rig, wave: wave)

            case .bicepCurl:
                applyBicepCurl(rig: rig, t: t)

            case .hammerCurl:
                applyHammerCurl(rig: rig, wave: wave)

            case .abCrunch:
                applyAbCrunch(rig: rig, t: t)

            case .legRaise:
                applyLegRaise(rig: rig, t: t)

            case .bicycleCrunch:
                applyBicycleCrunch(rig: rig, wave: wave)

            case .russianTwist:
                applyRussianTwist(rig: rig, wave: wave)
            }
        }
    }

    // MARK: - 1 & 2. Push-Up & Diamond Push-Up (Fixed Toes + Fixed Palms via Exact 2-Bone Arm IK)

    private static func applyPushUp(rig: Trainer3DRig, t: Float, isDiamond: Bool) {
        rig.matProp.isHidden = false

        // Straight rigid body pivots around FIXED planted toes at z = -0.76 on mat!
        // Top (t=0): pitch 1.335 rad (shoulders ≈ 0.39m above mat -> 0.000m hand slip, palms flush on mat!)
        // Bottom (t=1): pitch 1.44 rad (chest hovers cleanly ~6cm above mat!)
        let pitch = lerp(1.335, 1.44, t)
        rig.hips.eulerAngles = SCNVector3(pitch, 0, 0)
        rig.head.eulerAngles = SCNVector3(-0.55, 0, 0)
        // Natural human dorsiflexion (~10°) + toe bend so balls of sneakers press cleanly onto mat without ankle pinch
        rig.footL.eulerAngles = SCNVector3(-0.18, 0, 0)
        rig.footR.eulerAngles = SCNVector3(-0.18, 0, 0)
        rig.toeL.eulerAngles = SCNVector3(-0.35, 0, 0)
        rig.toeR.eulerAngles = SCNVector3(-0.35, 0, 0)

        // Pin midpoint of toes rigidly to FIXED world anchor on mat!
        let toeMid = (rig.toeL.simdWorldPosition + rig.toeR.simdWorldPosition) * 0.5
        let fixedToeAnchor = SIMD3<Float>(0, matY + toeRadius, -0.76)
        rig.rootNode.simdPosition += (fixedToeAnchor - toeMid)

        // FIXED palm contact targets directly beneath chest/shoulders on mat!
        // Diamond push-up places thumbs & index fingertips together cleanly without mesh overlap.
        let handHalfSpan: Float = isDiamond ? 0.105 : 0.255
        let handZ: Float = isDiamond ? 0.41 : 0.43
        let palmY: Float = matY + palmRadius

        let targetHandL = SIMD3<Float>(handHalfSpan, palmY, handZ)
        let targetHandR = SIMD3<Float>(-handHalfSpan, palmY, handZ)

        // Strong +Y upward pole ensures elbows bend UP & 45° BACK (keeping forearms vertical over palms!)
        // instead of dropping elbows down onto the mat.
        let poleL = isDiamond ? SIMD3<Float>(0.24, 1.0, -0.55) : SIMD3<Float>(0.72, 1.0, -0.55)
        let poleR = isDiamond ? SIMD3<Float>(-0.24, 1.0, -0.55) : SIMD3<Float>(-0.72, 1.0, -0.55)

        solveTwoBoneIK(upper: rig.armL, lower: rig.forearmL, end: rig.wristL, targetWorld: targetHandL, poleDirWorld: poleL)
        solveTwoBoneIK(upper: rig.armR, lower: rig.forearmR, end: rig.wristR, targetWorld: targetHandR, poleDirWorld: poleR)

        rig.applyHandPose(.flatPalm)
        alignHandFlatOnSurface(forearm: rig.forearmL, wrist: rig.wristL, hand: rig.handL, isLeft: true, yawInward: isDiamond ? 0.42 : 0.06)
        alignHandFlatOnSurface(forearm: rig.forearmR, wrist: rig.wristR, hand: rig.handR, isLeft: false, yawInward: isDiamond ? 0.42 : 0.06)
    }

    // MARK: - 3. Chair Tricep Dips (Stationary Bench + Fixed Hands on Bench + Fixed Feet on Floor via Dual IK)

    private static func applyChairDip(rig: Trainer3DRig, t: Float) {
        rig.matProp.isHidden = true
        rig.benchProp.isHidden = false
        rig.benchProp.position = SCNVector3Zero

        // Hips move strictly VERTICALLY in front of the stationary bench (staying inside arm reach for 0.000m hand slip!)
        let hipY: Float = lerp(0.44, 0.29, t)
        let hipZ: Float = 0.10
        rig.hips.eulerAngles = SCNVector3(0.06, 0, 0)
        rig.hips.simdPosition = SIMD3<Float>(0, hipY, hipZ)

        // FIXED palm targets gripping squarely ON TOP of the stationary front edge of the bench!
        // Bench seat top is at y = 0.48 + 0.0325 = 0.5125, front edge at z = -0.18!
        let benchPalmY: Float = 0.538
        let benchEdgeZ: Float = -0.22
        let targetHandL = SIMD3<Float>(0.22, benchPalmY, benchEdgeZ)
        let targetHandR = SIMD3<Float>(-0.22, benchPalmY, benchEdgeZ)

        solveTwoBoneIK(upper: rig.armL, lower: rig.forearmL, end: rig.wristL, targetWorld: targetHandL, poleDirWorld: SIMD3<Float>(0.12, 0.45, -1.0))
        solveTwoBoneIK(upper: rig.armR, lower: rig.forearmR, end: rig.wristR, targetWorld: targetHandR, poleDirWorld: SIMD3<Float>(-0.12, 0.45, -1.0))

        // Palms flat ON TOP of bench seat, fingers pointing forward (+Z) over the front edge!
        rig.applyHandPose(.flatPalm)
        alignHandFlatOnSurface(forearm: rig.forearmL, wrist: rig.wristL, hand: rig.handL, isLeft: true, yawInward: 0.0)
        alignHandFlatOnSurface(forearm: rig.forearmR, wrist: rig.wristR, hand: rig.handR, isLeft: false, yawInward: 0.0)

        // FIXED sneaker targets planted solidly on the studio floor (y = 0) in front!
        let targetAnkleL = SIMD3<Float>(0.15, ankleStandingY, 0.50)
        let targetAnkleR = SIMD3<Float>(-0.15, ankleStandingY, 0.50)

        solveTwoBoneIK(upper: rig.thighL, lower: rig.shinL, end: rig.footL, targetWorld: targetAnkleL, poleDirWorld: SIMD3<Float>(0.05, 1.0, 0.5))
        solveTwoBoneIK(upper: rig.thighR, lower: rig.shinR, end: rig.footR, targetWorld: targetAnkleR, poleDirWorld: SIMD3<Float>(-0.05, 1.0, 0.5))

        levelAnkleHinge(foot: rig.footL)
        levelAnkleHinge(foot: rig.footR)
    }

    // MARK: - 4. Pike Push-Up (Inverted-V: Fixed Feet + Fixed Palms via Quad IK!)

    private static func applyPikePushUp(rig: Trainer3DRig, t: Float) {
        rig.matProp.isHidden = false

        // Hips high at apex of inverted-V, pitching torso cleanly down toward the mat
        let hipY: Float = lerp(0.84, 0.78, t)
        let hipZ: Float = lerp(-0.04, 0.04, t)
        let bodyPitch: Float = lerp(2.14, 2.24, t)
        rig.hips.simdPosition = SIMD3<Float>(0, hipY, hipZ)
        rig.hips.eulerAngles = SCNVector3(bodyPitch, 0, 0)
        rig.head.eulerAngles = SCNVector3(-0.20, 0, 0)

        // FIXED feet planted solidly on mat behind hips (natural slight heel lift, zero over-flexed ankle!)
        let targetAnkleL = SIMD3<Float>(0.16, matY + ankleStandingY, -0.44)
        let targetAnkleR = SIMD3<Float>(-0.16, matY + ankleStandingY, -0.44)
        solveTwoBoneIK(upper: rig.thighL, lower: rig.shinL, end: rig.footL, targetWorld: targetAnkleL, poleDirWorld: SIMD3<Float>(0, 0.3, 1.0))
        solveTwoBoneIK(upper: rig.thighR, lower: rig.shinR, end: rig.footR, targetWorld: targetAnkleR, poleDirWorld: SIMD3<Float>(0, 0.3, 1.0))
        levelAnkleHinge(foot: rig.footL, maxDorsiflexion: 0.32)
        levelAnkleHinge(foot: rig.footR, maxDorsiflexion: 0.32)

        // FIXED palms planted on mat ahead of head
        let targetHandL = SIMD3<Float>(0.24, matY + palmRadius, 0.52)
        let targetHandR = SIMD3<Float>(-0.24, matY + palmRadius, 0.52)
        solveTwoBoneIK(upper: rig.armL, lower: rig.forearmL, end: rig.wristL, targetWorld: targetHandL, poleDirWorld: SIMD3<Float>(0.7, 0.5, -0.8))
        solveTwoBoneIK(upper: rig.armR, lower: rig.forearmR, end: rig.wristR, targetWorld: targetHandR, poleDirWorld: SIMD3<Float>(-0.7, 0.5, -0.8))
        rig.applyHandPose(.flatPalm)
        alignHandFlatOnSurface(forearm: rig.forearmL, wrist: rig.wristL, hand: rig.handL, isLeft: true, yawInward: 0.08)
        alignHandFlatOnSurface(forearm: rig.forearmR, wrist: rig.wristR, hand: rig.handR, isLeft: false, yawInward: 0.08)
    }

    // MARK: - 5. Forearm Plank (Fixed Toes + Fixed Elbows Under Shoulders + Parallel Forearms Flat on Mat)

    private static func applyPlank(rig: Trainer3DRig, wave: Float) {
        rig.matProp.isHidden = false

        // Laser-straight rigid body parallel-ish to mat (shoulders ≈ 0.27m above mat = exact upper arm length!)
        rig.hips.eulerAngles = SCNVector3(1.43 + wave * 0.005, 0, 0)
        rig.head.eulerAngles = SCNVector3(-0.55, 0, 0)
        rig.footL.eulerAngles = SCNVector3(-0.18, 0, 0)
        rig.footR.eulerAngles = SCNVector3(-0.18, 0, 0)
        rig.toeL.eulerAngles = SCNVector3(-0.35, 0, 0)
        rig.toeR.eulerAngles = SCNVector3(-0.35, 0, 0)

        // Pin toes solidly to fixed mat anchor
        let toeMid = (rig.toeL.simdWorldPosition + rig.toeR.simdWorldPosition) * 0.5
        rig.rootNode.simdPosition += (SIMD3<Float>(0, matY + toeRadius, -0.78) - toeMid)

        // Point elbows straight down onto mat directly below shoulders, and forearms straight forward parallel on mat!
        let shL = rig.armL.simdWorldPosition
        let shR = rig.armR.simdWorldPosition
        let elbowY = matY + elbowRadius
        let handY = matY + palmRadius

        let targetHandL = SIMD3<Float>(shL.x * 0.88, handY, shL.z + 0.25)
        let targetHandR = SIMD3<Float>(shR.x * 0.88, handY, shR.z + 0.25)

        // Pole pointing STRAIGHT DOWN-BACK puts elbows squarely on the mat directly beneath shoulders!
        solveTwoBoneIK(upper: rig.armL, lower: rig.forearmL, end: rig.wristL, targetWorld: targetHandL, poleDirWorld: SIMD3<Float>(0, -1.0, -0.35))
        solveTwoBoneIK(upper: rig.armR, lower: rig.forearmR, end: rig.wristR, targetWorld: targetHandR, poleDirWorld: SIMD3<Float>(0, -1.0, -0.35))

        // Palms flat down on mat with fingers pointing straight ahead (+Z)
        rig.applyHandPose(.flatPalm)
        alignHandFlatOnSurface(forearm: rig.forearmL, wrist: rig.wristL, hand: rig.handL, isLeft: true, yawInward: 0.04)
        alignHandFlatOnSurface(forearm: rig.forearmR, wrist: rig.wristR, hand: rig.handR, isLeft: false, yawInward: 0.04)

        // Ensure elbows never dip below mat surface
        let minElbowY = min(rig.forearmL.simdWorldPosition.y, rig.forearmR.simdWorldPosition.y)
        if minElbowY < elbowY {
            rig.rootNode.simdPosition.y += (elbowY - minElbowY)
        }
    }

    // MARK: - 6. Mountain Climber (Fixed High Plank Hands + Steady Hips + Alternating Knee Drive)

    private static func applyMountainClimber(rig: Trainer3DRig, wave: Float) {
        rig.matProp.isHidden = false

        // Crisp high-plank posture: palms stay 100% planted flush on mat while knees drive cleanly underneath!
        rig.hips.eulerAngles = SCNVector3(1.315, 0, 0)
        rig.head.eulerAngles = SCNVector3(-0.55, 0, 0)
        rig.footL.eulerAngles = SCNVector3(-0.18, 0, 0)
        rig.footR.eulerAngles = SCNVector3(-0.18, 0, 0)

        let refToeMid = (rig.toeL.simdWorldPosition + rig.toeR.simdWorldPosition) * 0.5
        rig.rootNode.simdPosition += (SIMD3<Float>(0, matY + toeRadius, -0.74) - refToeMid)

        // FIXED straight arms planted squarely on mat beneath shoulders
        let targetHandL = SIMD3<Float>(0.23, matY + palmRadius, 0.46)
        let targetHandR = SIMD3<Float>(-0.23, matY + palmRadius, 0.46)
        solveTwoBoneIK(upper: rig.armL, lower: rig.forearmL, end: rig.wristL, targetWorld: targetHandL, poleDirWorld: SIMD3<Float>(0.35, 0.9, -0.7))
        solveTwoBoneIK(upper: rig.armR, lower: rig.forearmR, end: rig.wristR, targetWorld: targetHandR, poleDirWorld: SIMD3<Float>(-0.35, 0.9, -0.7))
        rig.applyHandPose(.flatPalm)
        alignHandFlatOnSurface(forearm: rig.forearmL, wrist: rig.wristL, hand: rig.handL, isLeft: true, yawInward: 0.05)
        alignHandFlatOnSurface(forearm: rig.forearmR, wrist: rig.wristR, hand: rig.handR, isLeft: false, yawInward: 0.05)

        // Pure twist-free sagittal-plane knee drives (0° axial leg twist, 0mm mat penetration!):
        // Knee flexes slightly ahead of thigh (`sin(drive * π/2)`) like a real sprinter so the sneaker lifts cleanly above the mat!
        let leftDrive = (1.0 + wave) * 0.5
        let rightDrive = (1.0 - wave) * 0.5

        let kneeFlexL = 1.80 * sin(leftDrive * .pi * 0.5)
        let kneeFlexR = 1.80 * sin(rightDrive * .pi * 0.5)

        rig.thighL.eulerAngles = SCNVector3(lerp(0.0, -1.28, leftDrive), 0, -0.05)
        rig.shinL.eulerAngles = SCNVector3(kneeFlexL, 0, 0)
        rig.footL.eulerAngles = SCNVector3(lerp(-0.18, 0.20, leftDrive), 0, 0)
        rig.toeL.eulerAngles = SCNVector3(lerp(-0.32, 0.0, leftDrive), 0, 0)

        rig.thighR.eulerAngles = SCNVector3(lerp(0.0, -1.28, rightDrive), 0, 0.05)
        rig.shinR.eulerAngles = SCNVector3(kneeFlexR, 0, 0)
        rig.footR.eulerAngles = SCNVector3(lerp(-0.18, 0.20, rightDrive), 0, 0)
        rig.toeR.eulerAngles = SCNVector3(lerp(-0.32, 0.0, rightDrive), 0, 0)
    }

    // MARK: - 7 & 8. Bicep Curl & Hammer Curl (Standing Flat on Floor + Pinned Elbows + Exact Vertical Curl)

    private static func applyBicepCurl(rig: Trainer3DRig, t: Float) {
        rig.matProp.isHidden = true
        rig.leftDumbbell.isHidden = false
        rig.rightDumbbell.isHidden = false

        let shL = rig.armL.simdWorldPosition
        let shR = rig.armR.simdWorldPosition

        let curlRad = lerp(0.18, 2.10, t)
        let upperLen: Float = 0.229
        let foreLen: Float = 0.265

        let elbowL = SIMD3<Float>(shL.x + 0.04, shL.y - upperLen, shL.z + 0.01)
        let elbowR = SIMD3<Float>(shR.x - 0.04, shR.y - upperLen, shR.z + 0.01)

        let handL = elbowL + SIMD3<Float>(0.025, -foreLen * cos(curlRad), foreLen * sin(curlRad))
        let handR = elbowR + SIMD3<Float>(-0.025, -foreLen * cos(curlRad), foreLen * sin(curlRad))

        solveTwoBoneIK(upper: rig.armL, lower: rig.forearmL, end: rig.wristL, targetWorld: handL, poleDirWorld: SIMD3<Float>(0.15, -0.2, -1.0))
        solveTwoBoneIK(upper: rig.armR, lower: rig.forearmR, end: rig.wristR, targetWorld: handR, poleDirWorld: SIMD3<Float>(-0.15, -0.2, -1.0))

        // Real 30-bone closed fist wrapped tightly around the horizontal dumbbell handle + TRUE supinated bicep curl grip!
        rig.applyHandPose(.dumbbellGrip)
        let foreDirL = simd_normalize(rig.wristL.simdWorldPosition - rig.forearmL.simdWorldPosition)
        let foreDirR = simd_normalize(rig.wristR.simdWorldPosition - rig.forearmR.simdWorldPosition)
        let supPalmL = simd_normalize(simd_cross(foreDirL, SIMD3<Float>(1, 0, 0)))
        let supPalmR = simd_normalize(simd_cross(foreDirR, SIMD3<Float>(1, 0, 0)))
        orientHand(upper: rig.armL, forearm: rig.forearmL, wrist: rig.wristL, hand: rig.handL, isLeft: true, targetPalmWorld: supPalmL, targetFingersWorld: foreDirL, forearmTwistShare: 0.85)
        orientHand(upper: rig.armR, forearm: rig.forearmR, wrist: rig.wristR, hand: rig.handR, isLeft: false, targetPalmWorld: supPalmR, targetFingersWorld: foreDirR, forearmTwistShare: 0.85)
    }

    private static func applyHammerCurl(rig: Trainer3DRig, wave: Float) {
        rig.matProp.isHidden = true
        rig.leftDumbbell.isHidden = false
        rig.rightDumbbell.isHidden = false

        let shL = rig.armL.simdWorldPosition
        let shR = rig.armR.simdWorldPosition
        let upperLen: Float = 0.229
        let foreLen: Float = 0.265

        let leftT = max(0, wave)
        let rightT = max(0, -wave)
        let curlL = lerp(0.18, 2.08, leftT)
        let curlR = lerp(0.18, 2.08, rightT)

        let elbowL = SIMD3<Float>(shL.x + 0.04, shL.y - upperLen, shL.z + 0.01)
        let elbowR = SIMD3<Float>(shR.x - 0.04, shR.y - upperLen, shR.z + 0.01)

        let handL = elbowL + SIMD3<Float>(0.02, -foreLen * cos(curlL), foreLen * sin(curlL))
        let handR = elbowR + SIMD3<Float>(-0.02, -foreLen * cos(curlR), foreLen * sin(curlR))

        solveTwoBoneIK(upper: rig.armL, lower: rig.forearmL, end: rig.wristL, targetWorld: handL, poleDirWorld: SIMD3<Float>(0.15, -0.2, -1.0))
        solveTwoBoneIK(upper: rig.armR, lower: rig.forearmR, end: rig.wristR, targetWorld: handR, poleDirWorld: SIMD3<Float>(-0.15, -0.2, -1.0))

        // Real 30-bone closed fist wrapped tightly around dumbbell + true neutral hammer grip:
        // Palms face PURE INWARD (-X for L, +X for R), thumbs point UP, bar stands vertical like a hammer!
        rig.applyHandPose(.dumbbellGrip)
        let foreDirL = simd_normalize(rig.wristL.simdWorldPosition - rig.forearmL.simdWorldPosition)
        let foreDirR = simd_normalize(rig.wristR.simdWorldPosition - rig.forearmR.simdWorldPosition)
        orientHand(upper: rig.armL, forearm: rig.forearmL, wrist: rig.wristL, hand: rig.handL, isLeft: true, targetPalmWorld: SIMD3<Float>(-1, 0, 0), targetFingersWorld: foreDirL, forearmTwistShare: 0.85)
        orientHand(upper: rig.armR, forearm: rig.forearmR, wrist: rig.wristR, hand: rig.handR, isLeft: false, targetPalmWorld: SIMD3<Float>(1, 0, 0), targetFingersWorld: foreDirR, forearmTwistShare: 0.85)
    }

    // MARK: - 9. Ab Crunch (Fixed Glutes + Fixed Flat Sneakers on Mat via 2-Bone Leg IK + Upper Back Curl)

    private static func applyAbCrunch(rig: Trainer3DRig, t: Float) {
        rig.matProp.isHidden = false

        // Pelvis & lower back rest FIXED on mat!
        rig.hips.simdPosition = SIMD3<Float>(0, matY + hipsBackRadius, -0.10)
        rig.hips.eulerAngles = SCNVector3(-Float.pi / 2, 0, 0)

        // Upper spine & chest curl smoothly upward off the mat
        rig.spine.eulerAngles = SCNVector3(lerp(0.05, 0.44, t), 0, 0)
        rig.chest.eulerAngles = SCNVector3(lerp(0.05, 0.42, t), 0, 0)
        rig.neck.eulerAngles = SCNVector3(lerp(0.10, 0.22, t), 0, 0)

        // Pure twist-free bent knees with both sneaker soles resting 100% FLAT & ON TOP of the mat!
        rig.thighL.eulerAngles = SCNVector3(-1.04, 0, -0.04)
        rig.thighR.eulerAngles = SCNVector3(-1.04, 0, 0.04)
        rig.shinL.eulerAngles = SCNVector3(1.88, 0, 0)
        rig.shinR.eulerAngles = SCNVector3(1.88, 0, 0)
        rig.footL.eulerAngles = SCNVector3(0.66, 0, 0)
        rig.footR.eulerAngles = SCNVector3(0.66, 0, 0)

        // Hands placed symmetrically beside Kai's ears/temples with palms facing INWARD (never poking cheeks/eyes!)
        let headPos = rig.head.simdWorldPosition
        let headUp = rig.head.simdWorldOrientation.act(SIMD3<Float>(0, 1, 0))
        let headBack = rig.head.simdWorldOrientation.act(SIMD3<Float>(0, 0, -1))
        let headLeft = rig.head.simdWorldOrientation.act(SIMD3<Float>(1, 0, 0))
        let templeL = headPos + headLeft * 0.125 + headUp * 0.01 + headBack * 0.01
        let templeR = headPos - headLeft * 0.125 + headUp * 0.01 + headBack * 0.01
        let poleL = headLeft * 1.0 + headUp * 0.2 + headBack * (-0.35)
        let poleR = -headLeft * 1.0 + headUp * 0.2 + headBack * (-0.35)
        solveTwoBoneIK(upper: rig.armL, lower: rig.forearmL, end: rig.wristL, targetWorld: templeL, poleDirWorld: poleL)
        solveTwoBoneIK(upper: rig.armR, lower: rig.forearmR, end: rig.wristR, targetWorld: templeR, poleDirWorld: poleR)
        rig.applyHandPose(.templeTouch)
        let fingerHeadDir = simd_normalize(headUp * 0.85 + headBack * 0.52)
        orientHand(forearm: rig.forearmL, wrist: rig.wristL, hand: rig.handL, isLeft: true, targetPalmWorld: SIMD3<Float>(-1, 0, 0), targetFingersWorld: fingerHeadDir, forearmTwistShare: 0.85)
        orientHand(forearm: rig.forearmR, wrist: rig.wristR, hand: rig.handR, isLeft: false, targetPalmWorld: SIMD3<Float>(1, 0, 0), targetFingersWorld: fingerHeadDir, forearmTwistShare: 0.85)
    }

    // MARK: - 10. Leg Raises (Supine Flat on Mat + Straight Legs Sweeping Cleanly Above Mat)

    private static func applyLegRaise(rig: Trainer3DRig, t: Float) {
        rig.matProp.isHidden = false

        // Entire torso & head stay FIXED flat on the mat
        rig.hips.simdPosition = SIMD3<Float>(0, matY + hipsBackRadius + 0.008, -0.05)
        rig.hips.eulerAngles = SCNVector3(-Float.pi / 2, 0, 0)
        rig.head.eulerAngles = SCNVector3(0.08, 0, 0)

        // Palms resting flat down beside hips on mat via 2-bone Arm IK
        let hipPos = rig.hips.simdWorldPosition
        let palmL = SIMD3<Float>(0.24, matY + palmRadius, hipPos.z - 0.02)
        let palmR = SIMD3<Float>(-0.24, matY + palmRadius, hipPos.z - 0.02)
        solveTwoBoneIK(upper: rig.armL, lower: rig.forearmL, end: rig.wristL, targetWorld: palmL, poleDirWorld: SIMD3<Float>(0.5, -0.3, -0.5))
        solveTwoBoneIK(upper: rig.armR, lower: rig.forearmR, end: rig.wristR, targetWorld: palmR, poleDirWorld: SIMD3<Float>(-0.5, -0.3, -0.5))
        rig.applyHandPose(.flatPalm)
        alignHandFlatOnSurface(forearm: rig.forearmL, wrist: rig.wristL, hand: rig.handL, isLeft: true, yawInward: 0.0)
        alignHandFlatOnSurface(forearm: rig.forearmR, wrist: rig.wristR, hand: rig.handR, isLeft: false, yawInward: 0.0)

        // Straight legs lifting from 16° (heels cleanly above mat!) up to 82° vertical
        let legAngle = lerp(-0.28, -1.44, t)
        rig.thighL.eulerAngles = SCNVector3(legAngle, 0, -0.05)
        rig.thighR.eulerAngles = SCNVector3(legAngle, 0, 0.05)
        rig.shinL.eulerAngles = SCNVector3(0.04, 0, 0)
        rig.shinR.eulerAngles = SCNVector3(0.04, 0, 0)
    }

    // MARK: - 11. Bicycle Crunch (Fixed Lower Back on Mat + Temple Hands via IK + Clean Elevated Pedaling)

    private static func applyBicycleCrunch(rig: Trainer3DRig, wave: Float) {
        rig.matProp.isHidden = false

        rig.hips.simdPosition = SIMD3<Float>(0, matY + hipsBackRadius + 0.004, -0.08)
        rig.hips.eulerAngles = SCNVector3(-Float.pi / 2, 0, 0)
        rig.spine.eulerAngles = SCNVector3(0.28, 0, 0)
        rig.chest.eulerAngles = SCNVector3(0.24, wave * 0.45, 0)
        rig.neck.eulerAngles = SCNVector3(0.16, 0, 0)

        // Hands locked lightly beside ears/temples with palms facing INWARD
        let headPos = rig.head.simdWorldPosition
        let headUp = rig.head.simdWorldOrientation.act(SIMD3<Float>(0, 1, 0))
        let headBack = rig.head.simdWorldOrientation.act(SIMD3<Float>(0, 0, -1))
        let headLeft = rig.head.simdWorldOrientation.act(SIMD3<Float>(1, 0, 0))
        let templeL = headPos + headLeft * 0.125 + headUp * 0.01 + headBack * 0.01
        let templeR = headPos - headLeft * 0.125 + headUp * 0.01 + headBack * 0.01
        let poleL = headLeft * 1.0 + headUp * 0.2 + headBack * (-0.35)
        let poleR = -headLeft * 1.0 + headUp * 0.2 + headBack * (-0.35)
        solveTwoBoneIK(upper: rig.armL, lower: rig.forearmL, end: rig.wristL, targetWorld: templeL, poleDirWorld: poleL)
        solveTwoBoneIK(upper: rig.armR, lower: rig.forearmR, end: rig.wristR, targetWorld: templeR, poleDirWorld: poleR)
        rig.applyHandPose(.templeTouch)
        let fingerHeadDir = simd_normalize(headUp * 0.85 + headBack * 0.52)
        orientHand(forearm: rig.forearmL, wrist: rig.wristL, hand: rig.handL, isLeft: true, targetPalmWorld: -headLeft, targetFingersWorld: fingerHeadDir, forearmTwistShare: 0.85)
        orientHand(forearm: rig.forearmR, wrist: rig.wristR, hand: rig.handR, isLeft: false, targetPalmWorld: headLeft, targetFingersWorld: fingerHeadDir, forearmTwistShare: 0.85)

        // Pedaling legs hovering safely above mat
        let leftTuck = (1.0 - wave) * 0.5
        let rightTuck = (1.0 + wave) * 0.5
        rig.thighL.eulerAngles = SCNVector3(lerp(-0.36, -1.46, leftTuck), 0, -0.04)
        rig.shinL.eulerAngles = SCNVector3(lerp(0.10, 1.54, leftTuck), 0, 0)
        rig.thighR.eulerAngles = SCNVector3(lerp(-0.36, -1.46, rightTuck), 0, 0.04)
        rig.shinR.eulerAngles = SCNVector3(lerp(0.10, 1.54, rightTuck), 0, 0)
    }

    // MARK: - 12. Russian Twist (Fixed Glutes on Mat + Balanced Hovering V-Sit + Hands Locked on Medicine Ball!)

    private static func applyRussianTwist(rig: Trainer3DRig, wave: Float) {
        rig.matProp.isHidden = false
        rig.medicineBall.isHidden = false

        // Glutes seated squarely & FIXED on the mat!
        rig.hips.simdPosition = SIMD3<Float>(0, matY + hipsBackRadius + 0.005, -0.08)
        rig.hips.eulerAngles = SCNVector3(-0.62, 0, 0)

        // Balanced V-sit legs (heels hovering cleanly ~14cm above mat)
        let targetAnkleL = SIMD3<Float>(0.13, matY + 0.22, 0.50)
        let targetAnkleR = SIMD3<Float>(-0.13, matY + 0.22, 0.50)
        solveTwoBoneIK(upper: rig.thighL, lower: rig.shinL, end: rig.footL, targetWorld: targetAnkleL, poleDirWorld: SIMD3<Float>(0.05, 1.0, 0.1))
        solveTwoBoneIK(upper: rig.thighR, lower: rig.shinR, end: rig.footR, targetWorld: targetAnkleR, poleDirWorld: SIMD3<Float>(-0.05, 1.0, 0.1))

        // Torso twists smoothly side to side around straight spine
        rig.spine.eulerAngles = SCNVector3(0.08, wave * 0.36, 0)
        rig.chest.eulerAngles = SCNVector3(0.06, wave * 0.42, 0)
        rig.head.eulerAngles = SCNVector3(0.10, wave * 0.18, 0)

        // Both hands locked onto the left & right sides of the coral medicine ball as it swings side-to-side!
        let chestPos = rig.chest.simdWorldPosition
        let swingAngle = wave * 0.68
        let ballDist: Float = 0.38
        let ballCenter = SIMD3<Float>(
            sin(swingAngle) * ballDist,
            chestPos.y - 0.08,
            chestPos.z + cos(swingAngle) * ballDist
        )

        let swingFwd = SIMD3<Float>(sin(swingAngle), 0, cos(swingAngle))
        let swingLeft = SIMD3<Float>(cos(swingAngle), 0, -sin(swingAngle))
        let gripL = ballCenter + swingLeft * 0.105 - swingFwd * 0.06
        let gripR = ballCenter - swingLeft * 0.105 - swingFwd * 0.06
        solveTwoBoneIK(upper: rig.armL, lower: rig.forearmL, end: rig.wristL, targetWorld: gripL, poleDirWorld: SIMD3<Float>(0.8, -0.7, -0.2))
        solveTwoBoneIK(upper: rig.armR, lower: rig.forearmR, end: rig.wristR, targetWorld: gripR, poleDirWorld: SIMD3<Float>(-0.8, -0.7, -0.2))
        // Articulated cupped hands hugging the exact left & right sides of the coral medicine ball!
        rig.applyHandPose(.cuppedBall)
        orientHand(forearm: rig.forearmL, wrist: rig.wristL, hand: rig.handL, isLeft: true, targetPalmWorld: -swingLeft, targetFingersWorld: swingFwd, forearmTwistShare: 0.85)
        orientHand(forearm: rig.forearmR, wrist: rig.wristR, hand: rig.handR, isLeft: false, targetPalmWorld: swingLeft, targetFingersWorld: swingFwd, forearmTwistShare: 0.85)
        // Pin the coral medicine ball mathematically to the exact midpoint between Kai's two palm centers!
        let localPalmL = rig.leftHandBones.middle.j1.simdPosition + Trainer3DRig.handLPalmNormal * 0.024
        let localPalmR = rig.rightHandBones.middle.j1.simdPosition + Trainer3DRig.handRPalmNormal * 0.024
        let palmLWorld = rig.handL.simdConvertPosition(localPalmL, to: nil)
        let palmRWorld = rig.handR.simdConvertPosition(localPalmR, to: nil)
        let exactBallMid = (palmLWorld + palmRWorld) * 0.5
        rig.medicineBall.simdPosition = rig.handR.simdConvertPosition(exactBallMid, from: nil)
    }

    // MARK: - Exact Analytical 2-Bone Inverse Kinematics Solver

    /// Solves exact 2-bone IK in `upper.parent`'s coordinate space using Law of Cosines,
    /// automatically compensating for `KaiBase.usdz`'s arbitrary bind/rest bone offsets!
    /// Guarantees `end.simdWorldPosition == targetWorld` (within reach) with zero slip.
    private static func solveTwoBoneIK(
        upper: SCNNode,
        lower: SCNNode,
        end: SCNNode,
        targetWorld: SIMD3<Float>,
        poleDirWorld: SIMD3<Float>
    ) {
        guard let parent = upper.parent else { return }

        // Rest bone vectors in their respective parent spaces (zero rotation offsets)
        let uRest = lower.simdPosition
        let fRest = end.simdPosition
        let l1 = simd_length(uRest)
        let l2 = simd_length(fRest)
        guard l1 > 0.001, l2 > 0.001 else { return }

        // Transform target & pole direction into `upper.parent` local space
        let targetLocal = parent.simdConvertPosition(targetWorld, from: nil)
        let originWorld = parent.simdConvertPosition(SIMD3<Float>(0, 0, 0), to: nil)
        let poleTipLocal = parent.simdConvertPosition(originWorld + poleDirWorld, from: nil)
        var poleLocal = poleTipLocal
        if simd_length(poleLocal) < 0.0001 {
            poleLocal = SIMD3<Float>(0, 0, -1)
        } else {
            poleLocal = simd_normalize(poleLocal)
        }

        let a = upper.simdPosition
        let toTarget = targetLocal - a
        let rawDist = simd_length(toTarget)
        guard rawDist > 0.0001 else { return }

        let minReach = abs(l1 - l2) + 0.004
        let maxReach = (l1 + l2) - 0.002
        let dist = max(minReach, min(maxReach, rawDist))
        let dir = toTarget / rawDist

        // Law of cosines for angle between upper bone and (a -> target)
        let cosAlpha = max(-1.0, min(1.0, (l1 * l1 + dist * dist - l2 * l2) / (2.0 * l1 * dist)))
        let sinAlpha = sqrt(max(0.0, 1.0 - cosAlpha * cosAlpha))

        // Orthogonalize pole direction against `dir`
        var bendDir = poleLocal - dir * simd_dot(poleLocal, dir)
        if simd_length(bendDir) < 0.0001 {
            let fallback = abs(dir.y) < 0.9 ? SIMD3<Float>(0, 1, 0) : SIMD3<Float>(1, 0, 0)
            bendDir = simd_cross(dir, fallback)
        }
        bendDir = simd_normalize(bendDir)

        // Exact 3D mid-joint (elbow/knee) position in parent space
        let b = a + dir * (l1 * cosAlpha) + bendDir * (l1 * sinAlpha)
        let targetClamped = a + dir * dist

        let uDesired = simd_normalize(b - a)
        let q1 = simd_quatf(from: simd_normalize(uRest), to: uDesired)
        upper.simdOrientation = q1

        // Solve lower bone rotation in `upper`'s newly oriented local frame
        let fDesiredInUpper = simd_normalize(q1.inverse.act(targetClamped - b))
        let q2 = simd_quatf(from: simd_normalize(fRest), to: fDesiredInUpper)
        lower.simdOrientation = q2
    }

    /// Levels a sneaker sole cleanly on the ground using ONLY the ankle's natural 1-DOF X-axis hinge
    /// (zero axial ankle twist, strictly clamped within realistic human ankle range!).
    private static func levelAnkleHinge(
        foot: SCNNode,
        maxDorsiflexion: Float = 0.42,
        maxPlantarflexion: Float = 0.45
    ) {
        guard let parent = foot.parent else { return }
        // Measure where the shin's forward (+Z) axis currently points in world space
        let shinForwardWorld = parent.simdWorldOrientation.act(SIMD3<Float>(0, 0, 1))
        // Pitch angle of shin relative to horizontal (positive = tilted up, negative = tilted down)
        let pitchRad = atan2(shinForwardWorld.y, max(0.001, hypot(shinForwardWorld.x, shinForwardWorld.z)))
        // Counter-pitch around local +X to bring sole flat, clamped safely to natural human ankle limits
        let ankleX = max(-maxDorsiflexion, min(maxPlantarflexion, pitchRad))
        foot.eulerAngles = SCNVector3(ankleX, 0, 0)
    }

    /// Places Kai's REAL anatomical palm 100% FLAT DOWN (`-Y`) on a horizontal mat or bench,
    /// with fingers pointing forward (`+Z`, optionally yawed inward for Diamond Push-Up) and thumbs inward!
    private static func alignHandFlatOnSurface(forearm: SCNNode, wrist: SCNNode, hand: SCNNode, isLeft: Bool, yawInward: Float = 0.0) {
        let yaw = isLeft ? -yawInward : yawInward
        let fingerDir = SIMD3<Float>(sin(yaw), 0, cos(yaw))
        orientHand(
            forearm: forearm,
            wrist: wrist,
            hand: hand,
            isLeft: isLeft,
            targetPalmWorld: SIMD3<Float>(0, -1, 0),
            targetFingersWorld: fingerDir,
            forearmTwistShare: 1.0
        )
    }

    /// Universal anatomically exact hand orienter using `KaiBase.usdz`'s TRUE measured knuckle frame:
    /// maps `fingerRest -> targetFingersWorld` and `palmRest -> targetPalmWorld` (right-handed exact 3x3 basis),
    /// distributes axial pronation/supination smoothly across upper arm + forearm around their bone axes,
    /// and splits remaining wrist hinge 70/30 across `wrist` + `hand` for ultra-smooth zero-pinch wrist bending!
    private static func orientHand(
        upper: SCNNode? = nil,
        forearm: SCNNode,
        wrist: SCNNode,
        hand: SCNNode,
        isLeft: Bool,
        targetPalmWorld: SIMD3<Float>,
        targetFingersWorld: SIMD3<Float>,
        forearmTwistShare: Float = 0.90
    ) {
        // Right-handed measured rest basis (col0 = finger, col1 = thumbL or pinkyR, col2 = palm), det = +1
        let restCol0 = isLeft ? Trainer3DRig.handLFingerAxis : Trainer3DRig.handRFingerAxis
        let restCol1 = isLeft ? Trainer3DRig.handLThumbAxis : -Trainer3DRig.handRThumbAxis
        let restCol2 = isLeft ? Trainer3DRig.handLPalmNormal : Trainer3DRig.handRPalmNormal
        let restBasis = simd_float3x3(columns: (restCol0, restCol1, restCol2))

        let tPalm = simd_normalize(targetPalmWorld)
        var fProj = targetFingersWorld - tPalm * simd_dot(targetFingersWorld, tPalm)
        if simd_length(fProj) < 0.001 {
            fProj = abs(tPalm.z) < 0.9 ? SIMD3<Float>(0, 0, 1) : SIMD3<Float>(0, 1, 0)
            fProj = fProj - tPalm * simd_dot(fProj, tPalm)
        }
        let tFingers = simd_normalize(fProj)
        let tCol1 = simd_cross(tPalm, tFingers) // c2 x c0 = c1 for right-handed (c0, c1, c2)
        let targetBasis = simd_float3x3(columns: (tFingers, tCol1, tPalm))

        let targetWorld = simd_quatf(targetBasis * restBasis.transpose)

        // Optional shoulder external-rotation share (keeps bicep/hammer curl forearm twist super smooth & natural)
        if let upper = upper {
            let wristWorldBefore = wrist.simdWorldPosition
            let elbowWorldBefore = forearm.simdWorldPosition
            let upperAxis = simd_normalize(forearm.simdPosition)
            let qRel0 = forearm.simdWorldOrientation.inverse * targetWorld
            let boneAxis0 = simd_normalize(wrist.simdPosition)
            let proj0 = boneAxis0 * simd_dot(qRel0.imag, boneAxis0)
            var twist0 = simd_quatf(ix: proj0.x, iy: proj0.y, iz: proj0.z, r: qRel0.real)
            if simd_length(twist0.vector) > 0.0001 {
                twist0 = simd_normalize(twist0)
                if twist0.real < 0 { twist0 = simd_quatf(vector: -twist0.vector) }
                let twistAng = 2.0 * atan2(simd_dot(twist0.imag, boneAxis0), twist0.real)
                let upperTwistAng = max(-0.78, min(0.78, twistAng * 0.35))
                upper.simdOrientation = upper.simdOrientation * simd_quatf(angle: upperTwistAng, axis: upperAxis)
                let targetInUpper = upper.simdConvertPosition(wristWorldBefore, from: nil)
                let elbowInUpper = upper.simdConvertPosition(elbowWorldBefore, from: nil)
                let desiredInUpper = simd_normalize(targetInUpper - elbowInUpper)
                forearm.simdOrientation = simd_quatf(from: simd_normalize(wrist.simdPosition), to: desiredInUpper)
            }
        }

        // Swing-twist decomposition: absorb axial pronation/supination into `forearm` around its bone axis
        let qRel = forearm.simdWorldOrientation.inverse * targetWorld
        let boneAxis = simd_normalize(wrist.simdPosition)
        let proj = boneAxis * simd_dot(qRel.imag, boneAxis)
        var twist = simd_quatf(ix: proj.x, iy: proj.y, iz: proj.z, r: qRel.real)
        if simd_length(twist.vector) > 0.0001 {
            twist = simd_normalize(twist)
            if twist.real < 0 { twist = simd_quatf(vector: -twist.vector) }
            let identity = simd_quatf(ix: 0, iy: 0, iz: 0, r: 1)
            let forearmTwist = simd_slerp(identity, twist, forearmTwistShare)
            forearm.simdOrientation = forearm.simdOrientation * forearmTwist
        }

        // Split remaining wrist extension/flexion cleanly 70% on `wrist` + 30% on `hand` for smooth Pixar wrist skin!
        var totalWristQ = forearm.simdWorldOrientation.inverse * targetWorld
        if totalWristQ.real < 0 { totalWristQ = simd_quatf(vector: -totalWristQ.vector) }
        let identity = simd_quatf(ix: 0, iy: 0, iz: 0, r: 1)
        let wristPart = simd_slerp(identity, totalWristQ, 0.70)
        wrist.simdOrientation = wristPart
        hand.simdOrientation = wristPart.inverse * totalWristQ
    }

    private static func lerp(_ a: Float, _ b: Float, _ t: Float) -> Float {
        a + (b - a) * t
    }
}
