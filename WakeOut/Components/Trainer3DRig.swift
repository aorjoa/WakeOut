import SceneKit
import UIKit
import simd

/// Articulated hand pose presets driven directly by the 30 real finger bones in `KaiBase.usdz`.
enum TrainerHandPose {
    case relaxed
    case dumbbellGrip
    case flatPalm
    case cuppedBall
    case templeTouch
}

/// Loads the rigged 53-bone `KaiBase.usdz` 3D character (including full wrist + 30 finger bones),
/// attaches 3D workout props, and installs a bind-pose anatomical skin shader so
/// exercised muscles glow directly on Kai's real 3D skin mesh with zero floating markers.
final class Trainer3DRig {
    struct FingerChain {
        let j1: SCNNode
        let j2: SCNNode
        let j3: SCNNode
        var all: [SCNNode] { [j1, j2, j3] }
    }

    struct HandBones {
        let wrist: SCNNode
        let hand: SCNNode
        let thumb: FingerChain
        let index: FingerChain
        let middle: FingerChain
        let ring: FingerChain
        let little: FingerChain

        var allFingerJoints: [SCNNode] {
            thumb.all + index.all + middle.all + ring.all + little.all
        }
    }

    let rootNode = SCNNode()

    // Skeleton bones from KaiBase.usdz (KaiRig — 53 bones)
    let hips: SCNNode
    let spine: SCNNode
    let chest: SCNNode
    let neck: SCNNode
    let head: SCNNode

    let clavicleL: SCNNode
    let armL: SCNNode
    let forearmL: SCNNode
    let wristL: SCNNode
    let handL: SCNNode
    let leftHandBones: HandBones

    let clavicleR: SCNNode
    let armR: SCNNode
    let forearmR: SCNNode
    let wristR: SCNNode
    let handR: SCNNode
    let rightHandBones: HandBones

    let thighL: SCNNode
    let shinL: SCNNode
    let footL: SCNNode
    let toeL: SCNNode

    let thighR: SCNNode
    let shinR: SCNNode
    let footR: SCNNode
    let toeR: SCNNode

    let hipsRestPosition: SCNVector3

    // Props
    let leftDumbbell = SCNNode()
    let rightDumbbell = SCNNode()
    let medicineBall = SCNNode()
    let benchProp = SCNNode()
    let matProp = SCNNode()

    // Exact measured anatomical rest frames from the real `little_01 -> index_01` knuckle line in `KaiBase.usdz`
    static let handLThumbAxis = simd_normalize(SIMD3<Float>(-0.8202, 0, 0.5721))
    static let handLFingerAxis = SIMD3<Float>(0, -1, 0)
    static let handLPalmNormal = simd_normalize(SIMD3<Float>(-0.5721, 0, -0.8202))

    static let handRThumbAxis = simd_normalize(SIMD3<Float>(0.8202, 0, 0.5721))
    static let handRFingerAxis = SIMD3<Float>(0, -1, 0)
    static let handRPalmNormal = simd_normalize(SIMD3<Float>(0.5721, 0, -0.8202))

    private var bodyMaterial: SCNMaterial?
    private let coralColor = UIColor(red: 1.00, green: 0.41, blue: 0.36, alpha: 1.0)

    init() {
        let modelURL = Bundle.main.url(forResource: "KaiBase", withExtension: "usdz", subdirectory: "Models")
            ?? Bundle.main.url(forResource: "KaiBase", withExtension: "usdz")

        if let modelURL, let loadedScene = try? SCNScene(url: modelURL, options: nil) {
            for child in loadedScene.rootNode.childNodes {
                rootNode.addChildNode(child)
            }
        }

        let root = rootNode
        func bone(_ name: String) -> SCNNode {
            root.childNode(withName: name, recursively: true) ?? SCNNode()
        }
        func finger(_ prefix: String, side: String) -> FingerChain {
            FingerChain(
                j1: bone("\(prefix)_01_\(side)"),
                j2: bone("\(prefix)_02_\(side)"),
                j3: bone("\(prefix)_03_\(side)")
            )
        }

        hips = bone("hips")
        spine = bone("spine")
        chest = bone("chest")
        neck = bone("neck")
        head = bone("head")

        clavicleL = bone("clavicle_L")
        armL = bone("arm_L")
        forearmL = bone("forearm_L")
        wristL = bone("wrist_L")
        handL = bone("hand_L")
        leftHandBones = HandBones(
            wrist: wristL,
            hand: handL,
            thumb: finger("thumb", side: "L"),
            index: finger("index", side: "L"),
            middle: finger("middle", side: "L"),
            ring: finger("ring", side: "L"),
            little: finger("little", side: "L")
        )

        clavicleR = bone("clavicle_R")
        armR = bone("arm_R")
        forearmR = bone("forearm_R")
        wristR = bone("wrist_R")
        handR = bone("hand_R")
        rightHandBones = HandBones(
            wrist: wristR,
            hand: handR,
            thumb: finger("thumb", side: "R"),
            index: finger("index", side: "R"),
            middle: finger("middle", side: "R"),
            ring: finger("ring", side: "R"),
            little: finger("little", side: "R")
        )

        thighL = bone("thigh_L")
        shinL = bone("shin_L")
        footL = bone("foot_L")
        toeL = bone("toe_L")

        thighR = bone("thigh_R")
        shinR = bone("shin_R")
        footR = bone("foot_R")
        toeR = bone("toe_R")

        hipsRestPosition = hips.position

        installAnatomicalMuscleShader()
        buildProps()
        applyAPose()
    }

    // MARK: - Skinned Anatomical Skin-Surface Muscle Highlight Shader

    /// Bakes Kai's exact bind-pose `(x, y, z)` into vertex color so our Metal surface shader
    /// can highlight every exercised muscle group directly on Kai's real 3D skin regardless of pose.
    private func installAnatomicalMuscleShader() {
        guard let bodyNode = rootNode.childNode(withName: "Body", recursively: true),
              let oldGeom = bodyNode.geometry,
              let posSrc = oldGeom.sources(for: .vertex).first else {
            return
        }

        let count = posSrc.vectorCount
        var bindColors = [SIMD4<Float>](repeating: .zero, count: count)
        posSrc.data.withUnsafeBytes { raw in
            for i in 0..<count {
                let off = posSrc.dataOffset + i * posSrc.dataStride
                let x = raw.loadUnaligned(fromByteOffset: off, as: Float.self)
                let y = raw.loadUnaligned(fromByteOffset: off + 4, as: Float.self)
                let z = raw.loadUnaligned(fromByteOffset: off + 8, as: Float.self)
                // Encode bind-pose coords cleanly into [0, 1] range
                bindColors[i] = SIMD4<Float>(x + 0.5, y * 0.5, z + 0.5, 1.0)
            }
        }

        let colorData = bindColors.withUnsafeBufferPointer { Data(buffer: $0) }
        let colorSrc = SCNGeometrySource(
            data: colorData,
            semantic: .color,
            vectorCount: count,
            usesFloatComponents: true,
            componentsPerVector: 4,
            bytesPerComponent: MemoryLayout<Float>.size,
            dataOffset: 0,
            dataStride: MemoryLayout<SIMD4<Float>>.size
        )

        var newSources = oldGeom.sources.filter { $0.semantic != .color }
        newSources.append(colorSrc)
        let newGeom = SCNGeometry(sources: newSources, elements: oldGeom.elements)
        newGeom.materials = oldGeom.materials.map { $0.copy() as! SCNMaterial }

        let oldSkinner = bodyNode.skinner
        bodyNode.geometry = newGeom
        if let sk = oldSkinner {
            bodyNode.skinner = SCNSkinner(
                baseGeometry: newGeom,
                bones: sk.bones,
                boneInverseBindTransforms: sk.boneInverseBindTransforms,
                boneWeights: sk.boneWeights,
                boneIndices: sk.boneIndices
            )
        }

        guard let mat = newGeom.firstMaterial else { return }
        if mat.normal.contents is UIColor {
            mat.normal.contents = nil
        }
        mat.lightingModel = .physicallyBased

        let geomShader = """
        #pragma varyings
        float3 v_bindPos;
        #pragma body
        out.v_bindPos = float3(_geometry.color.x - 0.5, _geometry.color.y * 2.0, _geometry.color.z - 0.5);
        _geometry.color = float4(1.0);
        """

        // Exact anatomical regions measured on KaiBase.usdz bind pose:
        // Primary weights live in [0.55..1.0] (vivid coral-red), Secondary in (0.0..0.45] (warm amber-peach).
        let surfShader = """
        #pragma arguments
        float u_biceps;
        float u_triceps;
        float u_forearms;
        float u_shoulders;
        float u_chest;
        float u_upperAbs;
        float u_lowerAbs;
        float u_obliques;
        #pragma varyings
        float3 v_bindPos;
        #pragma body
        float3 p = in.v_bindPos;
        float3 q = float3(abs(p.x), p.y, p.z);

        // Keep shorts waistband (y < 0.975) and smartwatch on left wrist completely untouched
        float aboveShorts = smoothstep(0.968, 0.998, p.y);
        float armMask = smoothstep(0.185, 0.215, q.x);
        float torsoMask = 1.0 - smoothstep(0.165, 0.205, q.x);

        // 1. Biceps (anterior upper arm belly along arm_L -> forearm_L)
        float3 bicA = float3(0.222, 1.340, 0.034);
        float3 bicBA = float3(0.292, 1.205, 0.024) - bicA;
        float dBic = length((q - bicA) - bicBA * clamp(dot(q - bicA, bicBA) / dot(bicBA, bicBA), 0.0, 1.0));
        float mBic = smoothstep(0.076, 0.028, dBic) * armMask * smoothstep(-0.015, 0.015, p.z);

        // 2. Triceps (full posterior upper arm horseshoe from shoulder to elbow)
        float3 triA = float3(0.220, 1.355, -0.042);
        float3 triBA = float3(0.295, 1.198, -0.046) - triA;
        float dTri = length((q - triA) - triBA * clamp(dot(q - triA, triBA) / dot(triBA, triBA), 0.0, 1.0));
        float mTri = smoothstep(0.080, 0.028, dTri) * armMask * smoothstep(0.015, -0.018, p.z);

        // 3. Forearms (upper-mid forearm wrapping brachioradialis, stopping cleanly above smartwatch)
        float3 forA = float3(0.310, 1.165, 0.004);
        float3 forBA = float3(0.372, 1.032, 0.028) - forA;
        float dFore = length((q - forA) - forBA * clamp(dot(q - forA, forBA) / dot(forBA, forBA), 0.0, 1.0));
        float mFore = smoothstep(0.066, 0.024, dFore) * smoothstep(0.998, 1.028, p.y);

        // 4. Shoulders (full rounded deltoid caps wrapping outer-top shoulder)
        float dSh = length((q - float3(0.212, 1.402, -0.004)) / float3(0.094, 0.080, 0.088));
        float mSh = smoothstep(1.0, 0.35, dSh) * smoothstep(1.315, 1.355, p.y) * smoothstep(0.135, 0.175, q.x);

        // 5. Chest (full sculpted front pectorals)
        float dCh = length((q - float3(0.092, 1.312, 0.105)) / float3(0.105, 0.078, 0.082));
        float mCh = smoothstep(1.0, 0.32, dCh) * torsoMask * smoothstep(0.020, 0.060, p.z);

        // 6. Upper Abs (upper 4-pack rectus abdominis — visible from both front & 3/4 side views)
        float dUAb = length((p - float3(0.0, 1.175, 0.112)) / float3(0.112, 0.086, 0.092));
        float mUAb = smoothstep(1.0, 0.30, dUAb) * torsoMask * smoothstep(0.015, 0.055, p.z);

        // 7. Lower Abs (lower abs above charcoal shorts waistband)
        float dLAb = length((p - float3(0.0, 1.045, 0.110)) / float3(0.106, 0.078, 0.092));
        float mLAb = smoothstep(1.0, 0.30, dLAb) * aboveShorts * torsoMask * smoothstep(0.015, 0.055, p.z);

        // 8. Obliques (external obliques along left & right waist flanks)
        float dObl = length((q - float3(0.134, 1.115, 0.032)) / float3(0.068, 0.125, 0.095));
        float mObl = smoothstep(1.0, 0.30, dObl) * aboveShorts * torsoMask * smoothstep(-0.055, -0.005, p.z);

        // Separate Primary (> 0.5) vs Secondary (<= 0.5) intensities cleanly
        float pri = 0.0;
        float sec = 0.0;

        pri = max(pri, mBic  * (u_biceps    > 0.5 ? u_biceps    : 0.0));
        sec = max(sec, mBic  * (u_biceps    <= 0.5 ? u_biceps   : 0.0));

        pri = max(pri, mTri  * (u_triceps   > 0.5 ? u_triceps   : 0.0));
        sec = max(sec, mTri  * (u_triceps   <= 0.5 ? u_triceps  : 0.0));

        pri = max(pri, mFore * (u_forearms  > 0.5 ? u_forearms  : 0.0));
        sec = max(sec, mFore * (u_forearms  <= 0.5 ? u_forearms : 0.0));

        pri = max(pri, mSh   * (u_shoulders > 0.5 ? u_shoulders : 0.0));
        sec = max(sec, mSh   * (u_shoulders <= 0.5 ? u_shoulders: 0.0));

        pri = max(pri, mCh   * (u_chest     > 0.5 ? u_chest     : 0.0));
        sec = max(sec, mCh   * (u_chest     <= 0.5 ? u_chest    : 0.0));

        pri = max(pri, mUAb  * (u_upperAbs  > 0.5 ? u_upperAbs  : 0.0));
        sec = max(sec, mUAb  * (u_upperAbs  <= 0.5 ? u_upperAbs : 0.0));

        pri = max(pri, mLAb  * (u_lowerAbs  > 0.5 ? u_lowerAbs  : 0.0));
        sec = max(sec, mLAb  * (u_lowerAbs  <= 0.5 ? u_lowerAbs : 0.0));

        pri = max(pri, mObl  * (u_obliques  > 0.5 ? u_obliques  : 0.0));
        sec = max(sec, mObl  * (u_obliques  <= 0.5 ? u_obliques : 0.0));

        // Rich crimson-coral for primary target muscles, warm amber for secondary support muscles
        float3 primaryCoral = float3(0.96, 0.14, 0.12);
        float3 secondaryAmber = float3(0.98, 0.48, 0.10);

        float sMix = clamp(sec * 1.35, 0.0, 0.55);
        _surface.diffuse.rgb = mix(_surface.diffuse.rgb, secondaryAmber, sMix);
        _surface.emission.rgb += secondaryAmber * (sMix * 0.14);

        float pMix = clamp(pri * 0.94, 0.0, 0.88);
        _surface.diffuse.rgb = mix(_surface.diffuse.rgb, primaryCoral, pMix);
        _surface.emission.rgb += primaryCoral * (pMix * 0.22);
        """

        mat.shaderModifiers = [.geometry: geomShader, .surface: surfShader]
        bodyMaterial = mat
        updateMuscleHighlights(primary: [], secondary: [], intensity: 0)
    }

    func updateMuscleHighlights(primary: [TargetMuscle], secondary: [TargetMuscle], intensity: Float) {
        guard let mat = bodyMaterial else { return }
        let primaryStrength = max(0.62, min(1.0, 0.62 + 0.38 * intensity))
        let secondaryStrength: Float = 0.38

        func val(for muscle: TargetMuscle) -> Float {
            if primary.contains(muscle) { return primaryStrength }
            if secondary.contains(muscle) { return secondaryStrength }
            return 0.0
        }

        mat.setValue(NSNumber(value: val(for: .biceps)), forKey: "u_biceps")
        mat.setValue(NSNumber(value: val(for: .triceps)), forKey: "u_triceps")
        mat.setValue(NSNumber(value: val(for: .forearms)), forKey: "u_forearms")
        mat.setValue(NSNumber(value: val(for: .shoulders)), forKey: "u_shoulders")
        mat.setValue(NSNumber(value: val(for: .chest)), forKey: "u_chest")
        mat.setValue(NSNumber(value: val(for: .upperAbs)), forKey: "u_upperAbs")
        mat.setValue(NSNumber(value: val(for: .lowerAbs)), forKey: "u_lowerAbs")
        mat.setValue(NSNumber(value: val(for: .obliques)), forKey: "u_obliques")
    }

    // MARK: - Real 30-Bone Articulated Hand Poses (Fingers & Thumbs)

    /// Drives all 30 finger & thumb phalange bones symmetrically on Left & Right hands using
    /// cross-product anatomical axes (`curlAxis`, `spreadAxis`, `opposeAxis`) so Left & Right are 100% mirror-exact!
    func applyHandPose(_ pose: TrainerHandPose) {
        applyHandPose(pose, to: leftHandBones, isLeft: true)
        applyHandPose(pose, to: rightHandBones, isLeft: false)
    }

    private func applyHandPose(_ pose: TrainerHandPose, to hb: HandBones, isLeft: Bool) {
        let knuckle = isLeft ? Self.handLThumbAxis : Self.handRThumbAxis
        let finger = isLeft ? Self.handLFingerAxis : Self.handRFingerAxis
        let palm = isLeft ? Self.handLPalmNormal : Self.handRPalmNormal

        // Pure vector-product axes guarantee 100% mirror-exact rotation directions on both L & R hands:
        let curlAxis = simd_normalize(simd_cross(finger, palm))      // +angle curls fingers INTO palm
        let spreadAxis = simd_normalize(simd_cross(finger, knuckle)) // +angle spreads toward thumb, -angle toward pinky
        let opposeAxis = simd_normalize(simd_cross(knuckle, palm))   // +angle swings thumb forward in front of palm

        func setFinger(_ f: FingerChain, a1: Float, a2: Float, a3: Float, spread: Float = 0) {
            let qSpread = spread != 0 ? simd_quatf(angle: spread, axis: spreadAxis) : simd_quatf(ix: 0, iy: 0, iz: 0, r: 1)
            f.j1.simdOrientation = qSpread * simd_quatf(angle: a1, axis: curlAxis)
            f.j2.simdOrientation = simd_quatf(angle: a2, axis: curlAxis)
            f.j3.simdOrientation = simd_quatf(angle: a3, axis: curlAxis)
        }

        switch pose {
        case .relaxed:
            setFinger(hb.index,  a1: 0.12, a2: 0.22, a3: 0.16, spread:  0.03)
            setFinger(hb.middle, a1: 0.16, a2: 0.26, a3: 0.18, spread:  0.00)
            setFinger(hb.ring,   a1: 0.20, a2: 0.30, a3: 0.20, spread: -0.03)
            setFinger(hb.little, a1: 0.24, a2: 0.34, a3: 0.22, spread: -0.06)
            hb.thumb.j1.simdOrientation = simd_quatf(angle: 0.18, axis: opposeAxis)
            hb.thumb.j2.simdOrientation = simd_quatf(angle: 0.12, axis: opposeAxis)
            hb.thumb.j3.simdOrientation = simd_quatf(angle: 0.14, axis: opposeAxis)

        case .dumbbellGrip:
            // Calibrated millimeter-exact closed fist around r=0.0155m bar centered at (finger=+0.004, palm=+0.034):
            // All 4 fingers wrap completely around the front of the steel handle with zero bar clipping!
            setFinger(hb.index,  a1: 0.88, a2: 1.50, a3: 1.32)
            setFinger(hb.middle, a1: 0.90, a2: 1.52, a3: 1.34)
            setFinger(hb.ring,   a1: 0.88, a2: 1.50, a3: 1.32)
            setFinger(hb.little, a1: 0.78, a2: 1.42, a3: 1.24)
            // Thumb wraps diagonally OVER the front of the bar & locks across the curled index/middle fingers!
            hb.thumb.j1.simdOrientation = simd_quatf(angle: 0.96, axis: opposeAxis) * simd_quatf(angle: 0.44, axis: curlAxis) * simd_quatf(angle: -0.16, axis: spreadAxis)
            hb.thumb.j2.simdOrientation = simd_quatf(angle: 0.56, axis: opposeAxis) * simd_quatf(angle: 0.24, axis: curlAxis)
            hb.thumb.j3.simdOrientation = simd_quatf(angle: 0.68, axis: opposeAxis)

        case .flatPalm:
            // Crisp flat palm with slight athletic finger splay for stable push-up / dip / plank contact
            setFinger(hb.index,  a1: -0.05, a2: -0.04, a3: -0.04, spread:  0.07)
            setFinger(hb.middle, a1: -0.05, a2: -0.04, a3: -0.04, spread:  0.01)
            setFinger(hb.ring,   a1: -0.05, a2: -0.04, a3: -0.04, spread: -0.05)
            setFinger(hb.little, a1: -0.05, a2: -0.04, a3: -0.04, spread: -0.11)
            // Thumb stays cleanly flat in the palm plane, abducted naturally inward
            hb.thumb.j1.simdOrientation = simd_quatf(angle: 0.16, axis: spreadAxis) * simd_quatf(angle: -0.08, axis: curlAxis)
            hb.thumb.j2.simdOrientation = simd_quatf(angle: -0.06, axis: opposeAxis)
            hb.thumb.j3.simdOrientation = simd_quatf(angle: -0.04, axis: opposeAxis)

        case .cuppedBall:
            // Gently cupped fingers & opposed thumb hugging the curved coral medicine ball
            setFinger(hb.index,  a1: 0.30, a2: 0.36, a3: 0.28, spread:  0.08)
            setFinger(hb.middle, a1: 0.32, a2: 0.38, a3: 0.30, spread:  0.01)
            setFinger(hb.ring,   a1: 0.32, a2: 0.38, a3: 0.30, spread: -0.06)
            setFinger(hb.little, a1: 0.30, a2: 0.36, a3: 0.28, spread: -0.12)
            hb.thumb.j1.simdOrientation = simd_quatf(angle: 0.38, axis: opposeAxis) * simd_quatf(angle: 0.24, axis: spreadAxis)
            hb.thumb.j2.simdOrientation = simd_quatf(angle: 0.28, axis: opposeAxis)
            hb.thumb.j3.simdOrientation = simd_quatf(angle: 0.25, axis: opposeAxis)

        case .templeTouch:
            // Relaxed gently extended fingers lightly resting beside ears/temples
            setFinger(hb.index,  a1: 0.10, a2: 0.18, a3: 0.14, spread:  0.03)
            setFinger(hb.middle, a1: 0.12, a2: 0.20, a3: 0.16, spread:  0.00)
            setFinger(hb.ring,   a1: 0.16, a2: 0.24, a3: 0.18, spread: -0.03)
            setFinger(hb.little, a1: 0.20, a2: 0.28, a3: 0.20, spread: -0.06)
            hb.thumb.j1.simdOrientation = simd_quatf(angle: 0.22, axis: opposeAxis)
            hb.thumb.j2.simdOrientation = simd_quatf(angle: 0.14, axis: opposeAxis)
            hb.thumb.j3.simdOrientation = simd_quatf(angle: 0.12, axis: opposeAxis)
        }
    }

    // MARK: - 3D Workout Props (Dumbbells, Medicine Ball, Bench, Studio Mat)

    private func makePBRMaterial(color: UIColor, roughness: Float = 0.6, metalness: Float = 0.05) -> SCNMaterial {
        let mat = SCNMaterial()
        mat.lightingModel = .physicallyBased
        mat.diffuse.contents = color
        mat.roughness.contents = NSNumber(value: roughness)
        mat.metalness.contents = NSNumber(value: metalness)
        return mat
    }

    private func buildProps() {
        let handleMat = makePBRMaterial(color: UIColor(red: 0.24, green: 0.26, blue: 0.30, alpha: 1.0), roughness: 0.35, metalness: 0.75)
        let plateMat = makePBRMaterial(color: coralColor, roughness: 0.42, metalness: 0.12)
        let benchTopMat = makePBRMaterial(color: UIColor(red: 0.22, green: 0.24, blue: 0.29, alpha: 1.0), roughness: 0.72)
        let benchLegMat = makePBRMaterial(color: UIColor(red: 0.72, green: 0.74, blue: 0.79, alpha: 1.0), roughness: 0.35, metalness: 0.65)
        let matMain = makePBRMaterial(color: UIColor(red: 0.90, green: 0.92, blue: 0.97, alpha: 1.0), roughness: 0.92)
        let matBorder = makePBRMaterial(color: coralColor.withAlphaComponent(0.75), roughness: 0.85)

        func populateDumbbell(_ container: SCNNode, isLeft: Bool) {
            // Align the dumbbell handle bar EXACTLY along Kai's real `little_01 -> index_01` knuckle axis,
            // seated directly inside the calibrated 3-link finger ring `(finger=+0.004, palm=+0.034)`!
            let bar = SCNNode(geometry: SCNCylinder(radius: 0.0155, height: 0.23))
            bar.geometry?.materials = [handleMat]
            container.addChildNode(bar)

            for side in [-1.0, 1.0] {
                let plate = SCNNode(geometry: SCNCylinder(radius: 0.056, height: 0.036))
                plate.geometry?.materials = [plateMat]
                plate.simdPosition = SIMD3<Float>(0, Float(side) * 0.098, 0)
                container.addChildNode(plate)
            }

            let hb = isLeft ? leftHandBones : rightHandBones
            let thumb = isLeft ? Self.handLThumbAxis : Self.handRThumbAxis
            let finger = isLeft ? Self.handLFingerAxis : Self.handRFingerAxis
            let palm = isLeft ? Self.handLPalmNormal : Self.handRPalmNormal
            container.simdOrientation = simd_quatf(from: SIMD3<Float>(0, 1, 0), to: thumb)
            container.simdPosition = hb.middle.j1.simdPosition + finger * 0.004 + palm * 0.034
            container.isHidden = true
        }

        populateDumbbell(leftDumbbell, isLeft: true)
        handL.addChildNode(leftDumbbell)

        populateDumbbell(rightDumbbell, isLeft: false)
        handR.addChildNode(rightDumbbell)

        let ball = SCNNode(geometry: SCNSphere(radius: 0.095))
        ball.geometry?.materials = [plateMat]
        medicineBall.addChildNode(ball)
        medicineBall.position = SCNVector3(0.105, -0.070, 0.015)
        medicineBall.isHidden = true
        handR.addChildNode(medicineBall)

        let seat = SCNNode(geometry: SCNBox(width: 0.68, height: 0.065, length: 0.36, chamferRadius: 0.02))
        seat.geometry?.materials = [benchTopMat]
        seat.position = SCNVector3(0, 0.48, -0.36)
        benchProp.addChildNode(seat)

        for xSide in [-0.26, 0.26] as [Float] {
            for zOffset in [-0.48, -0.24] as [Float] {
                let leg = SCNNode(geometry: SCNCylinder(radius: 0.022, height: 0.46))
                leg.geometry?.materials = [benchLegMat]
                leg.position = SCNVector3(xSide, 0.23, zOffset)
                benchProp.addChildNode(leg)
            }
        }
        benchProp.isHidden = true

        let matBase = SCNNode(geometry: SCNBox(width: 0.96, height: 0.015, length: 2.25, chamferRadius: 0.007))
        matBase.geometry?.materials = [matMain]
        matBase.position = SCNVector3(0, 0.0085, 0)
        matProp.addChildNode(matBase)

        let matStripe = SCNNode(geometry: SCNBox(width: 0.90, height: 0.002, length: 0.036, chamferRadius: 0.001))
        matStripe.geometry?.materials = [matBorder]
        matStripe.position = SCNVector3(0, 0.0165, 0.98)
        matProp.addChildNode(matStripe)
    }

    // MARK: - Reset & Native A-Pose

    func resetAllJoints() {
        rootNode.position = SCNVector3Zero
        rootNode.eulerAngles = SCNVector3Zero
        hips.position = hipsRestPosition
        hips.eulerAngles = SCNVector3Zero

        let bones = [
            spine, chest, neck, head,
            clavicleL, armL, forearmL, wristL, handL,
            clavicleR, armR, forearmR, wristR, handR,
            thighL, shinL, footL, toeL,
            thighR, shinR, footR, toeR
        ] + leftHandBones.allFingerJoints + rightHandBones.allFingerJoints
        for b in bones {
            b.eulerAngles = SCNVector3Zero
        }

        leftDumbbell.isHidden = true
        rightDumbbell.isHidden = true
        medicineBall.isHidden = true
        benchProp.isHidden = true
    }

    /// Kai's native A-pose with gentle living breathing motion and relaxed articulated fingers.
    func applyAPose(breathe: Float = 0) {
        resetAllJoints()
        applyHandPose(.relaxed)
        hips.position = SCNVector3(hipsRestPosition.x, hipsRestPosition.y + breathe * 0.005, hipsRestPosition.z)
        chest.eulerAngles = SCNVector3(breathe * 0.018, 0, 0)
        armL.eulerAngles = SCNVector3(0, 0, breathe * 0.022)
        armR.eulerAngles = SCNVector3(0, 0, -breathe * 0.022)
        head.eulerAngles = SCNVector3(breathe * 0.022, sin(breathe * 1.4) * 0.04, 0)
        matProp.isHidden = true
    }
}
