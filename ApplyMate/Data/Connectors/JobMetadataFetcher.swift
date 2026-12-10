import Foundation

struct JobPageMetadata: Equatable {
    var suggestedRole: String?
    var suggestedCompany: String?
    var rawTitle: String?
}

enum JobMetadataFetcher {
    static func fetch(url: URL) async -> JobPageMetadata? {
        var request = URLRequest(url: url, cachePolicy: .reloadIgnoringLocalCacheData, timeoutInterval: 6)
        request.setValue(
            "Mozilla/5.0 (iPhone; CPU iPhone OS 18_0 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/18.0 Mobile/15E148 Safari/604.1",
            forHTTPHeaderField: "User-Agent"
        )
        do {
            let (data, response) = try await URLSession.shared.data(for: request)
            guard let http = response as? HTTPURLResponse, (200..<400).contains(http.statusCode) else {
                return nil
            }
            let prefixData = data.prefix(65_536)
            guard let html = String(data: prefixData, encoding: .utf8)
                ?? String(data: prefixData, encoding: .isoLatin1) else {
                return nil
            }
            return extractMetadata(from: html, url: url)
        } catch {
            return nil
        }
    }

    static func extractMetadata(from html: String, url: URL? = nil) -> JobPageMetadata {
        let ogTitle = extractMetaContent(in: html, attr: "property", value: "og:title")
            ?? extractMetaContent(in: html, attr: "name", value: "twitter:title")
            ?? extractTitleTag(in: html)
        let siteName = extractMetaContent(in: html, attr: "property", value: "og:site_name")

        guard let raw = ogTitle?.trimmingCharacters(in: .whitespacesAndNewlines), !raw.isEmpty else {
            return JobPageMetadata(suggestedRole: nil, suggestedCompany: nil, rawTitle: nil)
        }

        let decoded = decodeHTMLEntities(raw)
        let (role, company) = parseRoleAndCompany(fromTitle: decoded, siteName: siteName)
        return JobPageMetadata(
            suggestedRole: role,
            suggestedCompany: company,
            rawTitle: decoded
        )
    }

    static func parseRoleAndCompany(fromTitle title: String, siteName: String? = nil) -> (String?, String?) {
        // Strip known portal suffixes like "| LinkedIn", "- Glints", "| JobStreet"
        let portalNoise = [
            " | LinkedIn", " - LinkedIn", " | Glints", " - Glints",
            " | JobStreet", " - JobStreet", " | Kalibrr", " - Kalibrr",
            " | Dealls", " - Dealls", " | Indeed", " - Indeed", " | Wellfound"
        ]
        var cleaned = title
        for suffix in portalNoise {
            if let range = cleaned.range(of: suffix, options: .caseInsensitive) {
                cleaned = String(cleaned[..<range.lowerBound])
            }
        }
        if let site = siteName, !site.isEmpty {
            for sep in [" | ", " - ", " — ", " · "] {
                let candidate = sep + site
                if let range = cleaned.range(of: candidate, options: .caseInsensitive) {
                    cleaned = String(cleaned[..<range.lowerBound])
                }
            }
        }
        cleaned = cleaned.trimmingCharacters(in: .whitespacesAndNewlines)

        // Pattern 1: "Company hiring Role in Location" (LinkedIn public job pages)
        if let hiringRange = cleaned.range(of: " hiring ", options: .caseInsensitive) {
            let company = String(cleaned[..<hiringRange.lowerBound]).trimmingCharacters(in: .whitespaces)
            var role = String(cleaned[hiringRange.upperBound...]).trimmingCharacters(in: .whitespaces)
            if let inRange = role.range(of: " in ", options: [.caseInsensitive, .backwards]) {
                role = String(role[..<inRange.lowerBound]).trimmingCharacters(in: .whitespaces)
            }
            return (role.isEmpty ? nil : role, company.isEmpty ? nil : company)
        }

        // Pattern 2: "Role at Company" or "Role di Company"
        for marker in [" at ", " di ", " @ "] {
            if let range = cleaned.range(of: marker, options: .caseInsensitive) {
                let role = String(cleaned[..<range.lowerBound]).trimmingCharacters(in: .whitespaces)
                let company = String(cleaned[range.upperBound...]).trimmingCharacters(in: .whitespaces)
                return (role.isEmpty ? nil : role, company.isEmpty ? nil : company)
            }
        }

        // Pattern 3: "Role - Company" or "Role — Company"
        for sep in [" — ", " - ", " | "] {
            let parts = cleaned.components(separatedBy: sep).map { $0.trimmingCharacters(in: .whitespaces) }.filter { !$0.isEmpty }
            if parts.count >= 2 {
                return (parts[0], parts[1])
            }
        }

        return (cleaned.isEmpty ? nil : cleaned, nil)
    }

    private static func extractMetaContent(in html: String, attr: String, value: String) -> String? {
        let escapedVal = NSRegularExpression.escapedPattern(for: value)
        let patterns = [
            "<meta[^>]*\\b\(attr)\\s*=\\s*[\"']\(escapedVal)[\"'][^>]*\\bcontent\\s*=\\s*[\"']([^\"']+)[\"']",
            "<meta[^>]*\\bcontent\\s*=\\s*[\"']([^\"']+)[\"'][^>]*\\b\(attr)\\s*=\\s*[\"']\(escapedVal)[\"']"
        ]
        for pattern in patterns {
            if let regex = try? NSRegularExpression(pattern: pattern, options: [.caseInsensitive]),
               let match = regex.firstMatch(in: html, range: NSRange(html.startIndex..., in: html)),
               let range = Range(match.range(at: 1), in: html) {
                return String(html[range])
            }
        }
        return nil
    }

    private static func extractTitleTag(in html: String) -> String? {
        guard let regex = try? NSRegularExpression(pattern: "<title[^>]*>([^<]+)</title>", options: [.caseInsensitive]),
              let match = regex.firstMatch(in: html, range: NSRange(html.startIndex..., in: html)),
              let range = Range(match.range(at: 1), in: html) else {
            return nil
        }
        return String(html[range])
    }

    private static func decodeHTMLEntities(_ text: String) -> String {
        text
            .replacingOccurrences(of: "&amp;", with: "&")
            .replacingOccurrences(of: "&quot;", with: "\"")
            .replacingOccurrences(of: "&#39;", with: "'")
            .replacingOccurrences(of: "&apos;", with: "'")
            .replacingOccurrences(of: "&lt;", with: "<")
            .replacingOccurrences(of: "&gt;", with: ">")
            .replacingOccurrences(of: "&nbsp;", with: " ")
    }
}
