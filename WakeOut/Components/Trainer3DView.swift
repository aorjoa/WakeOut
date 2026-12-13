import SceneKit
import SwiftUI
import UIKit

/// Builds a warm Pixar-style porcelain 3D studio scene containing the rigged `KaiBase.usdz` trainer.
enum Trainer3DSceneBuilder {
    static let matTopY: Float = 0.016

    static func makeScene() -> (scene: SCNScene, rig: Trainer3DRig, cameraNode: SCNNode) {
        let scene = SCNScene()
        scene.background.contents = UIColor.clear

        let rig = Trainer3DRig()
        scene.rootNode.addChildNode(rig.rootNode)
        scene.rootNode.addChildNode(rig.benchProp)
        scene.rootNode.addChildNode(rig.matProp)

        // Crisp, ultra-smooth light pastel blue circular rug ("ฟ้าพาสเทลอ่อน")
        let rugGeom = SCNCylinder(radius: 1.35, height: 0.012)
        rugGeom.radialSegmentCount = 96
        let rugMat = SCNMaterial()
        rugMat.lightingModel = .physicallyBased
        rugMat.diffuse.contents = UIColor(red: 0.81, green: 0.91, blue: 1.00, alpha: 1.0) // Light pastel sky blue #CFE8FF
        rugMat.roughness.contents = NSNumber(value: 0.95)
        rugMat.metalness.contents = NSNumber(value: 0.0)
        rugGeom.materials = [rugMat]
        let rugNode = SCNNode(geometry: rugGeom)
        rugNode.position = SCNVector3(0, -0.006, 0) // Top surface sits flush at y = 0.000
        scene.rootNode.addChildNode(rugNode)

        // Subtle soft pastel blue stitched border ring around the circular rug
        let rimGeom = SCNTorus(ringRadius: 1.35, pipeRadius: 0.008)
        rimGeom.ringSegmentCount = 96
        rimGeom.pipeSegmentCount = 16
        let rimMat = SCNMaterial()
        rimMat.lightingModel = .physicallyBased
        rimMat.diffuse.contents = UIColor(red: 0.68, green: 0.84, blue: 0.98, alpha: 1.0) // Soft sky border #AED6FA
        rimMat.roughness.contents = NSNumber(value: 0.92)
        rimGeom.materials = [rimMat]
        let rimNode = SCNNode(geometry: rimGeom)
        rimNode.position = SCNVector3(0, -0.004, 0)
        scene.rootNode.addChildNode(rimNode)

        // 3-Point Warm Pixar Studio Lighting (shadow-free for a clean bright look)
        let keyLightNode = SCNNode()
        let keyLight = SCNLight()
        keyLight.type = .directional
        keyLight.color = UIColor(red: 1.0, green: 0.97, blue: 0.93, alpha: 1.0)
        keyLight.intensity = 1150
        keyLight.castsShadow = false
        keyLightNode.light = keyLight
        keyLightNode.eulerAngles = SCNVector3(-0.82, 0.52, 0)
        scene.rootNode.addChildNode(keyLightNode)

        let fillLightNode = SCNNode()
        let fillLight = SCNLight()
        fillLight.type = .directional
        fillLight.color = UIColor(red: 0.85, green: 0.92, blue: 1.0, alpha: 1.0)
        fillLight.intensity = 520
        fillLightNode.light = fillLight
        fillLightNode.eulerAngles = SCNVector3(-0.48, -1.10, 0)
        scene.rootNode.addChildNode(fillLightNode)

        let rimLightNode = SCNNode()
        let rimLight = SCNLight()
        rimLight.type = .directional
        rimLight.color = UIColor(red: 1.0, green: 0.87, blue: 0.82, alpha: 1.0)
        rimLight.intensity = 450
        rimLightNode.light = rimLight
        rimLightNode.eulerAngles = SCNVector3(-0.38, Float.pi - 0.35, 0)
        scene.rootNode.addChildNode(rimLightNode)

        let ambientNode = SCNNode()
        let ambient = SCNLight()
        ambient.type = .ambient
        ambient.color = UIColor(red: 0.96, green: 0.96, blue: 0.99, alpha: 1.0)
        ambient.intensity = 340
        ambientNode.light = ambient
        scene.rootNode.addChildNode(ambientNode)

        let cameraNode = SCNNode()
        let camera = SCNCamera()
        camera.fieldOfView = 36
        camera.zNear = 0.08
        camera.zFar = 30
        cameraNode.camera = camera
        scene.rootNode.addChildNode(cameraNode)

        return (scene, rig, cameraNode)
    }

    /// Positions the orbit camera around `spec.target`:
    /// - Full 360° horizontal rotation (`azimuth`)
    /// - Supports top-down overhead inspection (up to ~81° elevation)
    /// - Strictly prevents camera from ever going below horizontal or penetrating the floor/mat (`y >= 0.22m`)
    static func positionCamera(
        _ cameraNode: SCNNode,
        spec: TrainerCameraSpec,
        azimuthOffset: Float,
        elevation: Float,
        zoomScale: Float = 1.0
    ) {
        let clampedZoom = max(0.72, min(1.45, zoomScale))
        let d = spec.distance * clampedZoom

        // Enforce strict lower bound so camera stays cleanly above the studio floor & mat
        let minCameraY: Float = 0.22
        let floorSafeSine = max(0, min(0.95, (minCameraY - spec.target.y) / max(0.5, d)))
        let minElevation = max(0.08, asin(floorSafeSine)) // >= ~4.6° above horizontal & >= minCameraY
        let maxElevation: Float = 1.42                    // ~81.4° overhead top-down view

        let safeElevation = max(minElevation, min(maxElevation, elevation))
        let azimuth = spec.defaultAzimuth + azimuthOffset

        let x = spec.target.x + d * cos(safeElevation) * sin(azimuth)
        let y = max(minCameraY, spec.target.y + d * sin(safeElevation))
        let z = spec.target.z + d * cos(safeElevation) * cos(azimuth)

        cameraNode.position = SCNVector3(x, y, z)
        cameraNode.look(at: spec.target, up: SCNVector3(0, 1, 0), localFront: SCNVector3(0, 0, -1))
    }
}

/// Interactive real-time 60fps SceneKit view for the 3D trainer.
/// - Drag horizontally for 360° rotation, drag vertically to inspect from top-down overhead (locked above floor).
/// - Pinch to zoom in/out cleanly.
/// - Cleanly claims drags started inside the 3D viewport so vertical tilt never fights outer ScrollViews.
struct Trainer3DSceneView: UIViewRepresentable {
    let mode: Trainer3DPoseMode
    var isPlaying: Bool
    var isSlowMotion: Bool
    var customCycleDuration: Double? = nil
    var interactiveOrbit: Bool = true
    var cameraResetToken: Int = 0
    var phaseResetToken: Int = 0
    var onPhaseUpdate: ((Double) -> Void)? = nil
    var onRepCompleted: (() -> Void)? = nil

    func makeCoordinator() -> Coordinator {
        Coordinator(
            mode: mode,
            isPlaying: isPlaying,
            isSlowMotion: isSlowMotion,
            customCycleDuration: customCycleDuration,
            onPhaseUpdate: onPhaseUpdate,
            onRepCompleted: onRepCompleted
        )
    }

    func makeUIView(context: Context) -> SCNView {
        let scnView = SCNView()
        scnView.scene = context.coordinator.scene
        scnView.pointOfView = context.coordinator.cameraNode
        scnView.backgroundColor = .clear
        scnView.antialiasingMode = .multisampling4X
        scnView.autoenablesDefaultLighting = false
        scnView.allowsCameraControl = false
        scnView.rendersContinuously = true
        scnView.preferredFramesPerSecond = 60
        scnView.delegate = context.coordinator

        if interactiveOrbit {
            let pan = UIPanGestureRecognizer(target: context.coordinator, action: #selector(Coordinator.handlePan(_:)))
            pan.maximumNumberOfTouches = 1
            pan.delegate = context.coordinator
            scnView.addGestureRecognizer(pan)

            let pinch = UIPinchGestureRecognizer(target: context.coordinator, action: #selector(Coordinator.handlePinch(_:)))
            pinch.delegate = context.coordinator
            scnView.addGestureRecognizer(pinch)
        }

        context.coordinator.applyCurrentPose(phase: 0)
        return scnView
    }

    func updateUIView(_ uiView: SCNView, context: Context) {
        let coord = context.coordinator
        let modeChanged = (coord.mode != mode)
        coord.mode = mode
        coord.isPlaying = isPlaying
        coord.isSlowMotion = isSlowMotion
        coord.customCycleDuration = customCycleDuration
        coord.onPhaseUpdate = onPhaseUpdate
        coord.onRepCompleted = onRepCompleted

        if coord.lastPhaseResetToken != phaseResetToken {
            coord.lastPhaseResetToken = phaseResetToken
            coord.phase = 0
            coord.lastReportedEffort = nil
            coord.applyCurrentPose(phase: 0)
        }

        if modeChanged || coord.lastResetToken != cameraResetToken {
            coord.lastResetToken = cameraResetToken
            coord.resetCameraToModeDefault()
            if modeChanged {
                coord.phase = 0
                coord.lastReportedEffort = nil
            }
            coord.applyCurrentPose(phase: coord.phase)
        }
        uiView.isPlaying = true
    }

    final class Coordinator: NSObject, SCNSceneRendererDelegate, UIGestureRecognizerDelegate {
        let scene: SCNScene
        let rig: Trainer3DRig
        let cameraNode: SCNNode

        var mode: Trainer3DPoseMode
        var isPlaying: Bool
        var isSlowMotion: Bool
        var customCycleDuration: Double?
        var onPhaseUpdate: ((Double) -> Void)?
        var onRepCompleted: (() -> Void)?
        var lastResetToken: Int = 0
        var lastPhaseResetToken: Int = 0

        var azimuthOffset: Float = 0
        var elevation: Float = 0.25
        var zoomScale: Float = 1.0
        var phase: Double = 0
        private var lastRenderTime: TimeInterval? = nil
        var lastReportedEffort: Bool? = nil

        init(
            mode: Trainer3DPoseMode,
            isPlaying: Bool,
            isSlowMotion: Bool,
            customCycleDuration: Double?,
            onPhaseUpdate: ((Double) -> Void)?,
            onRepCompleted: (() -> Void)?
        ) {
            let built = Trainer3DSceneBuilder.makeScene()
            self.scene = built.scene
            self.rig = built.rig
            self.cameraNode = built.cameraNode
            self.mode = mode
            self.isPlaying = isPlaying
            self.isSlowMotion = isSlowMotion
            self.customCycleDuration = customCycleDuration
            self.onPhaseUpdate = onPhaseUpdate
            self.onRepCompleted = onRepCompleted
            super.init()
            resetCameraToModeDefault()
        }

        func resetCameraToModeDefault() {
            let spec = Trainer3DAnimator.cameraSpec(for: mode)
            azimuthOffset = 0
            elevation = spec.defaultElevation
            zoomScale = 1.0
            updateCamera()
        }

        func updateCamera() {
            let spec = Trainer3DAnimator.cameraSpec(for: mode)
            // Keep elevation strictly above floor & up to ~81° overhead
            let d = spec.distance * zoomScale
            let floorSafeSine = max(0, min(0.95, (0.22 - spec.target.y) / max(0.5, d)))
            let minElevation = max(0.08, asin(floorSafeSine))
            elevation = max(minElevation, min(1.42, elevation))

            Trainer3DSceneBuilder.positionCamera(
                cameraNode,
                spec: spec,
                azimuthOffset: azimuthOffset,
                elevation: elevation,
                zoomScale: zoomScale
            )
        }

        func applyCurrentPose(phase: Double) {
            Trainer3DAnimator.apply(mode: mode, to: rig, phase: phase)
        }

        @objc func handlePan(_ gesture: UIPanGestureRecognizer) {
            guard let view = gesture.view else { return }
            let delta = gesture.translation(in: view)
            gesture.setTranslation(.zero, in: view)

            // Drag right -> spin clockwise; drag down -> tilt camera UP to overhead top-down view
            azimuthOffset -= Float(delta.x) * 0.011
            elevation += Float(delta.y) * 0.0085
            updateCamera()
        }

        @objc func handlePinch(_ gesture: UIPinchGestureRecognizer) {
            guard gesture.state == .changed else { return }
            let factor = Float(gesture.scale)
            gesture.scale = 1.0
            if factor > 0.01 {
                zoomScale = max(0.72, min(1.45, zoomScale / factor))
                updateCamera()
            }
        }

        // Prevent outer ScrollView from stealing drags/pinches inside the 3D viewport
        func gestureRecognizer(
            _ gestureRecognizer: UIGestureRecognizer,
            shouldRecognizeSimultaneouslyWith otherGestureRecognizer: UIGestureRecognizer
        ) -> Bool {
            // Allow our own pan + pinch together, but block parent UIScrollView pan
            if otherGestureRecognizer.view === gestureRecognizer.view {
                return true
            }
            return false
        }

        func gestureRecognizer(
            _ gestureRecognizer: UIGestureRecognizer,
            shouldBeRequiredToFailBy otherGestureRecognizer: UIGestureRecognizer
        ) -> Bool {
            // Give our 3D orbit pan priority over parent SwiftUI ScrollView pan
            return otherGestureRecognizer is UIPanGestureRecognizer && otherGestureRecognizer.view !== gestureRecognizer.view
        }

        func renderer(_ renderer: any SCNSceneRenderer, updateAtTime time: TimeInterval) {
            defer { lastRenderTime = time }
            guard let prev = lastRenderTime else { return }
            let dt = min(0.05, max(0, time - prev))

            if isPlaying {
                let cycleDuration: Double
                switch mode {
                case .aPoseShowcase:
                    cycleDuration = 3.2
                case .exercise:
                    if let customCycleDuration {
                        cycleDuration = customCycleDuration
                    } else {
                        cycleDuration = isSlowMotion ? 4.4 : 2.3
                    }
                }
                let nextPhase = phase + dt / cycleDuration
                let wrappedRep = nextPhase >= 1.0
                phase = nextPhase.truncatingRemainder(dividingBy: 1.0)
                applyCurrentPose(phase: phase)

                if wrappedRep {
                    DispatchQueue.main.async { [weak self] in
                        self?.onRepCompleted?()
                    }
                }

                let isEffort = phase < 0.5
                if isEffort != lastReportedEffort {
                    lastReportedEffort = isEffort
                    let reportPhase = phase
                    DispatchQueue.main.async { [weak self] in
                        self?.onPhaseUpdate?(reportPhase)
                    }
                }
            }
        }
    }
}

/// Offscreen Metal/SceneKit snapshot cache so scrolling lists of 3D exercise thumbnails run at silky 120fps.
final class Trainer3DSnapshotCache {
    static let shared = Trainer3DSnapshotCache()
    private var cache: [String: UIImage] = [:]
    private let lock = NSLock()
    private lazy var rendererPair: (renderer: SCNRenderer, rig: Trainer3DRig, cameraNode: SCNNode) = {
        let built = Trainer3DSceneBuilder.makeScene()
        let renderer = SCNRenderer(device: MTLCreateSystemDefaultDevice(), options: nil)
        renderer.scene = built.scene
        renderer.pointOfView = built.cameraNode
        renderer.autoenablesDefaultLighting = false
        return (renderer, built.rig, built.cameraNode)
    }()

    private init() {}

    func snapshot(for exercise: Exercise, size: CGSize = CGSize(width: 240, height: 240)) -> UIImage {
        let key = "\(exercise.id)_\(Int(size.width))x\(Int(size.height))"
        lock.lock()
        if let existing = cache[key] {
            lock.unlock()
            return existing
        }

        let mode = Trainer3DPoseMode.exercise(exercise)
        let spec = Trainer3DAnimator.cameraSpec(for: mode)
        Trainer3DSceneBuilder.positionCamera(
            rendererPair.cameraNode,
            spec: spec,
            azimuthOffset: 0,
            elevation: spec.defaultElevation,
            zoomScale: 1.0
        )
        Trainer3DAnimator.apply(mode: mode, to: rendererPair.rig, phase: Trainer3DAnimator.thumbnailPhase(for: exercise))

        let image = rendererPair.renderer.snapshot(atTime: 0, with: size, antialiasingMode: .multisampling4X)
        cache[key] = image
        lock.unlock()
        return image
    }
}

/// Lightweight cached 3D pose thumbnail for cards & "Next Up" previews.
struct Trainer3DThumbnailView: View {
    let exercise: Exercise
    @State private var renderedImage: UIImage? = nil

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 14, style: .continuous)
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

            if let renderedImage {
                Image(uiImage: renderedImage)
                    .resizable()
                    .scaledToFit()
                    .padding(2)
            } else {
                ProgressView()
                    .tint(AorColor.coralAccent)
            }
        }
        .overlay(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .strokeBorder(AorColor.borderSubtle, lineWidth: 1)
        )
        .onAppear {
            guard renderedImage == nil else { return }
            let targetExercise = exercise
            DispatchQueue.global(qos: .userInitiated).async {
                let img = Trainer3DSnapshotCache.shared.snapshot(for: targetExercise)
                DispatchQueue.main.async {
                    renderedImage = img
                }
            }
        }
    }
}
