import Foundation

enum ApplicationStage: String, Codable, CaseIterable, Identifiable {
    case saved
    case applied
    case assessment
    case interview
    case offer
    case rejected
    case ghosted
    case withdrawn

    var id: String { rawValue }

    static var pipelineStages: [ApplicationStage] {
        [.saved, .applied, .assessment, .interview, .offer]
    }

    static var terminalStages: [ApplicationStage] {
        [.rejected, .ghosted, .withdrawn]
    }

    var title: String {
        switch self {
        case .saved: return "Saved"
        case .applied: return "Applied"
        case .assessment: return "Assessment"
        case .interview: return "Interview"
        case .offer: return "Offer"
        case .rejected: return "Rejected"
        case .ghosted: return "Ghosted"
        case .withdrawn: return "Withdrawn"
        }
    }

    var shortTitle: String {
        switch self {
        case .saved: return "Saved"
        case .applied: return "Applied"
        case .assessment: return "Test"
        case .interview: return "Interview"
        case .offer: return "Offer"
        case .rejected: return "Rejected"
        case .ghosted: return "Ghosted"
        case .withdrawn: return "Withdrawn"
        }
    }

    var symbolName: String {
        switch self {
        case .saved: return "bookmark"
        case .applied: return "paperplane"
        case .assessment: return "checklist"
        case .interview: return "person.2"
        case .offer: return "checkmark.seal"
        case .rejected: return "xmark.circle"
        case .ghosted: return "clock.badge.exclamationmark"
        case .withdrawn: return "arrow.uturn.backward.circle"
        }
    }

    var isActiveAwaitingReply: Bool {
        switch self {
        case .applied, .assessment, .interview:
            return true
        case .saved, .offer, .rejected, .ghosted, .withdrawn:
            return false
        }
    }

    var isClosed: Bool {
        switch self {
        case .offer, .rejected, .ghosted, .withdrawn:
            return true
        case .saved, .applied, .assessment, .interview:
            return false
        }
    }

    var nextStage: ApplicationStage? {
        switch self {
        case .saved: return .applied
        case .applied: return .assessment
        case .assessment: return .interview
        case .interview: return .offer
        case .offer, .rejected, .ghosted, .withdrawn: return nil
        }
    }

    var pipelineIndex: Int? {
        Self.pipelineStages.firstIndex(of: self)
    }
}

enum JobPlatform: String, Codable, CaseIterable, Identifiable {
    case linkedin
    case glints
    case jobstreet
    case kalibrr
    case dealls
    case indeed
    case wellfound
    case greenhouse
    case lever
    case workday
    case companySite
    case referral
    case other

    var id: String { rawValue }

    var title: String {
        switch self {
        case .linkedin: return "LinkedIn"
        case .glints: return "Glints"
        case .jobstreet: return "JobStreet"
        case .kalibrr: return "Kalibrr"
        case .dealls: return "Dealls"
        case .indeed: return "Indeed"
        case .wellfound: return "Wellfound"
        case .greenhouse: return "Greenhouse"
        case .lever: return "Lever"
        case .workday: return "Workday"
        case .companySite: return "Company Career"
        case .referral: return "Referral"
        case .other: return "Other"
        }
    }

    var shortCode: String {
        switch self {
        case .linkedin: return "IN"
        case .glints: return "GL"
        case .jobstreet: return "JS"
        case .kalibrr: return "KL"
        case .dealls: return "DL"
        case .indeed: return "ID"
        case .wellfound: return "WF"
        case .greenhouse: return "GH"
        case .lever: return "LV"
        case .workday: return "WD"
        case .companySite: return "WEB"
        case .referral: return "REF"
        case .other: return "APP"
        }
    }

    var symbolName: String {
        switch self {
        case .linkedin, .glints, .jobstreet, .kalibrr, .dealls, .indeed, .wellfound:
            return "globe"
        case .greenhouse, .lever, .workday:
            return "building.2"
        case .companySite:
            return "safari"
        case .referral:
            return "person.line.dotted.person"
        case .other:
            return "link"
        }
    }
}

enum EmploymentType: String, Codable, CaseIterable, Identifiable {
    case internship
    case fullTime
    case partTime
    case contract
    case freelance

    var id: String { rawValue }

    var title: String {
        switch self {
        case .internship: return "Internship"
        case .fullTime: return "Full-Time"
        case .partTime: return "Part-Time"
        case .contract: return "Contract"
        case .freelance: return "Freelance"
        }
    }
}

enum WorkMode: String, Codable, CaseIterable, Identifiable {
    case onsite
    case hybrid
    case remote

    var id: String { rawValue }

    var title: String {
        switch self {
        case .onsite: return "On-site"
        case .hybrid: return "Hybrid"
        case .remote: return "Remote"
        }
    }
}

enum GhostingRisk: String, Codable, Equatable {
    case inactive
    case healthy
    case followUpDue
    case likelyGhosted

    var label: String {
        switch self {
        case .inactive: return ""
        case .healthy: return "On Track"
        case .followUpDue: return "Follow-Up Due"
        case .likelyGhosted: return "Likely Ghosted"
        }
    }
}

enum FollowUpLanguage: String, Codable, CaseIterable, Identifiable {
    case indonesian = "id"
    case english = "en"

    var id: String { rawValue }

    var title: String {
        switch self {
        case .indonesian: return "Bahasa Indonesia"
        case .english: return "English"
        }
    }
}

enum ApplicationEventKind: String, Codable {
    case created
    case stageChanged
    case followUpSent
    case interviewScheduled
    case noteAdded
}

struct ApplicationEvent: Identifiable, Codable, Hashable {
    var id: UUID = UUID()
    var date: Date
    var kind: ApplicationEventKind
    var title: String
    var detail: String = ""
}

struct JobApplication: Identifiable, Codable, Hashable {
    var id: UUID = UUID()
    var company: String
    var role: String
    var platform: JobPlatform = .linkedin
    var jobURL: String = ""
    var stage: ApplicationStage = .applied
    var employmentType: EmploymentType = .internship
    var workMode: WorkMode = .hybrid
    var location: String = ""
    var compensation: String = ""
    var hrName: String = ""
    var hrEmail: String = ""
    var hrPhone: String = ""
    var nextStepTitle: String = ""
    var nextStepDate: Date? = nil
    var notes: String = ""
    var createdAt: Date = Date()
    var appliedAt: Date? = Date()
    var lastUpdatedAt: Date = Date()
    var followUpCount: Int = 0
    var events: [ApplicationEvent] = []
    var isArchived: Bool = false

    func daysSinceLastUpdate(reference: Date = Date()) -> Int {
        let calendar = Calendar.current
        let start = calendar.startOfDay(for: lastUpdatedAt)
        let end = calendar.startOfDay(for: reference)
        return max(0, calendar.dateComponents([.day], from: start, to: end).day ?? 0)
    }

    func ghostingRisk(
        followUpThresholdDays: Int = 7,
        ghostedThresholdDays: Int = 14,
        reference: Date = Date()
    ) -> GhostingRisk {
        guard !isArchived, stage.isActiveAwaitingReply else {
            return .inactive
        }
        // If an upcoming interview/test is already scheduled in the future, it's healthy.
        if let nextDate = nextStepDate, nextDate > reference {
            return .healthy
        }
        let days = daysSinceLastUpdate(reference: reference)
        if days >= max(ghostedThresholdDays, followUpThresholdDays + 1) {
            return .likelyGhosted
        }
        if days >= max(1, followUpThresholdDays) {
            return .followUpDue
        }
        return .healthy
    }

    var companyInitials: String {
        let words = company
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .split(whereSeparator: { $0.isWhitespace || $0 == "-" || $0 == "." })
        if words.count >= 2 {
            return String(words[0].prefix(1) + words[1].prefix(1)).uppercased()
        }
        return String(company.trimmingCharacters(in: .whitespacesAndNewlines).prefix(2)).uppercased()
    }

    var validURL: URL? {
        let trimmed = jobURL.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return nil }
        if trimmed.contains("://") {
            return URL(string: trimmed)
        }
        return URL(string: "https://\(trimmed)")
    }
}

struct ApplyMatePreferences: Codable, Equatable {
    var followUpThresholdDays: Int = 7
    var ghostedThresholdDays: Int = 14
    var defaultFollowUpLanguage: FollowUpLanguage = .indonesian
    var candidateName: String = "Saeful"
}
