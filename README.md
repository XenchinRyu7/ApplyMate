# ApplyMate

Native iOS job & internship application tracker built with **SwiftUI** and **Clean Architecture**, featuring an **Anti-Ghosting Radar** and multi-platform connectors for Indonesian & global job portals.

## Screenshots (iPhone 17 — iOS 26.4)

<p align="center">
  <img src="docs/screenshots/pipeline.png" alt="ApplyMate Pipeline" width="280" />
  &nbsp;&nbsp;&nbsp;
  <img src="docs/screenshots/followup-radar.png" alt="ApplyMate Anti-Ghosting Radar" width="280" />
</p>

## Features
- **Apple-HIG Pipeline UI**: Track applications across `Saved → Applied → Assessment → Interview → Offer` with swipe actions, live search, status filters, interactive stage stepper, and activity timelines.
- **Anti-Ghosting Radar**: Automatically surfaces applications awaiting a reply past your configurable follow-up window (default 7 days) or likely ghosted threshold (14 days).
- **Multi-App Connectors**:
  - **Smart URL Parser & Live OpenGraph Metadata Fetcher** for **LinkedIn, Glints, JobStreet, Kalibrr, Dealls, Indeed, Wellfound, Greenhouse, Lever, and Workday** + **Clipboard Smart Banner**.
  - **Follow-Up Composer** (Bahasa Indonesia & English, 3 tones) opening directly into **WhatsApp (`wa.me`)** or **Apple Mail (`mailto:`)** with automatic timeline logging.
  - **Apple Calendar (`.ics` RFC 5545)** interview/test export with 30-minute reminder.
  - **CSV Export & Import** compatible with Notion, Google Sheets, and Excel.
- **Insights (Apple Swift Charts)**: Response rate, pipeline conversion funnel, and portal effectiveness breakdown.

## Architecture (Clean Architecture)
```text
ApplyMate/
├── App/                        # Composition Root (ApplyMateApp, AppContainer)
├── Domain/
│   ├── Entities/               # Pure Foundation models (JobApplication, Stage, Platform, Risk)
│   ├── Repositories/           # Protocol boundaries (ApplicationRepositoryProtocol)
│   └── UseCases/               # Pure business logic (JobURLParser, AntiGhostingEvaluator, FollowUpComposer)
├── Data/
│   ├── Repositories/           # JSONApplicationRepository (atomic persistence)
│   └── Connectors/             # JobMetadataFetcher (OpenGraph), DataPortability (.ics & CSV)
└── Presentation/
    ├── Theme/                  # Apple-HIG semantic design tokens & shared components
    ├── ViewModels/             # ApplicationStore (protocol DI)
    └── Views/                  # Pipeline, Follow-Up Radar, Detail, Editor, Insights, Settings
```

## Versioning & Git Workflow
- Branching: `main` (tagged releases), `develop` (integration), `feat/*` (per phase)
- Releases: `v0.1.0` (Core & Tests) → `v0.2.0` (Pipeline UI & Clean Architecture) → `v0.3.0` (Multi-App Connectors) → `v0.4.0` (Swift Charts Insights & Settings) → `v0.4.1` (README Showcase)
- Engineering rules & phased plans: [plan/RULES.md](plan/RULES.md) & [plan/plan.md](plan/plan.md)

## Requirements
- Xcode 26+ (iOS 18+ / iOS 26 SDK)
- Swift 5.9+
