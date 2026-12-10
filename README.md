# ApplyMate

Native iOS job & internship application tracker built with **SwiftUI**, featuring an **Anti-Ghosting Radar** and multi-platform connectors for Indonesian & global job portals.

## Features
- **Clean Apple-HIG Pipeline**: Track applications across `Saved → Applied → Assessment → Interview → Offer` with swipe actions, search, and stage timelines.
- **Anti-Ghosting Radar**: Automatically highlights applications awaiting a reply past your follow-up window (default 7 days) or likely ghosted (14 days).
- **Multi-App Connectors**:
  - Smart URL detection & OpenGraph metadata pre-fill for **LinkedIn, Glints, JobStreet, Kalibrr, Dealls, Indeed, Wellfound, Greenhouse, Lever, and Workday**.
  - One-tap follow-up composer (Bahasa Indonesia & English) opening directly into **WhatsApp** or **Apple Mail**.
  - Interview/assessment `.ics` / Calendar export and **CSV / JSON** import & export (Notion / Google Sheets compatible).
- **Insights (Swift Charts)**: Response rate, stage funnel, platform breakdown, and weekly momentum.

## Requirements
- Xcode 26+ (iOS 18+ / iOS 26 SDK)
- Swift 5.9+

## Project Structure & Workflow
- Engineering rules & Git workflow: [plan/RULES.md](plan/RULES.md)
- Phased roadmap: [plan/plan.md](plan/plan.md)
