import Foundation
import os.log

@MainActor
final class ReprocessQAService {
    private let queue: ReprocessQueue
    private let checker: ReprocessQualityChecker
    private let logger = Logger(subsystem: "com.dazzcam.qa", category: "service")

    init(queue: ReprocessQueue, checker: ReprocessQualityChecker = ReprocessQualityChecker()) {
        self.queue = queue
        self.checker = checker
        queue.registerCompletionHandler { [weak self] job in
            self?.evaluate(job: job)
        }
    }

    private func evaluate(job: ReprocessJob) {
        let outcome = checker.evaluate(renderedURL: job.sourceURL, baselineResource: job.baselineResource)
        if !outcome.passed {
            logger.error("QA guardrail failed for job \(job.id) delta \(outcome.delta, format: .fixed(precision: 3))")
        }
    }
}

