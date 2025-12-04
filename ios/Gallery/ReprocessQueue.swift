import Foundation

enum ReprocessJobStatus: String, Codable {
    case pending
    case processing
    case complete
    case failed
}

struct ReprocessJob: Identifiable, Codable {
    let id: UUID
    let rollID: UUID
    let captureID: UUID
    let sourceURL: URL
    let baselineResource: String?
    var status: ReprocessJobStatus
}

@MainActor
final class ReprocessQueue: ObservableObject {
    @Published private(set) var jobs: [ReprocessJob] = []
    private var completionHandlers: [(ReprocessJob) -> Void] = []

    func enqueue(rollID: UUID, captureID: UUID, sourceURL: URL, baselineResource: String? = nil) {
        let job = ReprocessJob(
            id: UUID(),
            rollID: rollID,
            captureID: captureID,
            sourceURL: sourceURL,
            baselineResource: baselineResource,
            status: .pending
        )
        jobs.append(job)
    }

    func markProcessing(jobID: UUID) {
        update(jobID: jobID, status: .processing)
    }

    func markComplete(jobID: UUID) {
        update(jobID: jobID, status: .complete)
    }

    func markFailed(jobID: UUID) {
        update(jobID: jobID, status: .failed)
    }

    func registerCompletionHandler(_ handler: @escaping (ReprocessJob) -> Void) {
        completionHandlers.append(handler)
    }

    private func update(jobID: UUID, status: ReprocessJobStatus) {
        guard let index = jobs.firstIndex(where: { $0.id == jobID }) else { return }
        jobs[index].status = status
        if status == .complete {
            completionHandlers.forEach { $0(jobs[index]) }
        }
    }
}

