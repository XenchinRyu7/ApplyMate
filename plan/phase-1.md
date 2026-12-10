# Phase 1 — Core Foundation, Models, Smart URL Parser & Tests (`v0.1.0`)

Branch: `feat/phase-1-core-models`

## Micro-Phases & Commit Plan
- [x] **1.1 Xcode Project Scaffold**: Buat `ApplyMate.xcodeproj` (target iOS 18+, SwiftUI, `ApplyMateTests` unit test target, shared scheme, Assets.xcassets) + `scripts/macos-build.sh` untuk build & test otomatis lewat Xcode di macOS.
- [x] **1.2 Domain Models & Anti-Ghosting Engine**: `JobApplication`, `ApplicationStage`, `JobPlatform`, `ApplicationEvent`, `FollowUpRule`, kalkulasi `daysSinceLastUpdate`, `ghostingRisk` (`healthy`, `followUpDue`, `likelyGhosted`), dan `ApplicationStore` dengan JSON persistence lokal (atomic write) + sample seed data realistis.
- [x] **1.3 Smart Job URL Parser**: `JobURLParser` untuk mendeteksi otomatis 10+ platform (`LinkedIn`, `Glints`, `JobStreet`, `Kalibrr`, `Dealls`, `Indeed`, `Wellfound`, `Greenhouse`, `Lever`, `Workday`, `Company Career`), menormalisasi URL, dan mengekstrak slug posisi/perusahaan fallback saat offline.
- [x] **1.4 Unit Tests (`ApplyMateTests`)**: Uji semua parser platform, perhitungan hari & status anti-ghosting, transisi stage, dan round-trip persistence (4/4 pass).

## Exit Gate `v0.1.0`
- [x] `xcodebuild build` & `xcodebuild test` di iPhone 17 Simulator **100% pass** (4/4 tests, 0 failures).
- [x] Merge `feat/phase-1-core-models` → `develop` → `main` + tag `v0.1.0`.
