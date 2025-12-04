import Foundation
import AVFoundation
#if canImport(UIKit)
import UIKit
#endif

enum DevicePerformanceTier {
    case legacy
    case midrange
    case flagship

    static func current() -> DevicePerformanceTier {
#if canImport(UIKit)
        let model = UIDevice.current.model
        if model.contains("iPhone1") || model.contains("iPhone8") {
            return .legacy
        } else if model.contains("iPhone1") || model.contains("iPhone12") {
            return .midrange
        } else {
            return .flagship
        }
#else
        return .flagship
#endif
    }
}

struct VideoResolutionManager {
    static func bestPreset(
        requested preset: AVCaptureSession.Preset,
        tier: DevicePerformanceTier = .current()
    ) -> AVCaptureSession.Preset {
        switch (tier, preset) {
        case (.legacy, .hd4K3840x2160):
            return .hd1920x1080
        case (.legacy, .hd1920x1080):
            return .hd1280x720
        case (.midrange, .hd4K3840x2160):
            return .hd1920x1080
        default:
            return preset
        }
    }
}

