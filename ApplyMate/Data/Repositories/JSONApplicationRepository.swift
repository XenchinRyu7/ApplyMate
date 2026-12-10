import Foundation

final class JSONApplicationRepository: ApplicationRepositoryProtocol {
    private let fileURL: URL

    init(fileURL: URL? = nil) {
        if let fileURL {
            self.fileURL = fileURL
        } else {
            let appSupport = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first
                ?? FileManager.default.temporaryDirectory
            let folder = appSupport.appendingPathComponent("ApplyMate", isDirectory: true)
            try? FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
            self.fileURL = folder.appendingPathComponent("applications.json")
        }
    }

    func load() -> ApplyMateSnapshot? {
        guard FileManager.default.fileExists(atPath: fileURL.path) else { return nil }
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        guard let data = try? Data(contentsOf: fileURL),
              let snapshot = try? decoder.decode(ApplyMateSnapshot.self, from: data) else {
            return nil
        }
        return snapshot
    }

    @discardableResult
    func save(_ snapshot: ApplyMateSnapshot) -> Bool {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        encoder.dateEncodingStrategy = .iso8601
        do {
            let data = try encoder.encode(snapshot)
            try FileManager.default.createDirectory(
                at: fileURL.deletingLastPathComponent(),
                withIntermediateDirectories: true
            )
            try data.write(to: fileURL, options: [.atomic])
            return true
        } catch {
            return false
        }
    }

    static func makeSeedApplications(reference: Date = Date()) -> [JobApplication] {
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
                notes: "Fokus diskusi: Swift concurrency (async/await), memory management, dan Clean Architecture.",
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
                notes: "Perlu rapikan case study sebelum submit.",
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
