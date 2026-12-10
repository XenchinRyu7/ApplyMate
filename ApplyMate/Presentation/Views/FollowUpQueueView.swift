import SwiftUI

struct FollowUpQueueView: View {
    @EnvironmentObject private var store: ApplicationStore

    var body: some View {
        let attentionItems = store.applicationsNeedingAttention()

        NavigationStack {
            List {
                if attentionItems.isEmpty {
                    ContentUnavailableView(
                        "All Caught Up",
                        systemImage: "checkmark.circle",
                        description: Text("No applications have gone silent past your \(store.preferences.followUpThresholdDays)-day follow-up threshold.")
                    )
                    .listRowBackground(Color.clear)
                } else {
                    Section {
                        ForEach(attentionItems) { app in
                            let days = app.daysSinceLastUpdate()
                            let risk = app.ghostingRisk(
                                followUpThresholdDays: store.preferences.followUpThresholdDays,
                                ghostedThresholdDays: store.preferences.ghostedThresholdDays
                            )
                            NavigationLink {
                                ApplicationDetailView(applicationID: app.id)
                            } label: {
                                HStack(spacing: 12) {
                                    CompanyMonogram(initials: app.companyInitials, stage: app.stage, size: 40)
                                    VStack(alignment: .leading, spacing: 3) {
                                        Text(app.company)
                                            .font(.subheadline.weight(.semibold))
                                        Text(app.role)
                                            .font(.caption)
                                            .foregroundStyle(.secondary)
                                            .lineLimit(1)
                                        Text(risk == .likelyGhosted
                                             ? "Silent for \(days) days — consider follow-up or archive"
                                             : "No reply for \(days) days — good time to check in")
                                            .font(.caption2)
                                            .foregroundStyle(AppTheme.color(for: risk))
                                            .monospacedDigit()
                                    }
                                    Spacer()
                                    RiskBadge(risk: risk, days: days)
                                }
                                .padding(.vertical, 3)
                            }
                            .swipeActions(edge: .trailing) {
                                Button {
                                    store.setStage(.ghosted, for: app.id, note: "Marked ghosted after \(days)d")
                                } label: {
                                    Label("Ghosted", systemImage: "clock.badge.exclamationmark")
                                }
                                .tint(AppTheme.warning)
                            }
                        }
                    } header: {
                        Text("Anti-Ghosting Radar (\(attentionItems.count))")
                    } footer: {
                        Text("Applications awaiting a reply for \(store.preferences.followUpThresholdDays)+ days appear here automatically.")
                    }
                }
            }
            .listStyle(.insetGrouped)
            .navigationTitle("Follow-Up")
        }
    }
}
