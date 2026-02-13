<!--
Sync Impact Report:
Version: 1.0.0 (initial constitution ratification)
Modified principles: N/A (initial version)
Added sections:
  - Core Principles (5 principles for iOS native app)
  - Development Workflow
  - Governance with versioning policy
Removed sections: None
Templates requiring updates:
  ✅ constitution.md - created with iOS-specific principles
  ✅ plan-template.md - updated with iOS structure, constitution checks, iOS defaults
  ✅ spec-template.md - no changes needed (platform-agnostic by design)
  ✅ tasks-template.md - updated with iOS path conventions and SwiftUI/CoreData examples
Follow-up TODOs: None - all templates synchronized with constitution
-->

# Small Invoice iOS Constitution

## Core Principles

### I. Modular Architecture

The application MUST follow a clear layered architecture with separation of concerns:
- **Presentation Layer**: SwiftUI views with minimal logic
- **Business Logic Layer**: ViewModels handling app logic and state management
- **Data Layer**: CoreData/SwiftData models and persistence management
- **Utilities Layer**: Reusable helpers, formatters, and extensions

Each layer communicates through well-defined interfaces. Direct dependencies between non-adjacent layers are prohibited.

**Rationale**: Clear separation enables independent testing, reduces coupling, and makes the codebase maintainable as features grow.

### II. Local-First Data Integrity

All data MUST be stored locally with reliability guarantees:
- CoreData/SwiftData as the single source of truth
- Transactions for multi-step operations to ensure atomicity
- Data validation at persistence boundaries
- Regular data integrity checks on app launch
- Graceful error handling for storage failures

**Rationale**: Without backend sync, local data is the user's only copy. Data loss is unacceptable for financial records.

### III. Privacy & Security by Default

Financial data MUST be protected:
- Data-at-rest encryption using iOS Data Protection APIs
- Sensitive fields (customer info, amounts) encrypted in database
- Support for biometric authentication (Face ID/Touch ID)
- No external network calls or analytics that expose user data
- Secure export formats (password-protected PDFs when applicable)

**Rationale**: Invoice data contains sensitive business and customer information. Privacy and security are non-negotiable for user trust.

### IV. iOS-Native User Experience

The application MUST deliver a premium iOS experience:
- Follow Apple Human Interface Guidelines strictly
- Native iOS controls and patterns (no web views for core functionality)
- Support Dynamic Type for accessibility
- Proper dark mode support
- Smooth animations and transitions (60fps minimum)
- Keyboard shortcuts for iPad productivity
- Respect system settings (reduce motion, color preferences)

**Rationale**: Users expect native iOS apps to feel integrated with the platform. Poor UX directly impacts adoption and retention.

### V. Pragmatic Testing & Quality

Quality MUST be ensured through:
- Unit tests for business logic and data models
- UI tests for critical user flows (create invoice, export PDF)
- Manual testing checklist for each release
- No critical bugs in production (crashes, data loss, corruption)
- Performance testing on target devices (older iPhones/iPads)

Tests should be written after implementation but before feature completion. Focus on value over coverage percentage.

**Rationale**: For a small team/solo developer, strict TDD overhead is impractical. Focus testing effort on areas where bugs cause the most harm.

## Development Workflow

### Code Organization
- One feature per module/folder
- Shared utilities in common directory
- Assets organized by feature
- Localization files centralized

### Code Review Standards
- Self-review required before commit
- Check against constitution principles
- Run tests locally
- Verify on simulator + physical device

### Quality Gates
Before each release:
1. All unit tests pass
2. Critical UI flows tested manually
3. No compiler warnings
4. Data migration tested (if schema changes)
5. Export functionality verified
6. Performance acceptable on iPhone SE (oldest supported)

## Governance

This constitution defines the architectural and quality standards for Small Invoice. All development decisions MUST align with these principles.

### Amendment Process
- Amendments require documented justification
- Version bump according to semantic versioning
- Update all dependent templates and documentation
- Record in git commit message

### Compliance
- All code reviews verify principle adherence
- Complexity or deviations require explicit justification in code comments
- When principles conflict, document the trade-off and choose based on user impact

### Versioning Policy
- **MAJOR**: Backward-incompatible principle removals or redefinitions
- **MINOR**: New principles added or material expansions
- **PATCH**: Clarifications, wording fixes, non-semantic refinements

**Version**: 1.0.0 | **Ratified**: 2026-02-13 | **Last Amended**: 2026-02-13
