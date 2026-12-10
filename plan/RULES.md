# ApplyMate — Engineering Rules & Git Workflow

Aturan wajib untuk pengembangan **ApplyMate** (native iOS SwiftUI app) agar repo tetap rapi, terukur, dan siap rilis production.

---

## 1. Branching Strategy (Git Flow Ringkas)
- `main`: Branch production — **selalu hijau**, hanya menerima merge dari `develop` atau `release/*`, dan setiap rilis diberi **annotated SemVer tag** (`v0.1.0`, `v0.2.0`, …, `v1.0.0`).
- `develop`: Branch integrasi fitur aktif.
- `feat/<phase-or-feature>`: Branch kerja per phase / fitur (contoh: `feat/phase-1-core-models`, `feat/phase-2-pipeline-ui`).
- `fix/<bug-name>`: Branch perbaikan bug spesifik.
- **Dilarang** commit fitur langsung ke `main`.

## 2. Atomic Micro-Commits (Conventional Commits)
- Setiap **1 fitur/komponen logis = 1 commit terpisah** — dilarang menumpuk banyak fitur dalam 1 commit raksasa.
- Format: `<type>(<scope>): <ringkasan singkat>`
  - `feat(models): ...`
  - `feat(parser): ...`
  - `feat(ui): ...`
  - `feat(connectors): ...`
  - `feat(insights): ...`
  - `test(models): ...`
  - `fix(ui): ...`
  - `docs(plan): ...`
  - `chore(xcode): ...`

## 3. Build & Test Gate (No Red Commits)
- Setiap commit kode Swift **wajib lulus** build Xcode (`xcodebuild build` untuk target `iOS Simulator`) tanpa error.
- Setiap commit logic/parser/store **wajib lulus** unit test (`XCTest` / `xcodebuild test` atau `swift test`).
- Perubahan UI wajib diverifikasi visual di **iPhone 17 (`iOS 26.4`) Simulator** lewat screenshot sebelum merge phase.

## 4. Clean Architecture & UI Craftsmanship Standard (Zero AI-Slop Policy)
- **Clean Architecture Wajib (`Domain` / `Data` / `Presentation` / `App`)**:
  - `ApplyMate/Domain/` (`Entities/`, `Repositories/`, `UseCases/`): Murni Foundation, **tanpa** import SwiftUI/UIKit/persistence detail.
  - `ApplyMate/Data/` (`Repositories/`, `Connectors/`): Implementasi protocol Domain (`JSONApplicationRepository`, network fetcher, exporters).
  - `ApplyMate/Presentation/` (`Theme/`, `ViewModels/`, `Views/`): ViewModel menerima dependency via protocol DI; View hanya render state.
  - `ApplyMate/App/`: Composition Root (`AppContainer`, `ApplyMateApp`).
- Ikuti **Apple Human Interface Guidelines (HIG)** secara ketat (gaya tenang ala Things 3 / Linear / Apple Reminders).
- **Dilarang:** gradient neon ungu/biru generik sebagai background kartu, dekorasi emoji berlebihan, badge warna-warni berdesakan, atau layout generik ala template web.
- **Wajib:**
  - Tipografi semantik sistem (`SF Pro`) + `.monospacedDigit()` untuk angka tanggal/hari/statistik.
  - Warna terkendali: 1 aksen utama (*Deep Indigo/Slate*) + indikator titik status semantik yang halus.
  - Interaksi native iOS: swipe actions, `.searchable`, native `.sheet` dengan detents, Dynamic Type, dan dukungan penuh Light & Dark Mode.

## 5. Versioning & Release Discipline
- Gunakan Semantic Versioning (`MAJOR.MINOR.PATCH`):
  - `v0.1.0`: Phase 1 (Core Models + Smart URL Parser + Persistence + Unit Tests)
  - `v0.2.0`: Phase 2 (Apple-HIG Pipeline UI + Anti-Ghosting Radar + Add/Edit + Detail)
  - `v0.3.0`: Phase 3 (Multi-App Connectors: Metadata Fetcher, Calendar, WhatsApp/Mail Follow-Up, CSV/JSON Import-Export)
  - `v0.4.0`: Phase 4 (Swift Charts Insights + Visual Polish + E2E QA)
  - `v1.0.0`: Production Release Candidate (siap TestFlight / App Store)
- Push ke remote GitHub **hanya setelah user mereview & menyetujui**.
