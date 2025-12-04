import Foundation
import UIKit
import Photos
import UniformTypeIdentifiers

enum ExportDestination {
    case photos
    case files
    case instagram
    case tiktok
}

struct ExportOptions {
    let includeWatermark: Bool
    let aspectRatio: CGSize
    let borderWidth: CGFloat
    let fileName: String
}

final class ExportManager {
    private let watermarkRenderer: WatermarkRenderer

    init(watermarkRenderer: WatermarkRenderer = DefaultWatermarkRenderer()) {
        self.watermarkRenderer = watermarkRenderer
    }

    func export(image: UIImage, destination: ExportDestination, options: ExportOptions, completion: @escaping (Result<Void, Error>) -> Void) {
        let processed = watermarkRenderer.render(
            image: image,
            includeWatermark: options.includeWatermark,
            aspectRatio: options.aspectRatio,
            borderWidth: options.borderWidth
        )

        switch destination {
        case .photos:
            saveToPhotos(processed, completion: completion)
        case .files:
            exportToFiles(processed, fileName: options.fileName, completion: completion)
        case .instagram:
            shareToApp(processed, scheme: "instagram://app", completion: completion)
        case .tiktok:
            shareToApp(processed, scheme: "tiktok://", completion: completion)
        }
    }

    private func saveToPhotos(_ image: UIImage, completion: @escaping (Result<Void, Error>) -> Void) {
        PHPhotoLibrary.requestAuthorization { status in
            guard status == .authorized || status == .limited else {
                completion(.failure(NSError(domain: "ExportManager", code: 10, userInfo: [NSLocalizedDescriptionKey: "Photos access denied"])))
                return
            }
            PHPhotoLibrary.shared().performChanges({
                PHAssetChangeRequest.creationRequestForAsset(from: image)
            }) { success, error in
                if let error = error {
                    completion(.failure(error))
                } else {
                    completion(.success(()))
                }
            }
        }
    }

    private func exportToFiles(_ image: UIImage, fileName: String, completion: @escaping (Result<Void, Error>) -> Void) {
        guard let data = image.jpegData(compressionQuality: 0.95) else {
            completion(.failure(NSError(domain: "ExportManager", code: 11, userInfo: [NSLocalizedDescriptionKey: "Unable to encode image"])))
            return
        }
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("\(fileName).jpg")
        do {
            try data.write(to: url)
            completion(.success(()))
        } catch {
            completion(.failure(error))
        }
    }

    private func share(_ image: UIImage, to scheme: String, completion: @escaping (Result<Void, Error>) -> Void) {
        let controller = UIActivityViewController(activityItems: [image], applicationActivities: nil)
        controller.completionWithItemsHandler = { _, completed, _, error in
            if let error = error {
                completion(.failure(error))
            } else if completed {
                completion(.success(()))
            } else {
                completion(.failure(NSError(domain: "ExportManager", code: 13, userInfo: [NSLocalizedDescriptionKey: "Share cancelled"])))
            }
        }
        controller.modalPresentationStyle = .currentContext
        UIApplication.shared.presentTop(controller)
    }

    private func shareToApp(_ image: UIImage, scheme: String, completion: @escaping (Result<Void, Error>) -> Void) {
        guard let url = URL(string: scheme), UIApplication.shared.canOpenURL(url) else {
            completion(.failure(NSError(domain: "ExportManager", code: 12, userInfo: [NSLocalizedDescriptionKey: "App not installed"])))
            return
        }

        let controller = UIActivityViewController(activityItems: [image], applicationActivities: nil)
        controller.excludedActivityTypes = [.addToReadingList, .assignToContact, .saveToCameraRoll]
        controller.completionWithItemsHandler = { _, completed, _, error in
            if let error = error {
                completion(.failure(error))
            } else if completed {
                completion(.success(()))
            } else {
                completion(.failure(NSError(domain: "ExportManager", code: 13, userInfo: [NSLocalizedDescriptionKey: "Share cancelled"])))
            }
        }
        controller.modalPresentationStyle = .currentContext
        UIApplication.shared.presentTop(controller)
    }
}

protocol WatermarkRenderer {
    func render(image: UIImage, includeWatermark: Bool, aspectRatio: CGSize, borderWidth: CGFloat) -> UIImage
}

struct DefaultWatermarkRenderer: WatermarkRenderer {
    func render(image: UIImage, includeWatermark: Bool, aspectRatio: CGSize, borderWidth: CGFloat) -> UIImage {
        let targetSize = computeTargetSize(for: image.size, aspectRatio: aspectRatio)
        let renderer = UIGraphicsImageRenderer(size: targetSize)
        return renderer.image { context in
            UIColor.black.setFill()
            context.fill(CGRect(origin: .zero, size: targetSize))

            let insetRect = CGRect(
                x: borderWidth,
                y: borderWidth,
                width: targetSize.width - borderWidth * 2,
                height: targetSize.height - borderWidth * 2
            )
            image.draw(in: insetRect)

            if includeWatermark {
                let text = "DAZZ CAM"
                let attributes: [NSAttributedString.Key: Any] = [
                    .font: UIFont.monospacedBoldSystemFont(ofSize: 18, weight: .bold),
                    .foregroundColor: UIColor.white.withAlphaComponent(0.85)
                ]
                let size = text.size(withAttributes: attributes)
                let origin = CGPoint(x: insetRect.midX - size.width / 2, y: insetRect.maxY - size.height - 12)
                text.draw(at: origin, withAttributes: attributes)
            }
        }
    }

    private func computeTargetSize(for original: CGSize, aspectRatio: CGSize) -> CGSize {
        let ratio = aspectRatio.width / aspectRatio.height
        let height = original.width / ratio
        return CGSize(width: original.width, height: height)
    }
}

