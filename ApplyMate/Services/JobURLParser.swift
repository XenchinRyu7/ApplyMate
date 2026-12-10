import Foundation

struct ParsedJobLink: Equatable {
    var normalizedURL: String
    var platform: JobPlatform
    var suggestedCompany: String?
    var suggestedRole: String?
}

enum JobURLParser {
    static func parse(_ rawInput: String) -> ParsedJobLink? {
        let trimmed = rawInput.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return nil }

        let candidate = trimmed.contains("://") ? trimmed : "https://\(trimmed)"
        guard var components = URLComponents(string: candidate),
              let rawHost = components.host?.lowercased(),
              rawHost.contains(".") else {
            return nil
        }

        // Strip noisy tracking query parameters while keeping meaningful job IDs
        let trackingKeys: Set<String> = [
            "utm_source", "utm_medium", "utm_campaign", "utm_term", "utm_content",
            "refid", "trackingid", "trk", "fbclid", "gclid", "lipi", "eBP"
        ]
        if let items = components.queryItems {
            let filtered = items.filter { !trackingKeys.contains($0.name.lowercased()) }
            components.queryItems = filtered.isEmpty ? nil : filtered
        }

        let normalized = components.string ?? candidate
        let pathSegments = components.path
            .split(separator: "/")
            .map(String.init)
            .filter { !$0.isEmpty }

        let platform = detectPlatform(host: rawHost, path: components.path.lowercased())
        let (company, role) = extractHints(platform: platform, host: rawHost, segments: pathSegments)

        return ParsedJobLink(
            normalizedURL: normalized,
            platform: platform,
            suggestedCompany: company,
            suggestedRole: role
        )
    }

    static func isLikelyJobURL(_ rawInput: String) -> Bool {
        guard let parsed = parse(rawInput) else { return false }
        switch parsed.platform {
        case .linkedin, .glints, .jobstreet, .kalibrr, .dealls, .indeed, .wellfound, .greenhouse, .lever, .workday:
            return true
        case .companySite:
            let lower = parsed.normalizedURL.lowercased()
            return lower.contains("/job") || lower.contains("/career") || lower.contains("/loker") || lower.contains("careers.")
        case .referral, .other:
            return false
        }
    }

    private static func detectPlatform(host: String, path: String) -> JobPlatform {
        if host.contains("linkedin.com") { return .linkedin }
        if host.contains("glints.com") { return .glints }
        if host.contains("jobstreet.") { return .jobstreet }
        if host.contains("kalibrr.com") { return .kalibrr }
        if host.contains("dealls.com") { return .dealls }
        if host.contains("indeed.") { return .indeed }
        if host.contains("wellfound.com") || host.contains("angel.co") { return .wellfound }
        if host.contains("greenhouse.io") { return .greenhouse }
        if host.contains("lever.co") { return .lever }
        if host.contains("myworkdayjobs.com") || host.contains("workday.com") { return .workday }
        if host.hasPrefix("careers.") || host.hasPrefix("jobs.") || path.contains("career") || path.contains("jobs") {
            return .companySite
        }
        return .other
    }

    private static func extractHints(platform: JobPlatform, host: String, segments: [String]) -> (String?, String?) {
        switch platform {
        case .dealls:
            // Example: /loker/software-engineer-intern-mobile~bibit
            if let last = segments.last, last.contains("~") {
                let parts = last.split(separator: "~", maxSplits: 1).map(String.init)
                let role = humanizeSlug(parts[0])
                let company = parts.count > 1 ? humanizeSlug(parts[1]) : nil
                return (company, role)
            }
            return (nil, nil)

        case .kalibrr:
            // Example: /c/flip/jobs/241920/product-engineering-intern
            var company: String?
            var role: String?
            if let cIdx = segments.firstIndex(of: "c"), segments.indices.contains(cIdx + 1) {
                company = humanizeSlug(segments[cIdx + 1])
            }
            if let last = segments.last, !last.allSatisfy(\.isNumber) {
                role = humanizeSlug(last)
            }
            return (company, role)

        case .glints:
            // Example: /id/opportunities/jobs/mobile-software-engineer-ios/48210
            if let jobsIdx = segments.firstIndex(of: "jobs"), segments.indices.contains(jobsIdx + 1) {
                let slug = segments[jobsIdx + 1]
                if !slug.allSatisfy(\.isNumber) {
                    return (nil, humanizeSlug(slug))
                }
            }
            return (nil, nil)

        case .greenhouse:
            // Example: boards.greenhouse.io/xendit/jobs/5901283
            if let first = segments.first, first != "embed" {
                return (humanizeSlug(first), nil)
            }
            return (nil, nil)

        case .lever:
            // Example: jobs.lever.co/stripe/uuid
            if let first = segments.first {
                return (humanizeSlug(first), nil)
            }
            return (nil, nil)

        case .workday:
            // Example: grab.wd3.myworkdayjobs.com/...
            if let sub = host.split(separator: ".").first, !sub.isEmpty {
                return (humanizeSlug(String(sub)), nil)
            }
            return (nil, nil)

        case .linkedin:
            // Example: /jobs/view/ios-engineer-at-goto-3984210012
            if let viewIdx = segments.firstIndex(of: "view"), segments.indices.contains(viewIdx + 1) {
                let slug = segments[viewIdx + 1]
                if let range = slug.range(of: "-at-") {
                    let rolePart = String(slug[..<range.lowerBound])
                    var companyPart = String(slug[range.upperBound...])
                    // Strip trailing numeric job ID
                    let tokens = companyPart.split(separator: "-")
                    if let last = tokens.last, last.allSatisfy(\.isNumber) {
                        companyPart = tokens.dropLast().joined(separator: "-")
                    }
                    return (humanizeSlug(companyPart), humanizeSlug(rolePart))
                }
            }
            return (nil, nil)

        case .companySite:
            let parts = host.split(separator: ".").map(String.init)
            let cleaned = parts.filter { !["www", "careers", "jobs", "career", "com", "id", "co", "io", "org", "net"].contains($0) }
            if let core = cleaned.first {
                return (humanizeSlug(core), nil)
            }
            return (nil, nil)

        case .jobstreet, .indeed, .wellfound, .referral, .other:
            return (nil, nil)
        }
    }

    static func humanizeSlug(_ slug: String) -> String? {
        let cleaned = slug
            .replacingOccurrences(of: "-", with: " ")
            .replacingOccurrences(of: "_", with: " ")
            .trimmingCharacters(in: .whitespacesAndNewlines)
        guard !cleaned.isEmpty else { return nil }

        let acronyms: Set<String> = ["ios", "qa", "ui", "ux", "api", "sre", "ml", "ai", "hr", "it", "sdk"]
        let words = cleaned.split(separator: " ").map { word -> String in
            let lower = word.lowercased()
            if lower == "ios" { return "iOS" }
            if acronyms.contains(lower) { return lower.uppercased() }
            return lower.prefix(1).uppercased() + lower.dropFirst()
        }
        return words.joined(separator: " ")
    }
}
