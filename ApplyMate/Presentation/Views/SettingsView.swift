import SwiftUI
import UniformTypeIdentifiers

struct SettingsView: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var store: ApplicationStore

    @State private var showingImporter = false
    @State private var importFeedback: String?
    @State private var showingResetConfirm = false

    var body: some View {
        NavigationStack {
            Form {
                Section("Profile & Templates") {
                    TextField("Your Name", text: Binding(
                        get: { store.preferences.candidateName },
                        set: { val in store.updatePreferences { $0.candidateName = val } }
                    ))
                    Picker("Default Follow-Up Language", selection: Binding(
                        get: { store.preferences.defaultFollowUpLanguage },
                        set: { val in store.updatePreferences { $0.defaultFollowUpLanguage = val } }
                    )) {
                        ForEach(FollowUpLanguage.allCases) { lang in
                            Text(lang.title).tag(lang)
                        }
                    }
                }

                Section {
                    Stepper(
                        value: Binding(
                            get: { store.preferences.followUpThresholdDays },
                            set: { val in
                                store.updatePreferences {
                                    $0.followUpThresholdDays = val
                                    if $0.ghostedThresholdDays <= val {
                                        $0.ghostedThresholdDays = val + 3
                                    }
                                }
                            }
                        ),
                        in: 2...21
                    ) {
                        LabeledContent("Follow-Up Due", value: "\(store.preferences.followUpThresholdDays) days")
                    }

                    Stepper(
                        value: Binding(
                            get: { store.preferences.ghostedThresholdDays },
                            set: { val in store.updatePreferences { $0.ghostedThresholdDays = val } }
                        ),
                        in: (store.preferences.followUpThresholdDays + 1)...45
                    ) {
                        LabeledContent("Likely Ghosted", value: "\(store.preferences.ghostedThresholdDays) days")
                    }
                } header: {
                    Text("Anti-Ghosting Radar")
                } footer: {
                    Text("Controls when silent applications surface in your Follow-Up queue.")
                }

                Section("Data & Portability") {
                    if let csvURL = DataPortability.writeTempCSVFile(applications: store.applications) {
                        ShareLink(item: csvURL) {
                            Label("Export CSV (Notion / Sheets)", systemImage: "square.and.arrow.up")
                        }
                    }

                    Button {
                        showingImporter = true
                    } label: {
                        Label("Import CSV File", systemImage: "square.and.arrow.down")
                    }

                    if let feedback = importFeedback {
                        Text(feedback)
                            .font(.caption)
                            .foregroundStyle(AppTheme.accent)
                    }
                }

                Section("Demo Data") {
                    Button(role: .destructive) {
                        showingResetConfirm = true
                    } label: {
                        Label("Reset to Sample Applications", systemImage: "arrow.counterclockwise")
                    }
                }

                Section {
                    LabeledContent("Version", value: "0.4.0")
                    LabeledContent("Architecture", value: "Clean Architecture • SwiftUI")
                }
            }
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                        .fontWeight(.semibold)
                }
            }
            .fileImporter(
                isPresented: $showingImporter,
                allowedContentTypes: [.commaSeparatedText, .plainText],
                allowsMultipleSelection: false
            ) { result in
                handleCSVImport(result)
            }
            .confirmationDialog(
                "Reset applications to demo dataset?",
                isPresented: $showingResetConfirm,
                titleVisibility: .visible
            ) {
                Button("Reset", role: .destructive) {
                    store.resetToDemoData()
                }
            }
        }
    }

    private func handleCSVImport(_ result: Result<[URL], Error>) {
        guard case .success(let urls) = result, let url = urls.first else {
            importFeedback = "Could not open file."
            return
        }
        let secured = url.startAccessingSecurityScopedResource()
        defer { if secured { url.stopAccessingSecurityScopedResource() } }
        guard let text = try? String(contentsOf: url, encoding: .utf8) else {
            importFeedback = "Unable to read UTF-8 CSV."
            return
        }
        let items = DataPortability.importCSV(text)
        guard !items.isEmpty else {
            importFeedback = "No valid rows found in CSV."
            return
        }
        for item in items.reversed() {
            store.add(item)
        }
        importFeedback = "Imported \(items.count) \(items.count == 1 ? "application" : "applications")."
    }
}
