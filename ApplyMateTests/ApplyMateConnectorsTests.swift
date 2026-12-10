import XCTest
@testable import ApplyMate

final class ApplyMateConnectorsTests: XCTestCase {
    func testOpenGraphHTMLMetadataExtraction() {
        let linkedInHTML = """
        <html><head>
        <meta property="og:title" content="GoTo Financial hiring iOS Engineer Intern in Jakarta | LinkedIn" />
        <meta property="og:site_name" content="LinkedIn" />
        </head></html>
        """
        let liMeta = JobMetadataFetcher.extractMetadata(from: linkedInHTML)
        XCTAssertEqual(liMeta.suggestedCompany, "GoTo Financial")
        XCTAssertEqual(liMeta.suggestedRole, "iOS Engineer Intern")

        let glintsHTML = """
        <html><head>
        <title>Mobile Engineer (iOS) - Traveloka | Glints</title>
        </head></html>
        """
        let glMeta = JobMetadataFetcher.extractMetadata(from: glintsHTML)
        XCTAssertEqual(glMeta.suggestedRole, "Mobile Engineer (iOS)")
        XCTAssertEqual(glMeta.suggestedCompany, "Traveloka")

        let deallsHTML = """
        <html><head>
        <meta property="og:title" content="Software Engineer &amp; Mobile di Bibit.id | Dealls" />
        </head></html>
        """
        let dlMeta = JobMetadataFetcher.extractMetadata(from: deallsHTML)
        XCTAssertEqual(dlMeta.suggestedRole, "Software Engineer & Mobile")
        XCTAssertEqual(dlMeta.suggestedCompany, "Bibit.id")
    }

    func testFollowUpComposerDraftsAndDeepLinks() {
        let app = JobApplication(
            company: "Traveloka",
            role: "iOS Developer",
            platform: .glints,
            hrName: "Raka",
            hrEmail: "raka@traveloka.com",
            hrPhone: "0812-3456-7890"
        )

        let idDraft = FollowUpComposer.compose(for: app, tone: .politeCheckIn, language: .indonesian, candidateName: "Saeful")
        XCTAssertTrue(idDraft.body.contains("Halo Kak Raka"))
        XCTAssertTrue(idDraft.body.contains("Traveloka"))
        XCTAssertTrue(idDraft.body.contains("Glints"))

        let enDraft = FollowUpComposer.compose(for: app, tone: .postInterviewThankYou, language: .english, candidateName: "Saeful")
        XCTAssertTrue(enDraft.body.contains("Hi Raka"))
        XCTAssertTrue(enDraft.subject.contains("Thank you"))

        XCTAssertEqual(FollowUpComposer.normalizePhoneForWhatsApp("0812-3456-7890"), "6281234567890")
        let wa = FollowUpComposer.whatsAppURL(phone: app.hrPhone, message: "Halo")
        XCTAssertEqual(wa?.host, "wa.me")
        XCTAssertEqual(wa?.path, "/6281234567890")

        let mail = FollowUpComposer.mailURL(email: app.hrEmail, subject: "Test", body: "Body")
        XCTAssertEqual(mail?.scheme, "mailto")
        XCTAssertEqual(mail?.path, "raka@traveloka.com")
    }

    func testCalendarICSAndCSVRoundTrip() {
        let scheduledDate = Date(timeIntervalSince1970: 1_798_000_000)
        let original = JobApplication(
            company: "GoTo, Inc.",
            role: "iOS Engineer \"Core\"",
            platform: .linkedin,
            jobURL: "https://linkedin.com/jobs/view/123",
            stage: .interview,
            employmentType: .internship,
            workMode: .hybrid,
            location: "Jakarta Selatan",
            compensation: "Rp 6.500.000",
            hrName: "Nadia",
            hrEmail: "nadia@goto.com",
            hrPhone: "+6281200001111",
            nextStepTitle: "Technical Interview",
            nextStepDate: scheduledDate,
            notes: "Review SwiftUI, Concurrency"
        )

        let ics = DataPortability.makeICS(for: original)
        XCTAssertNotNil(ics)
        XCTAssertTrue(ics?.contains("BEGIN:VCALENDAR") ?? false)
        XCTAssertTrue(ics?.contains("SUMMARY:Technical Interview — GoTo\\, Inc.") ?? false)
        XCTAssertTrue(ics?.contains("BEGIN:VALARM") ?? false)

        let csv = DataPortability.exportCSV(applications: [original])
        let parsed = DataPortability.importCSV(csv)
        XCTAssertEqual(parsed.count, 1)
        XCTAssertEqual(parsed.first?.company, "GoTo, Inc.")
        XCTAssertEqual(parsed.first?.role, "iOS Engineer \"Core\"")
        XCTAssertEqual(parsed.first?.platform, .linkedin)
        XCTAssertEqual(parsed.first?.stage, .interview)
        XCTAssertEqual(parsed.first?.notes, "Review SwiftUI, Concurrency")
    }
}
