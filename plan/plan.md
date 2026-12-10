# ApplyMate — Master Product & Engineering Roadmap

**ApplyMate** adalah aplikasi iOS native (SwiftUI, iOS 18+ / 26+) untuk pelacakan lamaran kerja & magang dengan **Anti-Ghosting Radar** serta konektor multi-platform (LinkedIn, Glints, JobStreet, Kalibrr, Dealls, Indeed, Wellfound, Greenhouse, Lever, WhatsApp, Apple Mail, Apple Calendar, dan CSV/JSON).

> **Aturan Kerja**: Lihat [RULES.md](RULES.md) untuk branching, micro-commit, test gate, standar UI non-AI-slop, dan SemVer tagging.

---

## Dashboard Progress

| Phase | Fokus | Target Version | Status | Detail |
|---|---|---|---|---|
| **Phase 0** | Repo init, rules, branching (`main`/`develop`), roadmap | — | ✅ Done | [plan.md](plan.md) |
| **Phase 1** | Xcode project scaffold, domain models, Smart URL/Platform Parser, persistence & unit tests | `v0.1.0` | ✅ Done | [phase-1.md](phase-1.md) |
| **Phase 2** | Apple-HIG Pipeline UI, Anti-Ghosting Radar, Add/Edit Sheet, Detail Timeline | `v0.2.0` | 🔄 In Progress | [phase-2.md](phase-2.md) |
| **Phase 3** | Multi-App Connectors (URL metadata fetch, WhatsApp/Mail follow-up, Calendar/EventKit, CSV/JSON import/export) | `v0.3.0` | ⏳ Pending | [phase-3.md](phase-3.md) |
| **Phase 4** | Swift Charts Insights, Visual QA di iPhone 17 Simulator, Dark/Light audit & Release Polish | `v0.4.0` | ⏳ Pending | [phase-4.md](phase-4.md) |

---

## Arsitektur Konektor Multi-App (100% App Store Compliant)

1. **Inbound (Tarik lowongan dari banyak job portal):**
   - **Smart URL Detector & Metadata Fetcher**: Paste atau Share link dari **LinkedIn, Glints, JobStreet, Kalibrr, Dealls, Indeed, Wellfound, Greenhouse, Lever, Workday** → deteksi otomatis platform, ekstrak judul posisi & perusahaan dari OpenGraph/HTML metadata via `URLSession`, lalu pre-fill form secara instan.
   - **Clipboard Smart Detect**: Banner halus saat user menyalin URL lowongan sebelum membuka ApplyMate (*"Job link detected from Glints — Add?"*).
   - **CSV / JSON Import**: Impor tracker lama dari Notion / Google Sheets / Excel.
2. **Outbound (Aksi langsung ke aplikasi lain di iPhone):**
   - **WhatsApp (`whatsapp://send`) & Apple Mail (`mailto:`)**: Generator pesan follow-up profesional (ID/EN) yang langsung terbuka di WhatsApp atau Mail ke HR/Recruiter.
   - **Apple Calendar (`EventKit` / `.ics`)**: Tambah jadwal interview/psikotes langsung ke kalender iOS dengan pengingat.
   - **Original Job Link**: Buka kembali lowongan asli di Safari / app LinkedIn / Glints dengan 1 tap.
   - **CSV / JSON Share Export**: Ekspor seluruh data lamaran lewat iOS Share Sheet.
