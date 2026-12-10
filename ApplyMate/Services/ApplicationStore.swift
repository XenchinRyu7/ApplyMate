import Foundation
import Combine

struct ApplyMateSnapshot: Codable {
    var version: Int = 1
    var preferences: ApplyMatePreferences
    var applications: [JobApplication]
}

@MainActor
final class ApplicationStore: ObservableObject {
    @Published var applications: [JobApplication] = []
    @Published var preferences: ApplyMatePreferences = ApplyMatePreferences()

    private let storageURL: URL

    init(storageURL: URL? = nil, seedIfEmpty: Bool = true) {
        if let storageURL {
            self.storageURL = storageURL
        } else {
            let appSupport = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first
                ?? FileManager.default.temporaryDirectory
            let folder = appSupport.appendingPathComponent("ApplyMate", isDirectory: true)
            try? FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
            self.storageURL = folder.appendingPathComponent("applications.json")
        }

        if !loadFromDisk(), seedIfEmpty {
            self.applications = Self.makeRealisticSeedData()
            saveToDisk()
        }
    }

    // MARK: - Queries

    var activeApplications: [JobApplication] {
        applications.filter { !$0.isArchived }
    }

    func applicationsNeedingAttention(reference: Date = Date()) -> [JobApplication] {
        activeApplications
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

    func upcomingScheduled(reference: Date = Date()) -> [JobApplication] {
        activeApplications
            .filter { app in
                guard let date = app.nextStepDate, !app.stage.isClosed else { return false }
                return date >= reference
            }
            .sorted { ($0.nextStepDate ?? .distantFuture) < ($1.nextStepDate ?? .distantFuture) }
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
        saveToDisk()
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
        saveToDisk()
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
        saveToDisk()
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
        saveToDisk()
    }

    func addNote(_ text: String, for id: UUID) {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty, let idx = applications.firstIndex(where: { $0.id == id }) else { return }
        let now = Date()
        applications[idx].events.insert(
            ApplicationEvent(
                date: now,
                kind: .noteAdded,
                title: "Note",
                detail: trimmed
            ),
            at: 0
        )
        saveToDisk()
    }

    func toggleArchive(for id: UUID) {
        guard let idx = applications.firstIndex(where: { $0.id == id }) else { return }
        applications[idx].isArchived.toggle()
        saveToDisk()
    }

    func delete(id: UUID) {
        applications.removeAll { $0.id == id }
        saveToDisk()
    }

    func updatePreferences(_ update: (inout ApplyMatePreferences) -> Void) {
        update(&preferences)
        saveToDisk()
    }

    func replaceAll(_ items: [JobApplication]) {
        applications = items
        saveToDisk()
    }

    func resetToDemoData() {
        applications = Self.makeRealisticSeedData()
        saveToDisk()
    }

    // MARK: - Persistence

    @discardableResult
    func saveToDisk() -> Bool {
        let snapshot = ApplyMateSnapshot(preferences: preferences, applications: applications)
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        encoder.dateEncodingStrategy = .iso8601
        do {
            let data = try encoder.encode(snapshot)
            try FileManager.default.createDirectory(
                at: storageURL.deletingLastPathComponent(),
                withIntermediateDirectories: true
            )
            try data.write(to: storageURL, options: [.atomic])
            return true
        } catch {
            return false
        }
    }

    @discardableResult
    func loadFromDisk() -> Bool {
        guard FileManager.default.fileExists(atPath: storageURL.path) else { return false }
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        do {
            let data = try Data(contentsOf: storageURL)
            let snapshot = try decoder.decode(ApplyMateSnapshot.self, from: data)
            self.preferences = snapshot.preferences
            self.applications = snapshot.applications
            return true
        } catch {
            return false
        }
    }

    // MARK: - Realistic Seed Data

    static func makeRealisticSeedData(reference: Date = Date()) -> [JobApplication] {
        let cal = Calendar.current
        func daysAgo(_ d: Int) -> Date { cal.date(byAdding: .day, value: -d, to: reference) ?? reference }
        func daysAhead(_ d: Int, hour: Int = 10) -> Date {
            let base = cal.date(byAdding: .day, value: d, to: reference) ?? reference
            return cal.date(bySettingHour: hour, minute: 0, second: 0, of: base) ?? base
        }

        return [
            JobApplication(
                company: "GoTo Financial",
                role: "iOS Engineer Intern",
                platform: .linkedin,
                jobURL: "https://www.linkedin.com/jobs/view/3984210012",
                stage: .interview,
                employmentType: .internship,
                workMode: .hybrid,
                location: "Jakarta Selatan",
                compensation: "Rp 6.500.000/bln",
                hrName: "Nadia Putri",
                hrEmail: "nadia.putri@gotocompany.com",
                hrPhone: "+6281290001122",
                nextStepTitle: "Technical Interview — SwiftUI & Concurrency",
                nextStepDate: daysAhead(2, hour: 14),
                notes: "Fokus diskusi: Swift concurrency (async/await), memory management, dan arsitektur modular.",
                createdAt: daysAgo(9),
                appliedAt: daysAgo(9),
                lastUpdatedAt: daysAgo(1),
                events: [
                    ApplicationEvent(date: daysAgo(1), kind: .interviewScheduled, title: "Technical Interview scheduled", detail: "Google Meet dengan Senior iOS Lead"),
                    ApplicationEvent(date: daysAgo(5), kind: .stageChanged, title: "Moved to Assessment", detail: "Take-home SwiftUI assignment selesai"),
                    ApplicationEvent(date: daysAgo(9), kind: .created, title: "Applied via LinkedIn", detail: "CV v3 — iOS & Systems")
                ]
            ),
            JobApplication(
                company: "Traveloka",
                role: "Mobile Software Engineer (iOS)",
                platform: .glints,
                jobURL: "https://glints.com/id/opportunities/jobs/mobile-software-engineer-ios/48210",
                stage: .applied,
                employmentType: .fullTime,
                workMode: .hybrid,
                location: "BSD City, Tangerang",
                compensation: "Rp 14.000.000/bln",
                hrName: "Raka Pratama",
                hrEmail: "raka.pratama@traveloka.com",
                hrPhone: "+6281388004455",
                notes: "Applied langsung lewat Glints dengan link portofolio GitHub.",
                createdAt: daysAgo(9),
                appliedAt: daysAgo(9),
                lastUpdatedAt: daysAgo(9),
                events: [
                    ApplicationEvent(date: daysAgo(9), kind: .created, title: "Applied via Glints", detail: "Menunggu screening HR")
                ]
            ),
            JobApplication(
                company: "Bibit.id",
                role: "Software Engineer Intern — Mobile",
                platform: .dealls,
                jobURL: "https://dealls.com/loker/software-engineer-intern-mobile~bibit",
                stage: .assessment,
                employmentType: .internship,
                workMode: .remote,
                location: "Remote Indonesia",
                compensation: "Rp 5.500.000/bln",
                hrName: "Dina Larasati",
                hrEmail: "talent@bibit.id",
                nextStepTitle: "Online Coding Test (HackerRank)",
                nextStepDate: daysAhead(1, hour: 19),
                notes: "Durasi 90 menit: 2 algoritma + 1 debug Swift.",
                createdAt: daysAgo(6),
                appliedAt: daysAgo(6),
                lastUpdatedAt: daysAgo(2),
                events: [
                    ApplicationEvent(date: daysAgo(2), kind: .stageChanged, title: "Moved to Assessment", detail: "Link HackerRank dikirim ke email"),
                    ApplicationEvent(date: daysAgo(6), kind: .created, title: "Applied via Dealls", detail: "Fast-track application")
                ]
            ),
            JobApplication(
                company: "Mekari",
                role: "Junior iOS Developer",
                platform: .jobstreet,
                jobURL: "https://id.jobstreet.com/id/job/78441230",
                stage: .applied,
                employmentType: .fullTime,
                workMode: .hybrid,
                location: "Jakarta Pusat",
                compensation: "Rp 11.000.000/bln",
                hrName: "Hana Wijaya",
                hrEmail: "recruitment@mekari.com",
                notes: "Belum ada kabar sejak submit CV. Perlu follow-up singkat atau tandai ghosted.",
                createdAt: daysAgo(16),
                appliedAt: daysAgo(16),
                lastUpdatedAt: daysAgo(16),
                events: [
                    ApplicationEvent(date: daysAgo(16), kind: .created, title: "Applied via JobStreet", detail: "Status di portal masih 'Viewed'")
                ]
            ),
            JobApplication(
                company: "Flip",
                role: "Product Engineering Intern",
                platform: .kalibrr,
                jobURL: "https://www.kalibrr.com/c/flip/jobs/241920/product-engineering-intern",
                stage: .offer,
                employmentType: .internship,
                workMode: .remote,
                location: "Depok / Remote",
                compensation: "Rp 6.000.000/bln",
                hrName: "Bima Santoso",
                hrEmail: "people@flip.id",
                notes: "Offering letter diterima — deadline konfirmasi akhir minggu ini.",
                createdAt: daysAgo(21),
                appliedAt: daysAgo(21),
                lastUpdatedAt: daysAgo(1),
                events: [
                    ApplicationEvent(date: daysAgo(1), kind: .stageChanged, title: "Moved to Offer", detail: "Offering letter dikirim via email"),
                    ApplicationEvent(date: daysAgo(8), kind: .stageChanged, title: "Moved to Interview", detail: "User & culture fit interview"),
                    ApplicationEvent(date: daysAgo(21), kind: .created, title: "Applied via Kalibrr", detail: "Initial application")
                ]
            ),
            JobApplication(
                company: "Xendit",
                role: "Software Engineer Intern",
                platform: .greenhouse,
                jobURL: "https://boards.greenhouse.io/xendit/jobs/5901283",
                stage: .saved,
                employmentType: .internship,
                workMode: .remote,
                location: "Jakarta / Remote",
                notes: "Perlu rapikan case study LSM & ApplyMate di CV sebelum submit.",
                createdAt: daysAgo(2),
                appliedAt: nil,
                lastUpdatedAt: daysAgo(2),
                events: [
                    ApplicationEvent(date: daysAgo(2), kind: .created, title: "Saved role", detail: "Disimpan dari Greenhouse")
                ]
            )
        ]
    }
}
