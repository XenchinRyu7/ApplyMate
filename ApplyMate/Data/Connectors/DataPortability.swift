import Foundation

enum DataPortability {
    // MARK: - Apple Calendar / RFC 5545 .ics Export

    static func makeICS(for app: JobApplication, durationMinutes: Int = 60) -> String? {
        guard let start = app.nextStepDate else { return nil }
        let end = Calendar.current.date(byAdding: .minute, value: durationMinutes, to: start) ?? start.addingTimeInterval(3600)
        let formatter = DateFormatter()
        formatter.calendar = Calendar(identifier: .gregorian)
        formatter.timeZone = TimeZone(secondsFromGMT: 0)
        formatter.dateFormat = "yyyyMMdd'T'HHmmss'Z'"

        let summary = escapeICS("\(app.nextStepTitle.isEmpty ? app.stage.title : app.nextStepTitle) — \(app.company)")
        let descParts = [
            "Role: \(app.role)",
            "Portal: \(app.platform.title)",
            app.hrName.isEmpty ? nil : "Contact: \(app.hrName)",
            app.jobURL.isEmpty ? nil : "Link: \(app.jobURL)",
            app.notes.isEmpty ? nil : "Notes: \(app.notes)"
        ].compactMap { $0 }
        let description = escapeICS(descParts.joined(separator: "\n"))
        let location = escapeICS(app.location.isEmpty ? app.workMode.title : app.location)

        return [
            "BEGIN:VCALENDAR",
            "VERSION:2.0",
            "PRODID:-//ApplyMate//iOS//EN",
            "BEGIN:VEVENT",
            "UID:\(app.id.uuidString)@applymate.local",
            "DTSTAMP:\(formatter.string(from: Date()))",
            "DTSTART:\(formatter.string(from: start))",
            "DTEND:\(formatter.string(from: end))",
            "SUMMARY:\(summary)",
            "DESCRIPTION:\(description)",
            "LOCATION:\(location)",
            "BEGIN:VALARM",
            "TRIGGER:-PT30M",
            "ACTION:DISPLAY",
            "DESCRIPTION:Upcoming \(summary)",
            "END:VALARM",
            "END:VEVENT",
            "END:VCALENDAR"
        ].joined(separator: "\r\n")
    }

    static func writeTempICSFile(for app: JobApplication) -> URL? {
        guard let content = makeICS(for: app) else { return nil }
        let safeCompany = app.company.filter { $0.isLetter || $0.isNumber }
        let filename = "ApplyMate-\(safeCompany.isEmpty ? "Interview" : safeCompany).ics"
        let url = FileManager.default.temporaryDirectory.appendingPathComponent(filename)
        do {
            try content.write(to: url, atomically: true, encoding: .utf8)
            return url
        } catch {
            return nil
        }
    }

    private static func escapeICS(_ value: String) -> String {
        value
            .replacingOccurrences(of: "\\", with: "\\\\")
            .replacingOccurrences(of: ";", with: "\\;")
            .replacingOccurrences(of: ",", with: "\\,")
            .replacingOccurrences(of: "\n", with: "\\n")
    }

    // MARK: - CSV Export & Import (Notion / Google Sheets / Excel compatible)

    static let csvHeader = "Company,Role,Platform,Stage,Type,WorkMode,Location,Compensation,URL,HRName,HREmail,HRPhone,Notes"

    static func exportCSV(applications: [JobApplication]) -> String {
        var lines = [csvHeader]
        for app in applications {
            let fields = [
                app.company,
                app.role,
                app.platform.rawValue,
                app.stage.rawValue,
                app.employmentType.rawValue,
                app.workMode.rawValue,
                app.location,
                app.compensation,
                app.jobURL,
                app.hrName,
                app.hrEmail,
                app.hrPhone,
                app.notes
            ]
            lines.append(fields.map(escapeCSV).joined(separator: ","))
        }
        return lines.joined(separator: "\n")
    }

    static func writeTempCSVFile(applications: [JobApplication]) -> URL? {
        let csv = exportCSV(applications: applications)
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("ApplyMate-Applications.csv")
        do {
            try csv.write(to: url, atomically: true, encoding: .utf8)
            return url
        } catch {
            return nil
        }
    }

    static func importCSV(_ csv: String) -> [JobApplication] {
        let rows = parseCSVRows(csv)
        guard rows.count >= 2 else { return [] }
        var imported: [JobApplication] = []
        for row in rows.dropFirst() {
            guard row.count >= 2 else { continue }
            let company = row[0].trimmingCharacters(in: .whitespacesAndNewlines)
            let role = row[1].trimmingCharacters(in: .whitespacesAndNewlines)
            guard !company.isEmpty, !role.isEmpty else { continue }

            func field(_ idx: Int) -> String {
                row.indices.contains(idx) ? row[idx].trimmingCharacters(in: .whitespacesAndNewlines) : ""
            }

            let rawURL = field(8)
            let platform = JobPlatform(rawValue: field(2).lowercased())
                ?? JobPlatform.allCases.first(where: { $0.title.caseInsensitiveCompare(field(2)) == .orderedSame })
                ?? JobURLParser.parse(rawURL)?.platform
                ?? .other
            let stage = ApplicationStage(rawValue: field(3).lowercased())
                ?? ApplicationStage.allCases.first(where: { $0.title.caseInsensitiveCompare(field(3)) == .orderedSame })
                ?? .applied
            let empType = EmploymentType(rawValue: field(4)) ?? .internship
            let workMode = WorkMode(rawValue: field(5).lowercased()) ?? .hybrid

            imported.append(
                JobApplication(
                    company: company,
                    role: role,
                    platform: platform,
                    jobURL: rawURL,
                    stage: stage,
                    employmentType: empType,
                    workMode: workMode,
                    location: field(6),
                    compensation: field(7),
                    hrName: field(9),
                    hrEmail: field(10),
                    hrPhone: field(11),
                    notes: field(12)
                )
            )
        }
        return imported
    }

    private static func escapeCSV(_ value: String) -> String {
        let needsQuotes = value.contains(",") || value.contains("\"") || value.contains("\n") || value.contains("\r")
        let escaped = value.replacingOccurrences(of: "\"", with: "\"\"")
        return needsQuotes ? "\"\(escaped)\"" : escaped
    }

    private static func parseCSVRows(_ text: String) -> [[String]] {
        var rows: [[String]] = []
        var currentRow: [String] = []
        var currentField = ""
        var inQuotes = false
        let chars = Array(text)
        var i = 0

        while i < chars.count {
            let c = chars[i]
            if inQuotes {
                if c == "\"" {
                    if i + 1 < chars.count && chars[i + 1] == "\"" {
                        currentField.append("\"")
                        i += 1
                    } else {
                        inQuotes = false
                    }
                } else {
                    currentField.append(c)
                }
            } else {
                if c == "\"" {
                    inQuotes = true
                } else if c == "," {
                    currentRow.append(currentField)
                    currentField = ""
                } else if c == "\n" {
                    currentRow.append(currentField)
                    rows.append(currentRow)
                    currentRow = []
                    currentField = ""
                } else if c != "\r" {
                    currentField.append(c)
                }
            }
            i += 1
        }
        if !currentField.isEmpty || !currentRow.isEmpty {
            currentRow.append(currentField)
            rows.append(currentRow)
        }
        return rows
    }
}
