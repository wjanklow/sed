import Foundation
import PhotosUI
import UniformTypeIdentifiers
import UIKit

enum PhotoImportError: Error {
    case permissionDenied
    case unsupportedFormat
    case failedToLoad
}

final class PhotoImportManager: NSObject {
    private var completionHandler: ((Result<[URL], PhotoImportError>) -> Void)?
    private weak var presentingController: UIViewController?

    func presentPicker(from viewController: UIViewController, completion: @escaping (Result<[URL], PhotoImportError>) -> Void) {
        PHPhotoLibrary.requestAuthorization { status in
            guard status == .authorized || status == .limited else {
                completion(.failure(.permissionDenied))
                return
            }

            var configuration = PHPickerConfiguration(photoLibrary: PHPhotoLibrary.shared())
            configuration.filter = .images
            configuration.selectionLimit = 0

            let picker = PHPickerViewController(configuration: configuration)
            picker.delegate = self
            DispatchQueue.main.async {
                self.presentingController = viewController
                viewController.present(picker, animated: true)
            }
            self.completionHandler = completion
        }
    }
}

extension PhotoImportManager: PHPickerViewControllerDelegate {
    func picker(_ picker: PHPickerViewController, didFinishPicking results: [PHPickerResult]) {
        picker.dismiss(animated: true)
        guard let handler = completionHandler else { return }

        Task {
            do {
                let urls = try await loadImageURLs(from: results)
                handler(.success(urls))
            } catch let error as PhotoImportError {
                handler(.failure(error))
            } catch {
                handler(.failure(.failedToLoad))
            }
            completionHandler = nil
        }
    }

    private func loadImageURLs(from results: [PHPickerResult]) async throws -> [URL] {
        var output: [URL] = []
        for result in results {
            guard result.itemProvider.hasItemConformingToTypeIdentifier(UTType.image.identifier) else {
                throw PhotoImportError.unsupportedFormat
            }
            let tempURL = try await loadTemporaryFile(from: result.itemProvider)
            output.append(tempURL)
        }
        return output
    }

    private func loadTemporaryFile(from provider: NSItemProvider) async throws -> URL {
        try await withCheckedThrowingContinuation { continuation in
            provider.loadFileRepresentation(forTypeIdentifier: UTType.image.identifier) { url, error in
                if let error = error {
                    continuation.resume(throwing: error)
                    return
                }
                guard let url else {
                    continuation.resume(throwing: PhotoImportError.failedToLoad)
                    return
                }
                let destination = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString + ".heic")
                do {
                    if FileManager.default.fileExists(atPath: destination.path) {
                        try FileManager.default.removeItem(at: destination)
                    }
                    try FileManager.default.copyItem(at: url, to: destination)
                    continuation.resume(returning: destination)
                } catch {
                    continuation.resume(throwing: error)
                }
            }
        }
    }
}

