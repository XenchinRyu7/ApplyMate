import SwiftUI
import UIKit

struct FollowUpComposerSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.openURL) private var openURL
    @EnvironmentObject private var store: ApplicationStore

    let application: JobApplication

    @State private var language: FollowUpLanguage = .indonesian
    @State private var tone: FollowUpTone = .politeCheckIn
    @State private var subject: String = ""
    @State private var messageBody: String = ""
    @State private var copiedFeedback = false

    var body: some View {
        NavigationStack {
            Form {
                Section("Template") {
                    Picker("Language", selection: $language) {
                        ForEach(FollowUpLanguage.allCases) { lang in
                            Text(lang.title).tag(lang)
                        }
                    }
                    .pickerStyle(.segmented)

                    Picker("Tone", selection: $tone) {
                        ForEach(FollowUpTone.allCases) { t in
                            Text(t.title).tag(t)
                        }
                    }
                    .pickerStyle(.segmented)
                }

                Section("Message") {
                    TextField("Subject", text: $subject)
                        .font(.subheadline.weight(.medium))
                    TextEditor(text: $messageBody)
                        .font(.subheadline)
                        .frame(minHeight: 190)
                }

                Section("Send Via") {
                    Button {
                        if let url = FollowUpComposer.whatsAppURL(phone: application.hrPhone, message: messageBody) {
                            store.recordFollowUp(for: application.id, channel: "WhatsApp")
                            openURL(url)
                            dismiss()
                        }
                    } label: {
                        HStack {
                            Label("Open in WhatsApp", systemImage: "message.fill")
                                .foregroundStyle(AppTheme.success)
                            Spacer()
                            if !application.hrPhone.isEmpty {
                                Text(application.hrPhone)
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                        }
                    }

                    Button {
                        if let url = FollowUpComposer.mailURL(email: application.hrEmail, subject: subject, body: messageBody) {
                            store.recordFollowUp(for: application.id, channel: "Mail")
                            openURL(url)
                            dismiss()
                        }
                    } label: {
                        HStack {
                            Label("Open in Apple Mail", systemImage: "envelope.fill")
                                .foregroundStyle(AppTheme.info)
                            Spacer()
                            if !application.hrEmail.isEmpty {
                                Text(application.hrEmail)
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                                    .lineLimit(1)
                            }
                        }
                    }

                    Button {
                        UIPasteboard.general.string = messageBody
                        store.recordFollowUp(for: application.id, channel: "Clipboard")
                        copiedFeedback = true
                    } label: {
                        Label(
                            copiedFeedback ? "Copied & Logged Follow-Up" : "Copy Message & Mark Sent",
                            systemImage: copiedFeedback ? "checkmark.circle.fill" : "doc.on.doc"
                        )
                    }
                }
            }
            .navigationTitle("Follow-Up \(application.company)")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") { dismiss() }
                }
            }
            .onAppear {
                language = store.preferences.defaultFollowUpLanguage
                if application.stage == .interview {
                    tone = .postInterviewThankYou
                }
                regenerateDraft()
            }
            .onChange(of: language) { _, _ in regenerateDraft() }
            .onChange(of: tone) { _, _ in regenerateDraft() }
        }
    }

    private func regenerateDraft() {
        let draft = FollowUpComposer.compose(
            for: application,
            tone: tone,
            language: language,
            candidateName: store.preferences.candidateName
        )
        subject = draft.subject
        messageBody = draft.body
        copiedFeedback = false
    }
}
