import AVFoundation

@MainActor
final class AudioManager {
    static let shared = AudioManager()

    private var tapPlayer: AVAudioPlayer?
    private var completionPlayer: AVAudioPlayer?

    private init() {
        try? AVAudioSession.sharedInstance().setCategory(.playback, mode: .default, options: .mixWithOthers)
        try? AVAudioSession.sharedInstance().setActive(true)
        tapPlayer = makePlayer(frequency: 440, duration: 0.09, volume: 0.35, bell: false)
        completionPlayer = makePlayer(frequency: 660, duration: 0.7, volume: 0.55, bell: true)
        tapPlayer?.prepareToPlay()
        completionPlayer?.prepareToPlay()
    }

    func playTap() {
        tapPlayer?.currentTime = 0
        tapPlayer?.play()
    }

    func playCompletion() {
        completionPlayer?.currentTime = 0
        completionPlayer?.play()
    }

    // MARK: - Tone synthesis

    private func makePlayer(frequency: Double, duration: Double, volume: Float, bell: Bool) -> AVAudioPlayer? {
        let sampleRate: Double = 44100
        let frameCount = Int(sampleRate * duration)
        var pcm = Data(count: frameCount * 2)

        pcm.withUnsafeMutableBytes { raw in
            let buf = raw.bindMemory(to: Int16.self)
            for i in 0..<frameCount {
                let t = Double(i) / sampleRate
                let envelope: Double
                if bell {
                    let attack = min(1.0, t * 40)
                    envelope = attack * exp(-t * 6)
                } else {
                    let attack = min(1.0, t * 60)
                    let release = min(1.0, (duration - t) * 60)
                    envelope = attack * release
                }
                let sample = Double(volume) * envelope * sin(2 * .pi * frequency * t)
                let clamped = max(-1.0, min(1.0, sample))
                buf[i] = Int16(clamped * Double(Int16.max))
            }
        }

        let wav = buildWAV(pcm: pcm, sampleRate: 44100, channels: 1, bitsPerSample: 16)
        return try? AVAudioPlayer(data: wav)
    }

    private func buildWAV(pcm: Data, sampleRate: UInt32, channels: UInt16, bitsPerSample: UInt16) -> Data {
        var out = Data()
        let dataSize = UInt32(pcm.count)
        let byteRate = sampleRate * UInt32(channels) * UInt32(bitsPerSample) / 8
        let blockAlign = channels * bitsPerSample / 8

        func w16(_ v: UInt16) {
            var x = v.littleEndian
            withUnsafeBytes(of: &x) { out.append(contentsOf: $0) }
        }
        func w32(_ v: UInt32) {
            var x = v.littleEndian
            withUnsafeBytes(of: &x) { out.append(contentsOf: $0) }
        }

        out.append(contentsOf: [82, 73, 70, 70])   // RIFF
        w32(36 + dataSize)
        out.append(contentsOf: [87, 65, 86, 69])   // WAVE
        out.append(contentsOf: [102, 109, 116, 32]) // fmt
        w32(16); w16(1); w16(channels); w32(sampleRate); w32(byteRate); w16(blockAlign); w16(bitsPerSample)
        out.append(contentsOf: [100, 97, 116, 97])  // data
        w32(dataSize)
        out.append(pcm)
        return out
    }
}
