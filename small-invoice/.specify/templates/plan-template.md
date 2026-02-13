# Implementation Plan: [FEATURE]

**Branch**: `[###-feature-name]` | **Date**: [DATE] | **Spec**: [link]
**Input**: Feature specification from `/specs/[###-feature-name]/spec.md`

**Note**: This template is filled in by the `/speckit.plan` command. See `.specify/templates/commands/plan.md` for the execution workflow.

## Summary

[Extract from feature spec: primary requirement + technical approach from research]

## Technical Context

<!--
  ACTION REQUIRED: Replace the content in this section with the technical details
  for the project. The structure here is presented in advisory capacity to guide
  the iteration process.
-->

**Language/Version**: Swift 5.9+ (iOS project)
**Primary Dependencies**: SwiftUI, CoreData/SwiftData, Foundation
**Storage**: CoreData/SwiftData (local-only, no backend)
**Testing**: XCTest (unit + UI tests)
**Target Platform**: iOS 16+ (iPhone & iPad)
**Project Type**: Mobile (iOS native)
**Performance Goals**: 60fps UI, <2s app launch on iPhone SE
**Constraints**: Local storage only, no network calls, offline-first
**Scale/Scope**: [e.g., 20 screens, 5 core features, single-user app or NEEDS CLARIFICATION]

## Constitution Check

*GATE: Must pass before Phase 0 research. Re-check after Phase 1 design.*

Verify this feature aligns with Small Invoice iOS Constitution (v1.0.0):

- [ ] **Modular Architecture**: Design maintains layer separation (Presentation/Business/Data/Utilities)
- [ ] **Local-First Data Integrity**: CoreData/SwiftData usage plan with transaction safety
- [ ] **Privacy & Security**: No external network calls, data encryption strategy defined
- [ ] **iOS-Native UX**: Follows HIG, supports accessibility, dark mode, Dynamic Type
- [ ] **Pragmatic Testing**: Unit tests for logic, UI tests for critical flows planned

**Complexity Justification Required**: If design violates any principle above, document in Complexity Tracking table below.

## Project Structure

### Documentation (this feature)

```text
specs/[###-feature]/
├── plan.md              # This file (/speckit.plan command output)
├── research.md          # Phase 0 output (/speckit.plan command)
├── data-model.md        # Phase 1 output (/speckit.plan command)
├── quickstart.md        # Phase 1 output (/speckit.plan command)
├── contracts/           # Phase 1 output (/speckit.plan command)
└── tasks.md             # Phase 2 output (/speckit.tasks command - NOT created by /speckit.plan)
```

### Source Code (repository root)
<!--
  ACTION REQUIRED: Replace the placeholder tree below with the concrete layout
  for this feature. Expand the structure with real paths and module names.
-->

```text
SmallInvoice/                       # iOS project root
├── App/
│   ├── SmallInvoiceApp.swift       # App entry point
│   └── AppDelegate.swift           # App lifecycle (if needed)
├── Features/                       # Feature modules
│   ├── [FeatureName]/
│   │   ├── Views/                  # SwiftUI views
│   │   ├── ViewModels/             # Business logic
│   │   └── Models/                 # Feature-specific models
├── Core/                           # Shared infrastructure
│   ├── Data/                       # CoreData/SwiftData stack
│   │   ├── Models/                 # Data models
│   │   ├── Repositories/           # Data access
│   │   └── Migrations/             # Schema versions
│   ├── Services/                   # Business services
│   ├── Utils/                      # Helpers, extensions
│   └── Security/                   # Encryption, keychain
├── Resources/                      # Assets, localizations
│   ├── Assets.xcassets/
│   └── Localizable.strings
└── Tests/
    ├── UnitTests/                  # Business logic tests
    ├── IntegrationTests/           # Data layer tests
    └── UITests/                    # Critical flow tests
```

**Structure Decision**: [Document the selected structure and reference the real
directories captured above]

## Complexity Tracking

> **Fill ONLY if Constitution Check has violations that must be justified**

| Violation | Why Needed | Simpler Alternative Rejected Because |
|-----------|------------|-------------------------------------|
| [e.g., 4th project] | [current need] | [why 3 projects insufficient] |
| [e.g., Repository pattern] | [specific problem] | [why direct DB access insufficient] |
