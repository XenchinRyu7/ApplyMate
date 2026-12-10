import SwiftUI

enum AppTheme {
    static let canvas = Color(.systemGroupedBackground)
    static let surface = Color(.secondarySystemGroupedBackground)
    static let elevatedSurface = Color(.tertiarySystemGroupedBackground)
    static let hairline = Color(.separator).opacity(0.45)

    static let accent = Color("AccentColor")
    static let success = Color(red: 0.13, green: 0.62, blue: 0.39)
    static let warning = Color(red: 0.85, green: 0.52, blue: 0.12)
    static let danger = Color(red: 0.82, green: 0.25, blue: 0.27)
    static let info = Color(red: 0.18, green: 0.48, blue: 0.88)

    static func color(for stage: ApplicationStage) -> Color {
        switch stage {
        case .saved: return Color(.secondaryLabel)
        case .applied: return Color(red: 0.35, green: 0.44, blue: 0.62)
        case .assessment: return Color(red: 0.43, green: 0.36, blue: 0.78)
        case .interview: return info
        case .offer: return success
        case .rejected: return danger
        case .ghosted: return warning
        case .withdrawn: return Color(.tertiaryLabel)
        }
    }

    static func color(for risk: GhostingRisk) -> Color {
        switch risk {
        case .inactive, .healthy: return Color(.secondaryLabel)
        case .followUpDue: return warning
        case .likelyGhosted: return danger
        }
    }
}

struct CompanyMonogram: View {
    let initials: String
    let stage: ApplicationStage
    var size: CGFloat = 40

    var body: some View {
        let tint = AppTheme.color(for: stage)
        Text(initials.isEmpty ? "?" : initials)
            .font(.system(size: size * 0.36, weight: .semibold, design: .default))
            .foregroundStyle(tint)
            .frame(width: size, height: size)
            .background(tint.opacity(0.11), in: RoundedRectangle(cornerRadius: size * 0.26, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: size * 0.26, style: .continuous)
                    .strokeBorder(tint.opacity(0.18), lineWidth: 0.75)
            )
    }
}

struct StageBadge: View {
    let stage: ApplicationStage

    var body: some View {
        let tint = AppTheme.color(for: stage)
        HStack(spacing: 5) {
            Circle()
                .fill(tint)
                .frame(width: 6, height: 6)
            Text(stage.shortTitle)
                .font(.caption.weight(.medium))
                .foregroundStyle(tint)
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .background(tint.opacity(0.10), in: Capsule())
    }
}

struct RiskBadge: View {
    let risk: GhostingRisk
    let days: Int

    var body: some View {
        if risk == .followUpDue || risk == .likelyGhosted {
            let tint = AppTheme.color(for: risk)
            HStack(spacing: 4) {
                Image(systemName: risk == .likelyGhosted ? "exclamationmark.circle.fill" : "clock.fill")
                    .font(.system(size: 10, weight: .semibold))
                Text("\(days)d")
                    .font(.caption2.weight(.semibold))
                    .monospacedDigit()
            }
            .foregroundStyle(tint)
            .padding(.horizontal, 7)
            .padding(.vertical, 3)
            .background(tint.opacity(0.12), in: Capsule())
        }
    }
}

struct PlatformTag: View {
    let platform: JobPlatform

    var body: some View {
        Text(platform.title)
            .font(.caption2.weight(.medium))
            .foregroundStyle(.secondary)
            .padding(.horizontal, 6)
            .padding(.vertical, 2)
            .background(Color(.tertiarySystemFill), in: RoundedRectangle(cornerRadius: 5, style: .continuous))
    }
}
