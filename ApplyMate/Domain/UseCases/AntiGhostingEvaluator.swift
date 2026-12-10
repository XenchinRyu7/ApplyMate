import Foundation

struct PipelineMetrics: Equatable {
    let totalCount: Int
    let activeCount: Int
    let interviewCount: Int
    let offerCount: Int
    let needsFollowUpCount: Int
    let responseRate: Double
}

enum AntiGhostingEvaluator {
    static func applicationsNeedingAttention(
        from applications: [JobApplication],
        preferences: ApplyMatePreferences,
        reference: Date = Date()
    ) -> [JobApplication] {
        applications
            .filter { !$0.isArchived }
            .filter {
                let risk = $0.ghostingRisk(
                    followUpThresholdDays: preferences.followUpThresholdDays,
                    ghostedThresholdDays: preferences.ghostedThresholdDays,
                    reference: reference
                )
                return risk == .followUpDue || risk == .likelyGhosted
            }
            .sorted { $0.lastUpdatedAt < $1.lastUpdatedAt }
    }

    static func upcomingScheduled(
        from applications: [JobApplication],
        reference: Date = Date()
    ) -> [JobApplication] {
        applications
            .filter { !$0.isArchived && !$0.stage.isClosed }
            .filter { ($0.nextStepDate ?? .distantPast) >= reference }
            .sorted { ($0.nextStepDate ?? .distantFuture) < ($1.nextStepDate ?? .distantFuture) }
    }

    static func computeMetrics(
        from applications: [JobApplication],
        preferences: ApplyMatePreferences,
        reference: Date = Date()
    ) -> PipelineMetrics {
        let active = applications.filter { !$0.isArchived }
        let submitted = active.filter { $0.stage != .saved }
        let responded = submitted.filter {
            switch $0.stage {
            case .assessment, .interview, .offer, .rejected:
                return true
            case .saved, .applied, .ghosted, .withdrawn:
                return false
            }
        }
        let rate = submitted.isEmpty ? 0.0 : Double(responded.count) / Double(submitted.count)
        return PipelineMetrics(
            totalCount: active.count,
            activeCount: active.filter { !$0.stage.isClosed }.count,
            interviewCount: active.filter { $0.stage == .interview }.count,
            offerCount: active.filter { $0.stage == .offer }.count,
            needsFollowUpCount: applicationsNeedingAttention(
                from: active,
                preferences: preferences,
                reference: reference
            ).count,
            responseRate: rate
        )
    }
}
