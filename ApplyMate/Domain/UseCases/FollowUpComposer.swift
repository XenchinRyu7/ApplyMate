import Foundation

enum FollowUpTone: String, CaseIterable, Identifiable {
    case politeCheckIn
    case postInterviewThankYou
    case finalStatusCheck

    var id: String { rawValue }

    var title: String {
        switch self {
        case .politeCheckIn: return "Check-In"
        case .postInterviewThankYou: return "Thank You"
        case .finalStatusCheck: return "Final Check"
        }
    }
}

struct FollowUpDraft: Equatable {
    var subject: String
    var body: String
}

enum FollowUpComposer {
    static func compose(
        for app: JobApplication,
        tone: FollowUpTone,
        language: FollowUpLanguage,
        candidateName: String
    ) -> FollowUpDraft {
        let sender = candidateName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            ? "Saya"
            : candidateName.trimmingCharacters(in: .whitespacesAndNewlines)
        let hr = app.hrName.trimmingCharacters(in: .whitespacesAndNewlines)
        let role = app.role
        let company = app.company

        switch language {
        case .indonesian:
            let greeting = hr.isEmpty ? "Halo Tim Rekrutmen \(company)," : "Halo Kak \(hr),"
            switch tone {
            case .politeCheckIn:
                return FollowUpDraft(
                    subject: "Follow-Up Lamaran \(role) — \(sender)",
                    body: """
                    \(greeting)

                    Semoga dalam keadaan sehat. Saya \(sender), ingin menanyakan perkembangan lamaran saya untuk posisi \(role) di \(company) yang saya kirim melalui \(app.platform.title).

                    Saya masih sangat antusias untuk bergabung dan siap melengkapi informasi tambahan atau mengikuti tahap selanjutnya jika diperlukan.

                    Terima kasih banyak atas waktu dan kesempatannya.

                    Salam hangat,
                    \(sender)
                    """
                )
            case .postInterviewThankYou:
                return FollowUpDraft(
                    subject: "Terima Kasih — Interview \(role) (\(sender))",
                    body: """
                    \(greeting)

                    Terima kasih banyak atas waktu dan diskusi menariknya pada sesi interview untuk posisi \(role) di \(company).

                    Diskusi tadi membuat saya semakin yakin dan bersemangat untuk bisa berkontribusi bersama tim. Jika ada hal tambahan yang perlu saya siapkan untuk tahap berikutnya, silakan kabari saya.

                    Salam hangat,
                    \(sender)
                    """
                )
            case .finalStatusCheck:
                return FollowUpDraft(
                    subject: "Konfirmasi Status Lamaran \(role) — \(sender)",
                    body: """
                    \(greeting)

                    Izin follow-up terakhir terkait status proses rekrutmen untuk posisi \(role) di \(company). Apabila posisi tersebut sudah terisi atau masih dalam pertimbangan, saya sangat menghargai kabar singkatnya.

                    Terima kasih atas perhatiannya dan semoga sukses selalu untuk tim \(company).

                    Salam hangat,
                    \(sender)
                    """
                )
            }

        case .english:
            let greeting = hr.isEmpty ? "Hi \(company) Recruiting Team," : "Hi \(hr),"
            switch tone {
            case .politeCheckIn:
                return FollowUpDraft(
                    subject: "Follow-up: \(role) Application — \(sender)",
                    body: """
                    \(greeting)

                    Hope you're doing well. I'm writing to briefly check in on the status of my application for the \(role) position at \(company) submitted via \(app.platform.title).

                    I remain very interested in the role and would be happy to share any additional details or proceed with the next steps.

                    Thank you for your time and consideration.

                    Best regards,
                    \(sender)
                    """
                )
            case .postInterviewThankYou:
                return FollowUpDraft(
                    subject: "Thank you — \(role) Interview (\(sender))",
                    body: """
                    \(greeting)

                    Thank you for taking the time to speak with me regarding the \(role) role at \(company). I really enjoyed learning more about the team and the engineering challenges ahead.

                    Please let me know if there is any additional information I can provide as you move forward.

                    Best regards,
                    \(sender)
                    """
                )
            case .finalStatusCheck:
                return FollowUpDraft(
                    subject: "Checking in: \(role) at \(company) — \(sender)",
                    body: """
                    \(greeting)

                    I wanted to send one final check-in regarding my application for the \(role) role at \(company). Even a brief update on whether the position is still open would be greatly appreciated.

                    Thank you again for your time and consideration.

                    Best regards,
                    \(sender)
                    """
                )
            }
        }
    }

    static func normalizePhoneForWhatsApp(_ rawPhone: String) -> String {
        var digits = rawPhone.filter(\.isNumber)
        if digits.hasPrefix("0") {
            digits = "62" + digits.dropFirst()
        }
        return digits
    }

    static func whatsAppURL(phone: String, message: String) -> URL? {
        let normalized = normalizePhoneForWhatsApp(phone)
        var components = URLComponents()
        components.scheme = "https"
        components.host = "wa.me"
        components.path = normalized.isEmpty ? "/" : "/\(normalized)"
        components.queryItems = [URLQueryItem(name: "text", value: message)]
        return components.url
    }

    static func mailURL(email: String, subject: String, body: String) -> URL? {
        let trimmedEmail = email.trimmingCharacters(in: .whitespacesAndNewlines)
        var components = URLComponents()
        components.scheme = "mailto"
        components.path = trimmedEmail
        components.queryItems = [
            URLQueryItem(name: "subject", value: subject),
            URLQueryItem(name: "body", value: body)
        ]
        return components.url
    }
}
