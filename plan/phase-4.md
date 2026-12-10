# Phase 4 — Insights Charts, Visual QA & Release Readiness (`v0.4.0`)

Branch: `feat/phase-4-insights-polish`

## Micro-Phases & Commit Plan
- [x] **4.1 Insights & Conversion Analytics (`InsightsView.swift`)**: Pakai **Apple Swift Charts** bergaya Apple Health (Tracked / Response Rate / Offers overview, horizontal Pipeline Funnel `BarMark`, dan Portal Effectiveness breakdown).
- [x] **4.2 Settings & Anti-Ghosting Thresholds (`SettingsView.swift`)**: Pengaturan nama kandidat, bahasa template default (ID/EN), stepper threshold *Follow-Up Due* (default 7 hari) & *Likely Ghosted* (default 14 hari), Export CSV (`ShareLink`), Import CSV (`fileImporter`), reset demo data, dan bump `MARKETING_VERSION = 0.4.0`.
- [x] **4.3 Full E2E Visual QA & Tagging**: Verifikasi visual di **iPhone 17 (`iOS 26.4`) Simulator** (Pipeline, Follow-Up Radar, Insights, Settings), semua **7/7 XCTest pass**, lengkapi `README.md`, dan tag `v0.4.0`.

## Exit Gate `v0.4.0`
- [x] `xcodebuild build` & `xcodebuild test` **100% pass** (7/7 tests, 0 failures).
- [x] Semua tab & sheet terverifikasi bersih di iPhone 17 Simulator (nol AI slop).
- [x] Merge → `develop` → `main` + tag `v0.4.0` (lokal bersih, siap di-push ke GitHub oleh user).
