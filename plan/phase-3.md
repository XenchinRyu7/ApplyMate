# Phase 3 — Multi-App Connectors & Follow-Up Hub (`v0.3.0`)

Branch: `feat/phase-3-smart-connectors`

## Micro-Phases & Commit Plan
- [ ] **3.1 Live URL Metadata Fetcher (`JobMetadataFetcher.swift`)**: Fetch judul halaman & OpenGraph (`og:title`, `og:site_name`, `<title>`) via `URLSession` untuk auto-fill posisi & perusahaan saat paste link LinkedIn/Glints/JobStreet/Kalibrr/Dealls/Greenhouse/Lever, plus Clipboard Smart Banner.
- [ ] **3.2 Follow-Up Composer & Deep-Links (`FollowUpComposerView.swift`)**: Template pesan follow-up profesional (Bahasa Indonesia & English, 3 nada: *Polite Check-In*, *Post-Interview Thank You*, *Final Status Inquiry*), copy 1-tap, buka langsung ke **WhatsApp (`whatsapp://send`)** atau **Apple Mail (`mailto:`)**.
- [ ] **3.3 Calendar & Data Portability (`CalendarExporter.swift`, `DataPortability.swift`)**: Ekspor jadwal interview/test ke **Apple Calendar (`.ics` / `EventKit`)**, serta **CSV & JSON Export/Import** via `ShareLink` & document picker (kompatibel Notion/Google Sheets/Excel).

## Exit Gate `v0.3.0`
- Unit tests untuk HTML/OpenGraph metadata parser, WhatsApp/Mail URL builder, dan CSV/JSON round-trip 100% pass.
- Merge → `develop` → `main` + tag `v0.3.0`.
