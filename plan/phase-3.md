# Phase 3 — Multi-App Connectors & Follow-Up Hub (`v0.3.0`)

Branch: `feat/phase-3-smart-connectors`

## Micro-Phases & Commit Plan
- [x] **3.1 Live URL Metadata Fetcher (`JobMetadataFetcher.swift`)**: Fetch judul halaman & OpenGraph (`og:title`, `og:site_name`, `<title>`) via `URLSession` untuk auto-fill posisi & perusahaan saat paste link LinkedIn/Glints/JobStreet/Kalibrr/Dealls/Greenhouse/Lever, plus Clipboard Smart Banner di `ApplicationsView`.
- [x] **3.2 Follow-Up Composer & Deep-Links (`FollowUpComposer.swift`, `FollowUpComposerSheet.swift`)**: Template pesan follow-up profesional (Bahasa Indonesia & English, 3 nada: *Check-In*, *Thank You*, *Final Check*), copy 1-tap, buka langsung ke **WhatsApp (`wa.me`)** atau **Apple Mail (`mailto:`)**, plus auto-log ke timeline.
- [x] **3.3 Calendar & Data Portability (`DataPortability.swift`)**: Ekspor jadwal interview/test ke **Apple Calendar (`.ics` RFC 5545 + 30m reminder)** via `ShareLink`, serta **CSV Export/Import** (kompatibel Notion/Google Sheets/Excel).

## Exit Gate `v0.3.0`
- [x] Unit tests untuk HTML/OpenGraph metadata parser, WhatsApp/Mail URL builder, dan Calendar `.ics` + CSV round-trip 100% pass (7/7 tests).
- [x] Merge → `develop` → `main` + tag `v0.3.0`.
