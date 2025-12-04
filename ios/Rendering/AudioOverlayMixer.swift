import Foundation
import AVFoundation

struct AudioOverlayConfig {
    let resourceName: String
    let volume: Float
    let isLooping: Bool
}

@MainActor
final class AudioOverlayMixer {
    private let engine = AVAudioEngine()
    private var playerNode = AVAudioPlayerNode()
    private var audioFile: AVAudioFile?
    private var currentConfig: AudioOverlayConfig?

    func prepare(config: AudioOverlayConfig) throws {
        tearDown()
        guard let url = Bundle.main.url(forResource: config.resourceName, withExtension: "mp3") else {
            throw NSError(domain: "AudioOverlayMixer", code: 1, userInfo: [NSLocalizedDescriptionKey: "Missing audio resource"])
        }
        let file = try AVAudioFile(forReading: url)
        audioFile = file
        currentConfig = config

        engine.attach(playerNode)
        engine.connect(playerNode, to: engine.outputNode, format: file.processingFormat)
        try engine.start()
        playerNode.volume = config.volume
    }

    func play() throws {
        guard let file = audioFile, let config = currentConfig else { return }
        if !engine.isRunning {
            try engine.start()
        }

        playerNode.stop()
        playerNode.scheduleFile(file, at: nil, completionHandler: { [weak self] in
            guard let self else { return }
            if config.isLooping {
                try? self.play()
            }
        })
        playerNode.play()
    }

    func stop() {
        playerNode.stop()
        engine.stop()
    }

    func tearDown() {
        stop()
        engine.detach(playerNode)
        playerNode = AVAudioPlayerNode()
        audioFile = nil
        currentConfig = nil
    }
}

