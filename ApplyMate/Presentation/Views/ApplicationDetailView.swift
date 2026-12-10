import SwiftUI

struct ApplicationDetailView: View {
    @EnvironmentObject private var store: ApplicationStore
    @Environment(\.openURL) private var openURL
    @Environment(\.dismiss) private var dismiss

    let applicationID: UUID

    @State private var showingEditSheet = false
    @State private var showingFollowUpSheet = false
    @State private var newNoteText = ""
    @State private var showingDeleteConfirm = false

    private var application: JobApplication? {
        store.applications.first(where: { $0.id == applicationID })
    }

    var body: some View {
        Group {
            if let app = application {
                content(for: app)
            } else {
                ContentUnavailableView(
                    "Application Removed",
                    systemImage: "tray",
                    description: Text("This application is no longer in your tracker.")
                )
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            if let app = application {
                ToolbarItemGroup(placement: .topBarTrailing) {
                    Button("Edit") { showingEditSheet = true }
                    Menu {
                        if let next = app.stage.nextStage {
                            Button {
                                store.setStage(next, for: app.id)
                            } label: {
                                Label("Advance to \(next.title)", systemImage: "arrow.right.circle")
                            }
                        }
                        Divider()
                        ForEach(ApplicationStage.terminalStages) { terminal in
                            Button {
                                store.setStage(terminal, for: app.id)
                            } label: {
                                Label("Mark as \(terminal.title)", systemImage: terminal.symbolName)
                            }
                        }
                        Divider()
                        Button {
                            store.toggleArchive(for: app.id)
                        } label: {
                            Label(app.isArchived ? "Unarchive" : "Archive", systemImage: "archivebox")
                        }
                        Button(role: .destructive) {
                            showingDeleteConfirm = true
                        } label: {
                            Label("Delete", systemImage: "trash")
                        }
                    } label: {
                        Image(systemName: "ellipsis.circle")
                    }
                }
            }
        }
        .sheet(isPresented: $showingEditSheet) {
            if let app = application {
                ApplicationEditorSheet(existing: app) { updated in
                    store.update(updated)
                }
            }
        }
        .sheet(isPresented: $showingFollowUpSheet) {
            if let app = application {
                FollowUpComposerSheet(application: app)
            }
        }
        .confirmationDialog(
            "Delete this application?",
            isPresented: $showingDeleteConfirm,
            titleVisibility: .visible
        ) {
            Button("Delete", role: .destructive) {
                store.delete(id: applicationID)
                dismiss()
            }
        }
    }

    @ViewBuilder
    private func content(for app: JobApplication) -> some View {
        let risk = app.ghostingRisk(
            followUpThresholdDays: store.preferences.followUpThresholdDays,
            ghostedThresholdDays: store.preferences.ghostedThresholdDays
        )
        let days = app.daysSinceLastUpdate()

        List {
            // Identity header
            Section {
                VStack(alignment: .leading, spacing: 14) {
                    HStack(alignment: .top, spacing: 14) {
                        CompanyMonogram(initials: app.companyInitials, stage: app.stage, size: 48)
                        VStack(alignment: .leading, spacing: 4) {
                            Text(app.role)
                                .font(.title3.weight(.semibold))
                                .fixedSize(horizontal: false, vertical: true)
                            Text(app.company)
                                .font(.subheadline.weight(.medium))
                                .foregroundStyle(.secondary)
                            HStack(spacing: 6) {
                                PlatformTag(platform: app.platform)
                                Text("•")
                                    .font(.caption2)
                                    .foregroundStyle(.tertiary)
                                Text(app.employmentType.title)
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                                Text("•")
                                    .font(.caption2)
                                    .foregroundStyle(.tertiary)
                                Text(app.workMode.title)
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                            .padding(.top, 2)
                        }
                    }

                    if !app.location.isEmpty || !app.compensation.isEmpty {
                        Divider()
                        HStack(spacing: 16) {
                            if !app.location.isEmpty {
                                Label(app.location, systemImage: "mappin.and.ellipse")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                            if !app.compensation.isEmpty {
                                Label(app.compensation, systemImage: "banknote")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                        }
                    }

                    if let url = app.validURL {
                        Divider()
                        Button {
                            openURL(url)
                        } label: {
                            HStack {
                                Label("Open on \(app.platform.title)", systemImage: "arrow.up.right.square")
                                    .font(.subheadline.weight(.medium))
                                Spacer()
                                Text(url.host ?? "")
                                    .font(.caption)
                                    .foregroundStyle(.tertiary)
                                    .lineLimit(1)
                            }
                        }
                    }
                }
                .padding(.vertical, 4)
            }

            // Stage pipeline stepper
            Section {
                VStack(alignment: .leading, spacing: 12) {
                    HStack {
                        StageBadge(stage: app.stage)
                        RiskBadge(risk: risk, days: days)
                        Spacer()
                        Text(days == 0 ? "Updated today" : "\(days)d since update")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                            .monospacedDigit()
                    }

                    StagePipelineStepper(currentStage: app.stage) { selected in
                        store.setStage(selected, for: app.id)
                    }
                }
                .padding(.vertical, 4)
            } header: {
                Text("Pipeline Stage")
            }

            // Scheduled next step
            if let nextDate = app.nextStepDate {
                Section("Upcoming Schedule") {
                    HStack(spacing: 12) {
                        Image(systemName: "calendar")
                            .font(.title3)
                            .foregroundStyle(AppTheme.info)
                            .frame(width: 32, height: 32)
                            .background(AppTheme.info.opacity(0.12), in: RoundedRectangle(cornerRadius: 8, style: .continuous))
                        VStack(alignment: .leading, spacing: 2) {
                            Text(app.nextStepTitle.isEmpty ? "Scheduled Step" : app.nextStepTitle)
                                .font(.subheadline.weight(.medium))
                            Text(nextDate.formatted(date: .abbreviated, time: .shortened))
                                .font(.caption)
                                .foregroundStyle(.secondary)
                                .monospacedDigit()
                        }
                        Spacer()
                    }
                    .padding(.vertical, 2)

                    if let icsURL = DataPortability.writeTempICSFile(for: app) {
                        ShareLink(item: icsURL) {
                            Label("Export to Apple Calendar (.ics)", systemImage: "calendar.badge.plus")
                                .font(.subheadline.weight(.medium))
                        }
                    }
                }
            }

            // Recruiter contact & Follow-Up action
            Section("Recruiter & Follow-Up") {
                if !app.hrName.isEmpty {
                    LabeledContent("Contact", value: app.hrName)
                }
                if !app.hrEmail.isEmpty {
                    LabeledContent("Email", value: app.hrEmail)
                }
                if !app.hrPhone.isEmpty {
                    LabeledContent("WhatsApp", value: app.hrPhone)
                }
                Button {
                    showingFollowUpSheet = true
                } label: {
                    Label(
                        app.followUpCount == 0 ? "Compose Follow-Up (WhatsApp / Mail)" : "Send Follow-Up #\(app.followUpCount + 1)",
                        systemImage: "paperplane.fill"
                    )
                    .font(.subheadline.weight(.medium))
                }
            }

            // Notes
            if !app.notes.isEmpty {
                Section("Notes") {
                    Text(app.notes)
                        .font(.subheadline)
                        .foregroundStyle(.primary)
                        .padding(.vertical, 2)
                }
            }

            // Activity Timeline
            Section("Activity Timeline") {
                HStack(spacing: 8) {
                    TextField("Add quick note…", text: $newNoteText)
                        .font(.subheadline)
                    Button("Add") {
                        store.addNote(newNoteText, for: app.id)
                        newNoteText = ""
                    }
                    .font(.subheadline.weight(.medium))
                    .disabled(newNoteText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }

                ForEach(app.events) { event in
                    HStack(alignment: .top, spacing: 10) {
                        Circle()
                            .fill(AppTheme.accent.opacity(0.75))
                            .frame(width: 7, height: 7)
                            .padding(.top, 6)
                        VStack(alignment: .leading, spacing: 2) {
                            HStack {
                                Text(event.title)
                                    .font(.subheadline.weight(.medium))
                                Spacer()
                                Text(event.date.formatted(.dateTime.month(.abbreviated).day()))
                                    .font(.caption2)
                                    .foregroundStyle(.tertiary)
                                    .monospacedDigit()
                            }
                            if !event.detail.isEmpty {
                                Text(event.detail)
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                        }
                    }
                    .padding(.vertical, 2)
                }
            }
        }
        .listStyle(.insetGrouped)
    }
}

private struct StagePipelineStepper: View {
    let currentStage: ApplicationStage
    let onSelect: (ApplicationStage) -> Void

    var body: some View {
        let activeIdx = currentStage.pipelineIndex
        HStack(spacing: 4) {
            ForEach(Array(ApplicationStage.pipelineStages.enumerated()), id: \.element.id) { idx, stage in
                let isSelected = stage == currentStage
                let isReached = activeIdx.map { idx <= $0 } ?? false
                let tint = AppTheme.color(for: currentStage)

                Button {
                    withAnimation(.snappy(duration: 0.2)) {
                        onSelect(stage)
                    }
                } label: {
                    VStack(spacing: 6) {
                        Capsule()
                            .fill(isReached ? tint : Color(.tertiarySystemFill))
                            .frame(height: 5)
                        Text(stage.shortTitle)
                            .font(.caption2.weight(isSelected ? .semibold : .regular))
                            .foregroundStyle(isSelected ? tint : .secondary)
                            .lineLimit(1)
                            .minimumScaleFactor(0.8)
                    }
                    .frame(maxWidth: .infinity)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
        }
    }
}
