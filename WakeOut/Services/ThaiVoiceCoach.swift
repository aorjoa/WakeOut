import AVFoundation
import Foundation

/// Plays studio-quality Thai fitness coaching clips generated with Gemini TTS (bundled as .m4a),
/// paired with crisp synthesized workout chimes.
/// Configures AVAudioSession with `.playback` so audio plays clearly on physical iPhones
/// even when Silent Mode is enabled.
final class ThaiVoiceCoach: NSObject, AVAudioPlayerDelegate {
    static let shared = ThaiVoiceCoach()

    private var voicePlayer: AVAudioPlayer?
    private var chimePlayers: [AVAudioPlayer] = []
    private var onVoiceFinished: ((Bool) -> Void)?

    private override init() {
        super.init()
        configureAudioSession()
    }

    func configureAudioSession() {
        let session = AVAudioSession.sharedInstance()
        do {
            try session.setCategory(
                .playback,
                mode: .spokenAudio,
                options: [.duckOthers, .mixWithOthers]
            )
            try session.setActive(true)
        } catch {
            try? session.setCategory(.playback, options: [.mixWithOthers])
            try? session.setActive(true)
        }
    }

    // MARK: - Bundled Gemini TTS Voice Clips

    enum VoiceClip {
        case coachEnabled
        case getReady
        case countdown(Int) // 3, 2, 1
        case repCount(Int)  // 1 ... 16
        case halfway
        case restStart
        case workoutComplete
        case exerciseStart(exerciseId: String)
        case exerciseGuide(exerciseId: String)

        var fileName: String {
            switch self {
            case .coachEnabled: return "coach_enabled"
            case .getReady: return "get_ready"
            case .countdown(let n): return "count_\(max(1, min(3, n)))"
            case .repCount(let n): return "count_\(max(1, min(16, n)))"
            case .halfway: return "halfway"
            case .restStart: return "rest_start"
            case .workoutComplete: return "workout_complete"
            case .exerciseStart(let id): return "start_\(id)"
            case .exerciseGuide(let id): return "guide_\(id)"
            }
        }
    }

    func playVoice(_ clip: VoiceClip, enabled: Bool, onFinished: ((Bool) -> Void)? = nil) {
        guard enabled else {
            onFinished?(false)
            return
        }

        DispatchQueue.main.async { [weak self] in
            guard let self else { return }
            self.configureAudioSession()

            self.voicePlayer?.stop()
            self.onVoiceFinished = onFinished

            let resourceName = clip.fileName
            let url = Bundle.main.url(forResource: resourceName, withExtension: "m4a", subdirectory: "Voice")
                ?? Bundle.main.url(forResource: resourceName, withExtension: "m4a")

            guard let fileURL = url else {
                self.onVoiceFinished = nil
                onFinished?(false)
                return
            }

            do {
                let player = try AVAudioPlayer(contentsOf: fileURL)
                player.delegate = self
                player.volume = 1.0
                player.prepareToPlay()
                player.play()
                self.voicePlayer = player
            } catch {
                self.onVoiceFinished = nil
                onFinished?(false)
            }
        }
    }

    func stop() {
        DispatchQueue.main.async { [weak self] in
            guard let self else { return }
            self.voicePlayer?.stop()
            self.voicePlayer = nil
            let finish = self.onVoiceFinished
            self.onVoiceFinished = nil
            finish?(false)
        }
    }

    func audioPlayerDidFinishPlaying(_ player: AVAudioPlayer, successfully flag: Bool) {
        if player === voicePlayer {
            let finish = onVoiceFinished
            onVoiceFinished = nil
            DispatchQueue.main.async {
                finish?(flag)
            }
        }
    }

    // MARK: - Crisp Synthesized Workout Sound Effects

    enum SoundCue {
        case countdownTick
        case beatEffort
        case beatReturn
        case startExercise
        case completeSet
        case workoutFinish
    }

    func playCue(_ cue: SoundCue, enabled: Bool) {
        guard enabled else { return }

        DispatchQueue.main.async { [weak self] in
            guard let self else { return }
            self.configureAudioSession()

            let notes: [(freq: Double, duration: Double)]
            let vol: Float
            switch cue {
            case .countdownTick:
                notes = [(784.0, 0.09)]
                vol = 0.65
            case .beatEffort:
                notes = [(523.25, 0.065)] // Crisp C5 rhythm pop
                vol = 0.45
            case .beatReturn:
                notes = [(392.00, 0.055)] // Soft G4 return tick
                vol = 0.30
            case .startExercise:
                notes = [(587.33, 0.10), (880.0, 0.16)]
                vol = 0.65
            case .completeSet:
                notes = [(659.25, 0.09), (987.77, 0.16)]
                vol = 0.70
            case .workoutFinish:
                notes = [(523.25, 0.11), (659.25, 0.11), (783.99, 0.11), (1046.50, 0.25)]
                vol = 0.75
            }

            guard let wavData = Self.makeChimeWAV(notes: notes) else { return }
            do {
                let player = try AVAudioPlayer(data: wavData)
                player.volume = vol
                player.prepareToPlay()
                player.play()
                self.chimePlayers.removeAll { !$0.isPlaying }
                self.chimePlayers.append(player)
            } catch {
                // Ignore gracefully
            }
        }
    }

    private static func makeChimeWAV(notes: [(freq: Double, duration: Double)], sampleRate: Int = 44100) -> Data? {
        var samples: [Int16] = []
        let gapSamples = Int(Double(sampleRate) * 0.025)

        for (index, note) in notes.enumerated() {
            let count = Int(Double(sampleRate) * note.duration)
            for i in 0..<count {
                let t = Double(i) / Double(sampleRate)
                let progress = Double(i) / Double(max(1, count))
                let attack = min(1.0, t / 0.012)
                let decay = pow(1.0 - progress, 1.45)
                let envelope = attack * decay

                let fundamental = sin(2.0 * .pi * note.freq * t)
                let harmonic = 0.22 * sin(2.0 * .pi * note.freq * 2.0 * t)
                let value = (fundamental + harmonic) * envelope * 0.40
                let clamped = max(-1.0, min(1.0, value))
                samples.append(Int16(clamped * Double(Int16.max)))
            }
            if index < notes.count - 1 {
                samples.append(contentsOf: repeatElement(Int16(0), count: gapSamples))
            }
        }

        let dataSize = UInt32(samples.count * MemoryLayout<Int16>.size)
        let chunkSize = 36 + dataSize
        let sr = UInt32(sampleRate)
        let byteRate = sr * 2

        var data = Data()
        data.append(contentsOf: "RIFF".utf8)
        data.append(contentsOf: withUnsafeBytes(of: chunkSize.littleEndian) { Array($0) })
        data.append(contentsOf: "WAVE".utf8)
        data.append(contentsOf: "fmt ".utf8)
        data.append(contentsOf: withUnsafeBytes(of: UInt32(16).littleEndian) { Array($0) })
        data.append(contentsOf: withUnsafeBytes(of: UInt16(1).littleEndian) { Array($0) })
        data.append(contentsOf: withUnsafeBytes(of: UInt16(1).littleEndian) { Array($0) })
        data.append(contentsOf: withUnsafeBytes(of: sr.littleEndian) { Array($0) })
        data.append(contentsOf: withUnsafeBytes(of: byteRate.littleEndian) { Array($0) })
        data.append(contentsOf: withUnsafeBytes(of: UInt16(2).littleEndian) { Array($0) })
        data.append(contentsOf: withUnsafeBytes(of: UInt16(16).littleEndian) { Array($0) })
        data.append(contentsOf: "data".utf8)
        data.append(contentsOf: withUnsafeBytes(of: dataSize.littleEndian) { Array($0) })

        samples.withUnsafeBufferPointer { ptr in
            data.append(
                UnsafeBufferPointer(
                    start: UnsafeRawPointer(ptr.baseAddress)?.assumingMemoryBound(to: UInt8.self),
                    count: Int(dataSize)
                )
            )
        }
        return data
    }
}
