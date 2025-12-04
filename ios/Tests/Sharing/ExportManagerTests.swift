import XCTest
import UIKit
@testable import DazzCam

final class ExportManagerTests: XCTestCase {
    func testDefaultRendererRespectsAspectRatio() {
        let renderer = DefaultWatermarkRenderer()
        let image = Self.makeImage(size: CGSize(width: 2000, height: 1500))
        let aspectRatio = CGSize(width: 4, height: 5)

        let output = renderer.render(
            image: image,
            includeWatermark: false,
            aspectRatio: aspectRatio,
            borderWidth: 40
        )

        XCTAssertEqual(output.size.width, 2000, accuracy: 0.5)
        XCTAssertEqual(output.size.height, 2500, accuracy: 0.5) // 2000 / (4/5)
    }

    func testPreferencesStoreEnforcesProRequirement() {
        let proDefaults = UserDefaults(suiteName: UUID().uuidString)!
        defer { proDefaults.removePersistentDomain(forName: proDefaults.domainName) }
        let proStore = ExportPreferencesStore(defaults: proDefaults) { true }
        proStore.setIncludeWatermark(false)
        XCTAssertFalse(proStore.includeWatermark)

        let nonProDefaults = UserDefaults(suiteName: UUID().uuidString)!
        defer { nonProDefaults.removePersistentDomain(forName: nonProDefaults.domainName) }
        let nonProStore = ExportPreferencesStore(defaults: nonProDefaults) { false }
        nonProStore.setIncludeWatermark(false)
        XCTAssertTrue(nonProStore.includeWatermark)
    }

    private static func makeImage(size: CGSize) -> UIImage {
        let renderer = UIGraphicsImageRenderer(size: size)
        return renderer.image { context in
            UIColor.white.setFill()
            context.fill(CGRect(origin: .zero, size: size))
        }
    }
}

private extension UserDefaults {
    var domainName: String {
        suiteName ?? "standard"
    }
}

