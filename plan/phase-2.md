# Phase 2 — Crafted Apple-HIG Pipeline UI & Anti-Ghosting Radar (`v0.2.0`)

Branch: `feat/phase-2-pipeline-ui`

## Micro-Phases & Commit Plan
- [x] **2.1 Design System (`Theme.swift`)**: Token warna semantik Apple HIG (calm surfaces, single signature accent, hairline strokes, subtle status dots, tabular digits), bebas AI-slop + refactor Clean Architecture (`Domain` / `Data` / `Presentation` / `App`).
- [x] **2.2 Pipeline Tab (`ApplicationsView.swift`)**: Ringkasan fokus harian (*Active / Interviews / Follow-Up / Response*), section *Up Next*, filter status horizontal minimalis, `.searchable`, daftar lamaran yang bersih dengan indikator hari menunggu, swipe actions (advance stage / archive / delete), dan empty state elegan + `FollowUpQueueView` (Anti-Ghosting Radar).
- [x] **2.3 Application Detail & Stage Timeline (`ApplicationDetailView.swift`)**: Stepper interaktif lintas stage (`Saved → Applied → Test → Interview → Offer`), timeline riwayat aktivitas, catatan interview, dan tombol cepat buka link lowongan.
- [x] **2.4 Add / Edit Sheet (`ApplicationEditorSheet.swift`)**: Input cepat dengan Smart URL Paste (otomatis mendeteksi platform & isi field), jenis kerja (Internship / Full-Time / Contract), mode kerja (Remote / Hybrid / Onsite), jadwal interview, kontak HR, dan gaji/tunjangan opsional.

## Exit Gate `v0.2.0`
- [x] `xcodebuild build` + `xcodebuild test` lulus 100% (4/4 tests).
- [x] Screenshot iPhone 17 (`iOS 26.4`) Simulator diverifikasi visual (Apple HIG bersih, iOS 26 Tab Bar, nol AI slop).
- [x] Merge → `develop` → `main` + tag `v0.2.0`.
