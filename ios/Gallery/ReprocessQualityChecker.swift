import Foundation
import CoreImage
import os.log

struct ReprocessQAOutcome {
    let passed: Bool
    let delta: Double
}

final class ReprocessQualityChecker {
    private let context = CIContext()
    private let logger = Logger(subsystem: "com.dazzcam.qa", category: "reprocess")
    private let threshold: Double

    init(threshold: Double = 0.05) {
        self.threshold = threshold
    }

    func evaluate(renderedURL: URL, baselineResource: String?) -> ReprocessQAOutcome {
        guard
            let baselineResource,
            let baselineURL = Bundle.main.url(forResource: baselineResource, withExtension: "png"),
            let rendered = CIImage(contentsOf: renderedURL),
            let baseline = CIImage(contentsOf: baselineURL),
            let difference = rendered
                .applyingFilter("CIDifferenceBlendMode", parameters: [kCIInputBackgroundImageKey: baseline])
                .applyingFilter("CIAreaAverage", parameters: [kCIInputExtentKey: CIVector(cgRect: rendered.extent)])
                .outputImage
        else {
            logger.error("QA evaluation failed: missing baseline or rendered image.")
            return ReprocessQAOutcome(passed: false, delta: 1.0)
        }

        var bitmap = [UInt8](repeating: 0, count: 4)
        context.render(
            difference,
            toBitmap: &bitmap,
            rowBytes: 4,
            bounds: CGRect(x: 0, y: 0, width: 1, height: 1),
            format: .RGBA8,
            colorSpace: nil
        )

        let delta = Double(bitmap[0] + bitmap[1] + bitmap[2]) / (3.0 * 255.0)
        let passed = delta <= threshold
        logger.log("QA \(passed ? "PASS" : "FAIL") delta \(delta, format: .fixed(precision: 3)) baseline: \(baselineResource ?? "n/a")")
        return ReprocessQAOutcome(passed: passed, delta: delta)
    }
}

