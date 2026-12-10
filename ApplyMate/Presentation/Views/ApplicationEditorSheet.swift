import SwiftUI
import UIKit

struct ApplicationEditorSheet: View {
    @Environment(\.dismiss) private var dismiss

    let existing: JobApplication?
    var initialURL: String = ""
    let onSave: (JobApplication) -> Void

    @State private var jobURL: String = ""
    @State private var platform: JobPlatform = .linkedin
    @State private var company: String = ""
    @State private var role: String = ""
    @State private var stage: ApplicationStage = .applied
    @State private var employmentType: EmploymentType = .internship
    @State private var workMode: WorkMode = .hybrid
    @State private var location: String = ""
    @State private var compensation: String = ""
    @State private var hasNextStep: Bool = false
    @State private var nextStepTitle: String = ""
    @State private var nextStepDate: Date = Calendar.current.date(byAdding: .day, value: 2, to: Date()) ?? Date()
    @State private var hrName: String = ""
    @State private var hrEmail: String = ""
    @State private var hrPhone: String = ""
    @State private var notes: String = ""
    @State private var urlHintMessage: String?
    @State private var isFetchingMetadata: Bool = false

    private var canSave: Bool {
        !company.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty &&
        !role.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    HStack(spacing: 10) {
                        TextField("Paste job link (LinkedIn, Glints, Dealls…)", text: $jobURL)
                            .keyboardType(.URL)
                            .textInputAutocapitalization(.never)
                            .autocorrectionDisabled()
                            .onChange(of: jobURL) { _, newValue in
                                applyParsedLink(newValue)
                            }

                        Button {
                            if let pasted = UIPasteboard.general.string, !pasted.isEmpty {
                                jobURL = pasted
                                applyParsedLink(pasted)
                            }
                        } label: {
                            Image(systemName: "doc.on.clipboard")
                                .font(.subheadline.weight(.medium))
                        }
                        .buttonStyle(.borderless)
                        .accessibilityLabel("Paste URL")

                        if JobURLParser.parse(jobURL) != nil {
                            Button {
                                Task { await fetchLiveMetadata() }
                            } label: {
                                if isFetchingMetadata {
                                    ProgressView()
                                        .controlSize(.small)
                                } else {
                                    Text("Fetch")
                                        .font(.caption.weight(.semibold))
                                }
                            }
                            .buttonStyle(.bordered)
                            .controlSize(.small)
                            .disabled(isFetchingMetadata)
                        }
                    }

                    if let hint = urlHintMessage {
                        Label(hint, systemImage: "sparkles")
                            .font(.caption)
                            .foregroundStyle(AppTheme.accent)
                    }

                    Picker("Source", selection: $platform) {
                        ForEach(JobPlatform.allCases) { p in
                            Text(p.title).tag(p)
                        }
                    }
                } header: {
                    Text("Job Link & Portal")
                } footer: {
                    Text("Supports LinkedIn, Glints, JobStreet, Kalibrr, Dealls, Indeed, Wellfound, Greenhouse, Lever & Workday.")
                }

                Section("Role Details") {
                    TextField("Company", text: $company)
                    TextField("Role / Position", text: $role)
                    Picker("Stage", selection: $stage) {
                        ForEach(ApplicationStage.allCases) { s in
                            Text(s.title).tag(s)
                        }
                    }
                    Picker("Type", selection: $employmentType) {
                        ForEach(EmploymentType.allCases) { t in
                            Text(t.title).tag(t)
                        }
                    }
                    Picker("Work Mode", selection: $workMode) {
                        ForEach(WorkMode.allCases) { m in
                            Text(m.title).tag(m)
                        }
                    }
                    TextField("Location (e.g. Jakarta / Remote)", text: $location)
                    TextField("Compensation (optional)", text: $compensation)
                }

                Section("Next Step / Schedule") {
                    Toggle("Schedule interview or test", isOn: $hasNextStep)
                    if hasNextStep {
                        TextField("Title (e.g. Technical Interview)", text: $nextStepTitle)
                        DatePicker("Date & Time", selection: $nextStepDate, displayedComponents: [.date, .hourAndMinute])
                    }
                }

                Section("Recruiter / HR Contact") {
                    TextField("Name (optional)", text: $hrName)
                    TextField("Email (optional)", text: $hrEmail)
                        .keyboardType(.emailAddress)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                    TextField("WhatsApp / Phone (e.g. +62812…)", text: $hrPhone)
                        .keyboardType(.phonePad)
                }

                Section("Notes") {
                    TextEditor(text: $notes)
                        .frame(minHeight: 84)
                }
            }
            .navigationTitle(existing == nil ? "New Application" : "Edit Application")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") { saveAndDismiss() }
                        .fontWeight(.semibold)
                        .disabled(!canSave)
                }
            }
            .onAppear {
                loadInitialState()
            }
        }
    }

    private func loadInitialState() {
        if let app = existing {
            jobURL = app.jobURL
            platform = app.platform
            company = app.company
            role = app.role
            stage = app.stage
            employmentType = app.employmentType
            workMode = app.workMode
            location = app.location
            compensation = app.compensation
            hasNextStep = app.nextStepDate != nil
            nextStepTitle = app.nextStepTitle
            nextStepDate = app.nextStepDate ?? nextStepDate
            hrName = app.hrName
            hrEmail = app.hrEmail
            hrPhone = app.hrPhone
            notes = app.notes
        } else if !initialURL.isEmpty {
            jobURL = initialURL
            applyParsedLink(initialURL)
        }
    }

    private func applyParsedLink(_ raw: String) {
        guard let parsed = JobURLParser.parse(raw) else {
            urlHintMessage = nil
            return
        }
        platform = parsed.platform
        var filled: [String] = [parsed.platform.title]
        if company.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty,
           let suggestedCompany = parsed.suggestedCompany {
            company = suggestedCompany
            filled.append(suggestedCompany)
        }
        if role.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty,
           let suggestedRole = parsed.suggestedRole {
            role = suggestedRole
            filled.append(suggestedRole)
        }
        urlHintMessage = "Detected: \(filled.joined(separator: " • "))"
    }

    private func fetchLiveMetadata() async {
        guard let parsed = JobURLParser.parse(jobURL),
              let url = URL(string: parsed.normalizedURL) else { return }
        isFetchingMetadata = true
        defer { isFetchingMetadata = false }
        if let meta = await JobMetadataFetcher.fetch(url: url) {
            if let fetchedRole = meta.suggestedRole, !fetchedRole.isEmpty {
                role = fetchedRole
            }
            if let fetchedCompany = meta.suggestedCompany, !fetchedCompany.isEmpty {
                company = fetchedCompany
            }
            urlHintMessage = "Fetched from \(parsed.platform.title)"
        } else {
            urlHintMessage = "Could not fetch page title — filled from URL"
        }
    }

    private func saveAndDismiss() {
        let now = Date()
        let cleanedURL = JobURLParser.parse(jobURL)?.normalizedURL
            ?? jobURL.trimmingCharacters(in: .whitespacesAndNewlines)

        var item = existing ?? JobApplication(
            company: company.trimmingCharacters(in: .whitespacesAndNewlines),
            role: role.trimmingCharacters(in: .whitespacesAndNewlines)
        )
        item.company = company.trimmingCharacters(in: .whitespacesAndNewlines)
        item.role = role.trimmingCharacters(in: .whitespacesAndNewlines)
        item.platform = platform
        item.jobURL = cleanedURL
        item.stage = stage
        item.employmentType = employmentType
        item.workMode = workMode
        item.location = location.trimmingCharacters(in: .whitespacesAndNewlines)
        item.compensation = compensation.trimmingCharacters(in: .whitespacesAndNewlines)
        item.hrName = hrName.trimmingCharacters(in: .whitespacesAndNewlines)
        item.hrEmail = hrEmail.trimmingCharacters(in: .whitespacesAndNewlines)
        item.hrPhone = hrPhone.trimmingCharacters(in: .whitespacesAndNewlines)
        item.nextStepTitle = hasNextStep ? nextStepTitle.trimmingCharacters(in: .whitespacesAndNewlines) : ""
        item.nextStepDate = hasNextStep ? nextStepDate : nil
        item.notes = notes.trimmingCharacters(in: .whitespacesAndNewlines)
        if existing == nil {
            item.createdAt = now
            item.appliedAt = (stage == .saved) ? nil : now
            item.lastUpdatedAt = now
        }
        onSave(item)
        dismiss()
    }
}
