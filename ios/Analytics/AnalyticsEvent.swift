import Foundation

enum AnalyticsEvent {
    case captureCompleted(cameraID: UUID)
    case doubleExposureUsed(cameraID: UUID)
    case trialConversion(productID: String)
    case paywallViewed
    case paywallClosed

    var name: String {
        switch self {
        case .captureCompleted: return "capture_completed"
        case .doubleExposureUsed: return "double_exposure_used"
        case .trialConversion: return "trial_conversion"
        case .paywallViewed: return "paywall_viewed"
        case .paywallClosed: return "paywall_closed"
        }
    }

    var metadata: [String: String] {
        switch self {
        case .captureCompleted(let cameraID):
            return ["camera_id": cameraID.uuidString]
        case .doubleExposureUsed(let cameraID):
            return ["camera_id": cameraID.uuidString]
        case .trialConversion(let productID):
            return ["product_id": productID]
        case .paywallViewed, .paywallClosed:
            return [:]
        }
    }
}

