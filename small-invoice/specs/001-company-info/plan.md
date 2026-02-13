# Implementation Plan: Invoice Management System

**Branch**: `001-company-info` | **Date**: 2026-02-13 | **Spec**: [spec.md](./spec.md)
**Input**: Feature specification from `/specs/001-company-info/spec.md`

## Summary

This plan implements a complete invoice management system for iOS that enables small business owners to:
1. Manage their company profile (P1 priority)
2. Maintain a customer directory (P2 priority)
3. Create and edit invoices with line items and automatic calculations (P3 priority)
4. Export professional PDF invoices (P4 priority)

**Technical Approach**: Native iOS app using SwiftUI for UI, CoreData for local persistence, and PDFKit for invoice generation. All data stored locally with encryption. No backend required.

## Technical Context

**Language/Version**: Swift 5.9+ (iOS project)
**Primary Dependencies**:
- SwiftUI (iOS 16+) - User interface
- CoreData - Local data persistence
- PDFKit - PDF generation
- Foundation - Core utilities and formatters

**Storage**: CoreData with local-only persistence (no cloud sync in v1)
**Testing**: XCTest (unit tests for business logic, UI tests for critical flows)
**Target Platform**: iOS 16+ (iPhone & iPad, supporting both orientations)
**Project Type**: Native iOS mobile app
**Performance Goals**:
- 60fps UI responsiveness
- <2s app launch time on iPhone SE (2020)
- PDF generation <5s for typical invoice (5-10 line items)
- Smooth scrolling with 500+ invoices

**Constraints**:
- Local storage only, no network calls
- Offline-first architecture
- Single user per device
- Must support iOS Data Protection for encryption

**Scale/Scope**:
- 12-15 screens (company setup, customer list/detail, invoice list/create/edit/detail, PDF preview)
- 4 core features (company mgmt, customer mgmt, invoice mgmt, PDF export)
- Single-user application
- Target: 100+ customers, 500+ invoices without performance degradation

## Constitution Check

*GATE: Must pass before Phase 0 research. Re-check after Phase 1 design.*

Verify this feature aligns with Small Invoice iOS Constitution (v1.0.0):

- [x] **Modular Architecture**: Design maintains layer separation (Presentation/Business/Data/Utilities)
  - SwiftUI views → ViewModels → Data repositories → CoreData models
  - Each feature module (Company, Customer, Invoice, PDF) has clear boundaries

- [x] **Local-First Data Integrity**: CoreData/SwiftData usage plan with transaction safety
  - CoreData with NSManagedObjectContext for transactions
  - Validation at persistence boundaries (see data-model.md for rules)
  - No data leaves device except via user-controlled PDF export

- [x] **Privacy & Security**: No external network calls, data encryption strategy defined
  - iOS Data Protection API for data-at-rest encryption
  - No analytics, no network calls
  - PDF export is local-only (user controls sharing via iOS share sheet)

- [x] **iOS-Native UX**: Follows HIG, supports accessibility, dark mode, Dynamic Type
  - SwiftUI with native controls (List, Form, NavigationStack)
  - Dark mode support via SwiftUI automatic theming
  - Dynamic Type support for all text
  - VoiceOver labels for accessibility

- [x] **Pragmatic Testing**: Unit tests for logic, UI tests for critical flows planned
  - Unit tests: calculation logic, validation, data model operations
  - UI tests: create company → add customer → create invoice → export PDF flow

**Complexity Justification Required**: No violations identified.

## Project Structure

### Documentation (this feature)

```text
specs/001-company-info/
├── spec.md              # Feature specification (complete)
├── plan.md              # This file (/speckit.plan command output)
├── research.md          # Phase 0 output (to be generated)
├── data-model.md        # Phase 1 output (to be generated)
├── quickstart.md        # Phase 1 output (to be generated)
├── contracts/           # Not applicable (no API contracts for local-only app)
└── tasks.md             # Phase 2 output (/speckit.tasks command - NOT created by /speckit.plan)
```

### Source Code (repository root)

```text
SmallInvoice/                           # iOS project root
├── SmallInvoice.xcodeproj/             # Xcode project
├── App/
│   ├── SmallInvoiceApp.swift           # App entry point (@main)
│   └── AppCoordinator.swift            # Navigation coordination
├── Features/
│   ├── Company/
│   │   ├── Views/
│   │   │   ├── CompanyProfileView.swift
│   │   │   └── CompanyFormView.swift
│   │   ├── ViewModels/
│   │   │   └── CompanyViewModel.swift
│   │   └── Models/
│   │       └── CompanyValidation.swift
│   ├── Customer/
│   │   ├── Views/
│   │   │   ├── CustomerListView.swift
│   │   │   ├── CustomerDetailView.swift
│   │   │   └── CustomerFormView.swift
│   │   ├── ViewModels/
│   │   │   ├── CustomerListViewModel.swift
│   │   │   └── CustomerDetailViewModel.swift
│   │   └── Models/
│   │       └── CustomerValidation.swift
│   ├── Invoice/
│   │   ├── Views/
│   │   │   ├── InvoiceListView.swift
│   │   │   ├── InvoiceDetailView.swift
│   │   │   ├── InvoiceFormView.swift
│   │   │   └── LineItemRowView.swift
│   │   ├── ViewModels/
│   │   │   ├── InvoiceListViewModel.swift
│   │   │   ├── InvoiceFormViewModel.swift
│   │   │   └── InvoiceDetailViewModel.swift
│   │   └── Models/
│   │       ├── InvoiceValidation.swift
│   │       └── InvoiceCalculations.swift
│   └── PDFExport/
│       ├── Views/
│       │   └── PDFPreviewView.swift
│       ├── Services/
│       │   ├── PDFGenerator.swift
│       │   └── InvoiceLayoutEngine.swift
│       └── Models/
│           └── PDFTemplate.swift
├── Core/
│   ├── Data/
│   │   ├── Models/
│   │   │   ├── CompanyEntity+CoreDataClass.swift
│   │   │   ├── CompanyEntity+CoreDataProperties.swift
│   │   │   ├── CustomerEntity+CoreDataClass.swift
│   │   │   ├── CustomerEntity+CoreDataProperties.swift
│   │   │   ├── InvoiceEntity+CoreDataClass.swift
│   │   │   ├── InvoiceEntity+CoreDataProperties.swift
│   │   │   ├── LineItemEntity+CoreDataClass.swift
│   │   │   └── LineItemEntity+CoreDataProperties.swift
│   │   ├── Repositories/
│   │   │   ├── CompanyRepository.swift
│   │   │   ├── CustomerRepository.swift
│   │   │   └── InvoiceRepository.swift
│   │   ├── CoreDataStack.swift
│   │   └── SmallInvoice.xcdatamodeld/    # CoreData model
│   ├── Services/
│   │   ├── ValidationService.swift
│   │   └── InvoiceNumberGenerator.swift
│   ├── Utils/
│   │   ├── Extensions/
│   │   │   ├── String+Validation.swift
│   │   │   ├── Decimal+Currency.swift
│   │   │   └── Date+Formatting.swift
│   │   ├── Formatters/
│   │   │   ├── CurrencyFormatter.swift
│   │   │   └── DateFormatter+App.swift
│   │   └── Constants.swift
│   └── Security/
│       └── DataProtection.swift           # iOS Data Protection wrapper
├── Resources/
│   ├── Assets.xcassets/
│   │   ├── AppIcon.appiconset/
│   │   └── Colors/                        # Custom color sets
│   └── Localizable.strings                # English strings (localization ready)
└── Tests/
    ├── SmallInvoiceTests/                 # Unit tests
    │   ├── CompanyViewModelTests.swift
    │   ├── CustomerRepositoryTests.swift
    │   ├── InvoiceCalculationsTests.swift
    │   ├── ValidationServiceTests.swift
    │   └── InvoiceNumberGeneratorTests.swift
    ├── SmallInvoiceIntegrationTests/      # Data layer integration tests
    │   └── CoreDataStackTests.swift
    └── SmallInvoiceUITests/               # UI tests
        └── InvoiceCreationFlowTests.swift
```

**Structure Decision**:

The structure follows the constitution's modular architecture principle with clear layer separation:

1. **Features/** contains domain-specific modules (Company, Customer, Invoice, PDFExport), each with Views, ViewModels, and Models subdirectories. This enables independent development and testing of each feature.

2. **Core/** houses shared infrastructure:
   - **Data/**: CoreData stack, entities, and repositories (data access layer)
   - **Services/**: Business services shared across features (validation, invoice numbering)
   - **Utils/**: Formatters, extensions, constants
   - **Security/**: Data protection utilities

3. **App/**: Entry point and app-level coordination (navigation)

4. **Resources/**: Assets and localization files

5. **Tests/**: Unit, integration, and UI tests matching the source structure

This structure supports the constitution's requirements:
- Clear layer boundaries (Views → ViewModels → Repositories → CoreData)
- Feature modularity (each feature is self-contained)
- Shared utilities in common location
- Testability (parallel test structure)

## Complexity Tracking

> **Fill ONLY if Constitution Check has violations that must be justified**

No violations identified. Design fully complies with Small Invoice iOS Constitution v1.0.0.

## Phase 0: Research Tasks

The following technical unknowns require research before Phase 1 design:

1. **PDF Generation Approach**: Evaluate PDFKit vs UIGraphicsPDFRenderer for invoice generation
   - Decision needed: Which API provides better layout control and performance?
   - Consider: Table rendering, multi-page support, text wrapping

2. **CoreData Schema Design**: Research best practices for invoice data model
   - Decision needed: How to model Company (singleton), Customers (many), Invoices (many) with relationships?
   - Consider: Delete rules, validation placement, inverse relationships

3. **Invoice Number Generation Strategy**: Research pattern for unique sequential invoice numbers
   - Decision needed: Sequential counter vs UUID vs timestamp-based?
   - Consider: User expectations (sequential preferred for accounting), atomicity, gaps on delete

4. **Data Encryption Implementation**: Research iOS Data Protection API usage
   - Decision needed: How to implement field-level encryption for sensitive data?
   - Consider: Performance impact, key management, migration

5. **Currency Formatting**: Research NSDecimalNumber and Decimal best practices for financial calculations
   - Decision needed: How to ensure accurate decimal arithmetic without floating-point errors?
   - Consider: Rounding rules, display formatting, persistence

**Output**: research.md with decisions, rationale, and alternatives for each topic

## Phase 1: Design Artifacts

After research completion, generate:

1. **data-model.md**: CoreData entity definitions
   - Company, Customer, Invoice, LineItem entities
   - Attributes with types and constraints
   - Relationships with delete rules
   - Validation rules mapped to functional requirements

2. **quickstart.md**: Developer onboarding guide
   - Setup instructions (Xcode version, dependencies)
   - Architecture overview
   - Key patterns and conventions
   - How to run tests
   - Common tasks (add new field, create new view)

3. **Agent context update**: Run `.specify/scripts/bash/update-agent-context.sh claude`
   - Add: Swift, SwiftUI, CoreData, PDFKit, XCTest
   - Preserve existing context

**Note**: No API contracts needed (local-only app with no external APIs)

## Phase 2: Task Generation

**Not performed by this command.** After Phase 1 completion, run `/speckit.tasks` to generate tasks.md with implementation tasks ordered by priority and dependencies.

## Next Steps

1. Review this plan for completeness and accuracy
2. Execute Phase 0 research (see Phase 0 section above)
3. Execute Phase 1 design (see Phase 1 section above)
4. Review generated artifacts (research.md, data-model.md, quickstart.md)
5. Run `/speckit.tasks` to generate implementation tasks
