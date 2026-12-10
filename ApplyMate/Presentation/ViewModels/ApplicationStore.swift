import Foundation
import Combine

@MainActor
final class ApplicationStore: ObservableObject {
    @Published var applications: [JobApplication] = []
    @Published var preferences: ApplyMatePreferences = ApplyMatePreferences()

    private let repository: ApplicationRepositoryProtocol

    init(
        repository: ApplicationRepositoryProtocol = JSONApplicationRepository(),
        seedIfEmpty: Bool = true
    ) {
        self.repository = repository
        if let snapshot = repository.load() {
            self.preferences = snapshot.preferences
            self.applications = snapshot.applications
        } else if seedIfEmpty {
            self.applications = JSONApplicationRepository.makeSeedApplications()
            persist()
        }
    }

    convenience init(storageURL: URL, seedIfEmpty: Bool = true) {
        self.init(repository: JSONApplicationRepository(fileURL: storageURL), seedIfEmpty: seedIfEmpty)
    }

    // MARK: - Domain Queries

    var activeApplications: [JobApplication] {
        applications.filter { !$0.isArchived }
    }

    func metrics(reference: Date = Date()) -> PipelineMetrics {
        AntiGhostingEvaluator.computeMetrics(
            from: applications,
            preferences: preferences,
            reference: reference
        )
    }

    func applicationsNeedingAttention(reference: Date = Date()) -> [JobApplication] {
        AntiGhostingEvaluator.applicationsNeedingAttention(
            from: applications,
            preferences: preferences,
            reference: reference
        )
    }

    func upcomingScheduled(reference: Date = Date()) -> [JobApplication] {
        AntiGhostingEvaluator.upcomingScheduled(
            from: applications,
            reference: reference
        )
    }

    // MARK: - Mutations

    func add(_ application: JobApplication) {
        var item = application
        if item.events.isEmpty {
            item.events = [
                ApplicationEvent(
                    date: item.appliedAt ?? item.createdAt,
                    kind: .created,
                    title: item.stage == .saved ? "Saved role" : "Applied via \(item.platform.title)",
                    detail: item.role
                )
            ]
        }
        applications.insert(item, at: 0)
        persist()
    }

    func update(_ application: JobApplication) {
        guard let idx = applications.firstIndex(where: { $0.id == application.id }) else { return }
        let old = applications[idx]
        var updated = application
        if old.stage != updated.stage {
            updated.lastUpdatedAt = Date()
            if updated.stage == .applied && updated.appliedAt == nil {
                updated.appliedAt = Date()
            }
            updated.events.insert(
                ApplicationEvent(
                    date: Date(),
                    kind: .stageChanged,
                    title: "Moved to \(updated.stage.title)",
                    detail: "From \(old.stage.title)"
                ),
                at: 0
            )
        }
        applications[idx] = updated
        persist()
    }

    func setStage(_ stage: ApplicationStage, for id: UUID, note: String = "") {
        guard let idx = applications.firstIndex(where: { $0.id == id }) else { return }
        let oldStage = applications[idx].stage
        guard oldStage != stage else { return }
        let now = Date()
        applications[idx].stage = stage
        applications[idx].lastUpdatedAt = now
        if stage == .applied && applications[idx].appliedAt == nil {
            applications[idx].appliedAt = now
        }
        applications[idx].events.insert(
            ApplicationEvent(
                date: now,
                kind: .stageChanged,
                title: "Moved to \(stage.title)",
                detail: note.isEmpty ? "From \(oldStage.title)" : note
            ),
            at: 0
        )
        persist()
    }

    func advanceStage(for id: UUID) {
        guard let app = applications.first(where: { $0.id == id }),
              let next = app.stage.nextStage else { return }
        setStage(next, for: id)
    }

    func recordFollowUp(for id: UUID, channel: String) {
        guard let idx = applications.firstIndex(where: { $0.id == id }) else { return }
        let now = Date()
        applications[idx].followUpCount += 1
        applications[idx].lastUpdatedAt = now
        applications[idx].events.insert(
            ApplicationEvent(
                date: now,
                kind: .followUpSent,
                title: "Follow-up sent via \(channel)",
                detail: "Check-in #\(applications[idx].followUpCount)"
            ),
            at: 0
        )
        persist()
    }

    func addNote(_ text: String, for id: UUID) {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty, let idx = applications.firstIndex(where: { $0.id == id }) else { return }
        applications[idx].events.insert(
            ApplicationEvent(date: Date(), kind: .noteAdded, title: "Note", detail: trimmed),
            at: 0
        )
        persist()
    }

    func toggleArchive(for id: UUID) {
        guard let idx = applications.firstIndex(where: { $0.id == id }) else { return }
        applications[idx].isArchived.toggle()
        persist()
    }

    func delete(id: UUID) {
        applications.removeAll { $0.id == id }
        persist()
    }

    func updatePreferences(_ update: (inout ApplyMatePreferences) -> Void) {
        update(&preferences)
        persist()
    }

    func replaceAll(_ items: [JobApplication]) {
        applications = items
        persist()
    }

    func resetToDemoData() {
        applications = JSONApplicationRepository.makeSeedApplications()
        persist()
    }

    @discardableResult
    func persist() -> Bool {
        repository.save(ApplyMateSnapshot(preferences: preferences, applications: applications))
    }
}
