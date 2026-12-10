import XCTest
@testable import ApplyMate

@MainActor
final class ApplyMateCoreTests: XCTestCase {
    func testJobURLParserDetectsMajorPortalsAndSlugs() {
        let dealls = JobURLParser.parse("https://dealls.com/loker/software-engineer-intern-mobile~bibit?utm_source=ig")
        XCTAssertEqual(dealls?.platform, .dealls)
        XCTAssertEqual(dealls?.suggestedCompany, "Bibit")
        XCTAssertEqual(dealls?.suggestedRole, "Software Engineer Intern Mobile")
        XCTAssertFalse(dealls?.normalizedURL.contains("utm_source") ?? true)

        let kalibrr = JobURLParser.parse("https://www.kalibrr.com/c/flip/jobs/241920/product-engineering-intern")
        XCTAssertEqual(kalibrr?.platform, .kalibrr)
        XCTAssertEqual(kalibrr?.suggestedCompany, "Flip")
        XCTAssertEqual(kalibrr?.suggestedRole, "Product Engineering Intern")

        let glints = JobURLParser.parse("https://glints.com/id/opportunities/jobs/ios-developer-intern/99120")
        XCTAssertEqual(glints?.platform, .glints)
        XCTAssertEqual(glints?.suggestedRole, "iOS Developer Intern")

        let linkedin = JobURLParser.parse("https://www.linkedin.com/jobs/view/ios-engineer-at-goto-financial-3984210012?trk=public")
        XCTAssertEqual(linkedin?.platform, .linkedin)
        XCTAssertEqual(linkedin?.suggestedCompany, "Goto Financial")
        XCTAssertEqual(linkedin?.suggestedRole, "iOS Engineer")
        XCTAssertFalse(linkedin?.normalizedURL.contains("trk=") ?? true)

        let greenhouse = JobURLParser.parse("boards.greenhouse.io/xendit/jobs/5901283")
        XCTAssertEqual(greenhouse?.platform, .greenhouse)
        XCTAssertEqual(greenhouse?.suggestedCompany, "Xendit")

        XCTAssertTrue(JobURLParser.isLikelyJobURL("https://id.jobstreet.com/id/job/78441230"))
        XCTAssertFalse(JobURLParser.isLikelyJobURL("https://google.com"))
    }

    func testAntiGhostingRiskThresholdsAndScheduledOverride() {
        let now = Date()
        let cal = Calendar.current
        let threeDaysAgo = cal.date(byAdding: .day, value: -3, to: now)!
        let eightDaysAgo = cal.date(byAdding: .day, value: -8, to: now)!
        let fifteenDaysAgo = cal.date(byAdding: .day, value: -15, to: now)!
        let tomorrow = cal.date(byAdding: .day, value: 1, to: now)!

        let fresh = JobApplication(company: "A", role: "iOS", stage: .applied, lastUpdatedAt: threeDaysAgo)
        XCTAssertEqual(fresh.ghostingRisk(followUpThresholdDays: 7, ghostedThresholdDays: 14, reference: now), .healthy)

        let due = JobApplication(company: "B", role: "iOS", stage: .applied, lastUpdatedAt: eightDaysAgo)
        XCTAssertEqual(due.ghostingRisk(followUpThresholdDays: 7, ghostedThresholdDays: 14, reference: now), .followUpDue)

        let ghosted = JobApplication(company: "C", role: "iOS", stage: .applied, lastUpdatedAt: fifteenDaysAgo)
        XCTAssertEqual(ghosted.ghostingRisk(followUpThresholdDays: 7, ghostedThresholdDays: 14, reference: now), .likelyGhosted)

        let scheduled = JobApplication(company: "D", role: "iOS", stage: .interview, nextStepDate: tomorrow, lastUpdatedAt: fifteenDaysAgo)
        XCTAssertEqual(scheduled.ghostingRisk(followUpThresholdDays: 7, ghostedThresholdDays: 14, reference: now), .healthy)

        let offer = JobApplication(company: "E", role: "iOS", stage: .offer, lastUpdatedAt: fifteenDaysAgo)
        XCTAssertEqual(offer.ghostingRisk(followUpThresholdDays: 7, ghostedThresholdDays: 14, reference: now), .inactive)
    }

    func testStorePersistenceAndStageTransitions() {
        let tmp = FileManager.default.temporaryDirectory
            .appendingPathComponent("applymate-test-\(UUID().uuidString).json")
        defer { try? FileManager.default.removeItem(at: tmp) }

        let store = ApplicationStore(storageURL: tmp, seedIfEmpty: false)
        XCTAssertTrue(store.applications.isEmpty)

        let app = JobApplication(company: "GoTo", role: "iOS Intern", platform: .linkedin, stage: .saved)
        store.add(app)
        XCTAssertEqual(store.applications.count, 1)

        store.advanceStage(for: app.id)
        XCTAssertEqual(store.applications.first?.stage, .applied)

        store.recordFollowUp(for: app.id, channel: "WhatsApp")
        XCTAssertEqual(store.applications.first?.followUpCount, 1)

        // Reload from disk into a fresh store instance
        let reloaded = ApplicationStore(storageURL: tmp, seedIfEmpty: false)
        XCTAssertEqual(reloaded.applications.count, 1)
        XCTAssertEqual(reloaded.applications.first?.company, "GoTo")
        XCTAssertEqual(reloaded.applications.first?.stage, .applied)
        XCTAssertEqual(reloaded.applications.first?.followUpCount, 1)
        XCTAssertGreaterThanOrEqual(reloaded.applications.first?.events.count ?? 0, 3)
    }
}
