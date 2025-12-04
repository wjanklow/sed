import Foundation
import CoreMedia

enum VideoProfile: String, CaseIterable, Identifiable {
    case film8mm
    case film16mm
    case vhsTape

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .film8mm: return "8mm"
        case .film16mm: return "16mm"
        case .vhsTape: return "VHS"
        }
    }

    var frameGate: String {
        switch self {
        case .film8mm: return "gate_8mm"
        case .film16mm: return "gate_16mm"
        case .vhsTape: return "gate_vhs"
        }
    }

    var audioOverlayResource: String {
        switch self {
        case .film8mm: return "projector_hum"
        case .film16mm: return "projector_whirr"
        case .vhsTape: return "vhs_hiss"
        }
    }
}

struct VideoProfileConfiguration {
    var lutResource: String
    var grainIntensity: Float
    var gateWeaveAmplitude: Float
    var scanlineIntensity: Float
    var audioMixLevel: Float
}

protocol VideoFrameProcessing {
    func applyProfile(_ sampleBuffer: CMSampleBuffer) -> CMSampleBuffer
}

final class VideoProfilePipeline {
    private let profile: VideoProfile
    private let configuration: VideoProfileConfiguration
    private let processor: VideoFrameProcessing

    init(
        profile: VideoProfile,
        configuration: VideoProfileConfiguration,
        processor: VideoFrameProcessing
    ) {
        self.profile = profile
        self.configuration = configuration
        self.processor = processor
    }

    func process(sampleBuffer: CMSampleBuffer) -> CMSampleBuffer {
        processor.applyProfile(sampleBuffer)
    }

    func gateOverlayName() -> String {
        profile.frameGate
    }

    func audioOverlayResource() -> String {
        profile.audioOverlayResource
    }
}

final class MockVideoFrameProcessor: VideoFrameProcessing {
    func applyProfile(_ sampleBuffer: CMSampleBuffer) -> CMSampleBuffer {
        return sampleBuffer
    }
}

