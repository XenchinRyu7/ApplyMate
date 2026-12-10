# Phase 4 — Insights Charts, Visual QA & Release Readiness (`v0.4.0`)

Branch: `feat/phase-4-insights-polish`

## Micro-Phases & Commit Plan
- [ ] **4.1 Insights & Conversion Analytics (`InsightsView.swift`)**: Pakai **Apple Swift Charts** bergaya Apple Health (Response Rate, Interview Conversion Funnel, Platform Effectiveness, Weekly Application Momentum, Average Response Time).
- [ ] **4.2 Settings & Anti-Ghosting Thresholds (`SettingsView.swift`)**: Pengaturan threshold hari *Follow-Up Due* (default 7 hari) & *Likely Ghosted* (default 14 hari), bahasa template default (ID/EN), ekspor/impor data, dan reset demo data.
- [ ] **4.3 Full E2E Visual QA & Screenshots**: Verifikasi semua tab di **iPhone 17 (`iOS 26.4`) Simulator** (Light & Dark Mode), simpan screenshot dokumentasi, lengkapi `README.md`, dan tag `v0.4.0`.

## Exit Gate `v0.4.0`
- `xcodebuild build` & `xcodebuild test` **100% pass**.
- Semua tab & sheet terverifikasi bersih di iPhone 17 Simulator.
- Merge → `develop` → `main` + tag `v0.4.0` (siap di-push ke GitHub oleh user).
