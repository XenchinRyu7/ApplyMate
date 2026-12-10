import SwiftUI
import Charts

struct InsightsView: View {
    @EnvironmentObject private var store: ApplicationStore
    @State private var showingSettings = false

    private struct StageDatum: Identifiable {
        let stage: ApplicationStage
        let count: Int
        var id: String { stage.rawValue }
    }

    private struct PlatformDatum: Identifiable {
        let platform: JobPlatform
        let total: Int
        let responded: Int
        var id: String { platform.rawValue }
    }

    private var stageData: [StageDatum] {
        ApplicationStage.pipelineStages.map { stage in
            StageDatum(
                stage: stage,
                count: store.activeApplications.filter { $0.stage == stage }.count
            )
        }
    }

    private var platformData: [PlatformDatum] {
        let grouped = Dictionary(grouping: store.activeApplications, by: \.platform)
        return grouped.map { platform, apps in
            let responded = apps.filter {
                $0.stage == .assessment || $0.stage == .interview || $0.stage == .offer || $0.stage == .rejected
            }.count
            return PlatformDatum(platform: platform, total: apps.count, responded: responded)
        }
        .sorted { $0.total > $1.total }
    }

    var body: some View {
        let metrics = store.metrics()

        NavigationStack {
            List {
                // Key Conversion KPIs
                Section("Overview") {
                    HStack(spacing: 0) {
                        kpiBlock(
                            value: "\(metrics.totalCount)",
                            label: "Tracked",
                            tint: .primary
                        )
                        Divider().frame(height: 32)
                        kpiBlock(
                            value: "\(Int((metrics.responseRate * 100).rounded()))%",
                            label: "Response",
                            tint: AppTheme.accent
                        )
                        Divider().frame(height: 32)
                        kpiBlock(
                            value: "\(metrics.offerCount)",
                            label: "Offers",
                            tint: AppTheme.success
                        )
                    }
                    .listRowInsets(EdgeInsets(top: 12, leading: 0, bottom: 12, trailing: 0))
                }

                // Stage Funnel (Native Apple Swift Charts)
                Section("Pipeline Funnel") {
                    if store.activeApplications.isEmpty {
                        Text("Add applications to see your funnel.")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    } else {
                        Chart(stageData) { item in
                            BarMark(
                                x: .value("Count", item.count),
                                y: .value("Stage", item.stage.shortTitle)
                            )
                            .foregroundStyle(AppTheme.color(for: item.stage).gradient)
                            .cornerRadius(5)
                            .annotation(position: .trailing, alignment: .leading) {
                                Text("\(item.count)")
                                    .font(.caption2.weight(.semibold))
                                    .foregroundStyle(.secondary)
                                    .monospacedDigit()
                            }
                        }
                        .chartXAxis(.hidden)
                        .chartYAxis {
                            AxisMarks { _ in
                                AxisValueLabel()
                                    .font(.caption)
                            }
                        }
                        .frame(height: 185)
                        .padding(.vertical, 6)
                    }
                }

                // Portal Effectiveness
                if !platformData.isEmpty {
                    Section("Portals") {
                        ForEach(platformData) { item in
                            HStack {
                                Text(item.platform.title)
                                    .font(.subheadline.weight(.medium))
                                Spacer()
                                Text("\(item.responded)/\(item.total) replied")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                                    .monospacedDigit()
                            }
                        }
                    }
                }
            }
            .listStyle(.insetGrouped)
            .navigationTitle("Insights")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showingSettings = true
                    } label: {
                        Image(systemName: "gearshape")
                    }
                    .accessibilityLabel("Settings")
                }
            }
            .sheet(isPresented: $showingSettings) {
                SettingsView()
            }
        }
    }

    private func kpiBlock(value: String, label: String, tint: Color) -> some View {
        VStack(spacing: 3) {
            Text(value)
                .font(.title2.weight(.semibold))
                .monospacedDigit()
                .foregroundStyle(tint)
            Text(label)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
    }
}
