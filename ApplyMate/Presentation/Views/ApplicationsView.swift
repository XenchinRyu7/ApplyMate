import SwiftUI
import UIKit

enum PipelineFilter: Hashable, Identifiable {
    case all
    case needsFollowUp
    case stage(ApplicationStage)

    var id: String {
        switch self {
        case .all: return "all"
        case .needsFollowUp: return "followUp"
        case .stage(let s): return s.rawValue
        }
    }

    var title: String {
        switch self {
        case .all: return "All"
        case .needsFollowUp: return "Follow-Up"
        case .stage(let s): return s.shortTitle
        }
    }
}

struct ApplicationsView: View {
    @EnvironmentObject private var store: ApplicationStore

    @State private var searchText = ""
    @State private var selectedFilter: PipelineFilter = .all
    @State private var showingAddSheet = false
    @State private var addInitialURL = ""
    @State private var detectedClipboardLink: ParsedJobLink?
    @State private var dismissedClipboardURL: String?

    private var filters: [PipelineFilter] {
        [
            .all,
            .needsFollowUp,
            .stage(.interview),
            .stage(.assessment),
            .stage(.applied),
            .stage(.offer),
            .stage(.saved)
        ]
    }

    private var filteredApplications: [JobApplication] {
        let base = store.activeApplications
        let stageFiltered: [JobApplication] = {
            switch selectedFilter {
            case .all:
                return base
            case .needsFollowUp:
                return store.applicationsNeedingAttention()
            case .stage(let stage):
                return base.filter { $0.stage == stage }
            }
        }()

        let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !query.isEmpty else {
            return stageFiltered.sorted { $0.lastUpdatedAt > $1.lastUpdatedAt }
        }
        return stageFiltered
            .filter {
                $0.company.localizedCaseInsensitiveContains(query) ||
                $0.role.localizedCaseInsensitiveContains(query) ||
                $0.platform.title.localizedCaseInsensitiveContains(query) ||
                $0.location.localizedCaseInsensitiveContains(query)
            }
            .sorted { $0.lastUpdatedAt > $1.lastUpdatedAt }
    }

    var body: some View {
        let metrics = store.metrics()
        let upcoming = store.upcomingScheduled()

        NavigationStack {
            List {
                // Summary Strip (Apple Health / Things calm numeric hierarchy)
                Section {
                    SummaryMetricsStrip(metrics: metrics)
                        .listRowInsets(EdgeInsets(top: 12, leading: 0, bottom: 12, trailing: 0))
                }

                // Smart Clipboard Banner when user copied a job link from LinkedIn/Glints/Dealls/etc.
                if let clip = detectedClipboardLink {
                    Section {
                        HStack(spacing: 12) {
                            Image(systemName: "link.badge.plus")
                                .font(.subheadline.weight(.semibold))
                                .foregroundStyle(AppTheme.accent)
                                .frame(width: 32, height: 32)
                                .background(AppTheme.accent.opacity(0.12), in: RoundedRectangle(cornerRadius: 8, style: .continuous))
                            VStack(alignment: .leading, spacing: 2) {
                                Text("Job link from \(clip.platform.title)")
                                    .font(.subheadline.weight(.semibold))
                                Text(clip.suggestedRole ?? clip.suggestedCompany ?? clip.normalizedURL)
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                                    .lineLimit(1)
                            }
                            Spacer()
                            Button("Add") {
                                addInitialURL = clip.normalizedURL
                                dismissedClipboardURL = clip.normalizedURL
                                detectedClipboardLink = nil
                                showingAddSheet = true
                            }
                            .buttonStyle(.borderedProminent)
                            .controlSize(.small)
                            Button {
                                dismissedClipboardURL = clip.normalizedURL
                                detectedClipboardLink = nil
                            } label: {
                                Image(systemName: "xmark")
                                    .font(.caption.weight(.semibold))
                                    .foregroundStyle(.secondary)
                            }
                            .buttonStyle(.plain)
                        }
                        .padding(.vertical, 2)
                    }
                }

                // Upcoming interviews / assessments
                if let next = upcoming.first, let nextDate = next.nextStepDate, searchText.isEmpty, selectedFilter == .all {
                    Section("Up Next") {
                        NavigationLink {
                            ApplicationDetailView(applicationID: next.id)
                        } label: {
                            HStack(spacing: 12) {
                                RoundedRectangle(cornerRadius: 3, style: .continuous)
                                    .fill(AppTheme.info)
                                    .frame(width: 3, height: 34)
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(next.nextStepTitle.isEmpty ? next.stage.title : next.nextStepTitle)
                                        .font(.subheadline.weight(.semibold))
                                        .lineLimit(1)
                                    Text("\(next.company) • \(nextDate.formatted(date: .abbreviated, time: .shortened))")
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                        .monospacedDigit()
                                }
                            }
                            .padding(.vertical, 2)
                        }
                    }
                }

                // Filter strip + applications list
                Section {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            ForEach(filters) { filter in
                                FilterChip(
                                    title: filter.title,
                                    count: count(for: filter),
                                    isSelected: selectedFilter == filter
                                ) {
                                    withAnimation(.snappy(duration: 0.2)) {
                                        selectedFilter = filter
                                    }
                                }
                            }
                        }
                        .padding(.horizontal, 16)
                        .padding(.vertical, 2)
                    }
                    .listRowInsets(EdgeInsets(top: 8, leading: 0, bottom: 8, trailing: 0))
                    .listRowBackground(Color.clear)
                }

                Section {
                    if filteredApplications.isEmpty {
                        ContentUnavailableView(
                            searchText.isEmpty ? "No Applications" : "No Results",
                            systemImage: searchText.isEmpty ? "tray" : "magnifyingglass",
                            description: Text(
                                searchText.isEmpty
                                ? "Tap + to track a role from LinkedIn, Glints, Dealls, or JobStreet."
                                : "Try another company, role, or portal name."
                            )
                        )
                        .listRowBackground(Color.clear)
                    } else {
                        ForEach(filteredApplications) { app in
                            NavigationLink {
                                ApplicationDetailView(applicationID: app.id)
                            } label: {
                                ApplicationRowView(
                                    application: app,
                                    preferences: store.preferences
                                )
                            }
                            .swipeActions(edge: .leading, allowsFullSwipe: true) {
                                if let next = app.stage.nextStage {
                                    Button {
                                        store.setStage(next, for: app.id)
                                    } label: {
                                        Label(next.shortTitle, systemImage: "arrow.right")
                                    }
                                    .tint(AppTheme.color(for: next))
                                }
                            }
                            .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                                Button(role: .destructive) {
                                    store.delete(id: app.id)
                                } label: {
                                    Label("Delete", systemImage: "trash")
                                }
                                Button {
                                    store.toggleArchive(for: app.id)
                                } label: {
                                    Label("Archive", systemImage: "archivebox")
                                }
                                .tint(.gray)
                            }
                        }
                    }
                } header: {
                    if !filteredApplications.isEmpty {
                        Text("\(filteredApplications.count) \(filteredApplications.count == 1 ? "Role" : "Roles")")
                    }
                }
            }
            .listStyle(.insetGrouped)
            .navigationTitle("Applications")
            .searchable(text: $searchText, prompt: "Company, role, or portal")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        addInitialURL = ""
                        showingAddSheet = true
                    } label: {
                        Image(systemName: "plus")
                            .fontWeight(.semibold)
                    }
                    .accessibilityLabel("Add Application")
                }
            }
            .sheet(isPresented: $showingAddSheet) {
                ApplicationEditorSheet(existing: nil, initialURL: addInitialURL) { created in
                    store.add(created)
                }
            }
            .onAppear {
                checkClipboardForJobLink()
            }
        }
    }

    private func checkClipboardForJobLink() {
        guard UIPasteboard.general.hasURLs || UIPasteboard.general.hasStrings,
              let text = UIPasteboard.general.string,
              JobURLParser.isLikelyJobURL(text),
              let parsed = JobURLParser.parse(text),
              parsed.normalizedURL != dismissedClipboardURL,
              !store.applications.contains(where: { $0.jobURL == parsed.normalizedURL }) else {
            return
        }
        detectedClipboardLink = parsed
    }

    private func count(for filter: PipelineFilter) -> Int {
        switch filter {
        case .all:
            return store.activeApplications.count
        case .needsFollowUp:
            return store.applicationsNeedingAttention().count
        case .stage(let stage):
            return store.activeApplications.filter { $0.stage == stage }.count
        }
    }
}

private struct SummaryMetricsStrip: View {
    let metrics: PipelineMetrics

    var body: some View {
        HStack(spacing: 0) {
            metricCell(value: "\(metrics.activeCount)", label: "Active", tint: .primary)
            Divider().frame(height: 30)
            metricCell(value: "\(metrics.interviewCount)", label: "Interviews", tint: AppTheme.info)
            Divider().frame(height: 30)
            metricCell(
                value: "\(metrics.needsFollowUpCount)",
                label: "Follow-Up",
                tint: metrics.needsFollowUpCount > 0 ? AppTheme.warning : .secondary
            )
            Divider().frame(height: 30)
            metricCell(
                value: "\(Int((metrics.responseRate * 100).rounded()))%",
                label: "Response",
                tint: AppTheme.success
            )
        }
    }

    private func metricCell(value: String, label: String, tint: Color) -> some View {
        VStack(spacing: 3) {
            Text(value)
                .font(.title3.weight(.semibold))
                .monospacedDigit()
                .foregroundStyle(tint)
            Text(label)
                .font(.caption2)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
    }
}

private struct FilterChip: View {
    let title: String
    let count: Int
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 5) {
                Text(title)
                    .font(.subheadline.weight(isSelected ? .semibold : .regular))
                if count > 0 {
                    Text("\(count)")
                        .font(.caption2.weight(.medium))
                        .monospacedDigit()
                        .opacity(isSelected ? 0.85 : 0.6)
                }
            }
            .foregroundStyle(isSelected ? Color.white : Color.primary)
            .padding(.horizontal, 12)
            .padding(.vertical, 7)
            .background(
                isSelected ? AppTheme.accent : AppTheme.surface,
                in: Capsule()
            )
            .overlay(
                Capsule()
                    .strokeBorder(isSelected ? Color.clear : AppTheme.hairline, lineWidth: 0.75)
            )
        }
        .buttonStyle(.plain)
    }
}

struct ApplicationRowView: View {
    let application: JobApplication
    let preferences: ApplyMatePreferences

    var body: some View {
        let risk = application.ghostingRisk(
            followUpThresholdDays: preferences.followUpThresholdDays,
            ghostedThresholdDays: preferences.ghostedThresholdDays
        )
        let days = application.daysSinceLastUpdate()

        HStack(spacing: 12) {
            CompanyMonogram(initials: application.companyInitials, stage: application.stage, size: 40)

            VStack(alignment: .leading, spacing: 3) {
                Text(application.role)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.primary)
                    .lineLimit(1)

                HStack(spacing: 6) {
                    Text(application.company)
                        .font(.caption.weight(.medium))
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                    PlatformTag(platform: application.platform)
                }
            }

            Spacer(minLength: 6)

            VStack(alignment: .trailing, spacing: 4) {
                StageBadge(stage: application.stage)
                if risk == .followUpDue || risk == .likelyGhosted {
                    RiskBadge(risk: risk, days: days)
                } else {
                    Text(days == 0 ? "Today" : "\(days)d")
                        .font(.caption2)
                        .foregroundStyle(.tertiary)
                        .monospacedDigit()
                }
            }
        }
        .padding(.vertical, 3)
    }
}
