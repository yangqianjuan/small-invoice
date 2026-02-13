# Claude Code Context: Small Invoice iOS

**Project**: Small Invoice - iOS Invoice Management System
**Last Updated**: 2026-02-13
**Constitution**: [.specify/memory/constitution.md](./.specify/memory/constitution.md)

This file provides context for Claude Code when working on the Small Invoice iOS project.

---

## Project Overview

Small Invoice is a native iOS application for small business invoice management with:
- Company profile management
- Customer directory
- Invoice creation with line items and automatic calculations
- Professional PDF export

**Key Principles**:
- Local-first: All data stored on device (no backend)
- Privacy-focused: iOS Data Protection encryption
- Native iOS: SwiftUI, CoreData, PDFKit
- Offline-only: No network calls

---

## Technology Stack

<!-- TECHNOLOGY_BLOCK_START - Do not edit this line -->
### Core Technologies

- **Language**: Swift 5.9+
- **UI Framework**: SwiftUI (iOS 16+)
- **Data Persistence**: CoreData
- **PDF Generation**: PDFKit, UIGraphicsPDFRenderer
- **Testing**: XCTest
- **Platform**: iOS 16.0+ (iPhone & iPad)

### Dependencies

**No external dependencies**. Uses only native iOS frameworks:
- Foundation
- SwiftUI
- CoreData
- PDFKit
- UIKit (for PDF rendering)

### Architecture

**Layered Architecture**:
```
Presentation Layer (SwiftUI Views)
    ↓
Business Logic Layer (ViewModels + Services)
    ↓
Data Layer (Repositories)
    ↓
CoreData Stack (Persistence)
```

**Key Patterns**:
- Repository Pattern for data access
- MVVM (Model-View-ViewModel) for UI
- Dependency Injection for testability
- Soft Delete (archive) for data retention
- Singleton enforcement for Company entity

<!-- TECHNOLOGY_BLOCK_END - Do not edit this line -->

---

## Architecture Principles (from Constitution v1.0.0)

### I. Modular Architecture
- Clear layer separation: Presentation → Business → Data → CoreData
- No layer skipping (Views must go through ViewModels to access data)
- Feature modules: Company, Customer, Invoice, PDFExport
- Shared infrastructure in Core/

### II. Local-First Data Integrity
- CoreData as single source of truth
- Transactions for multi-step operations
- Data validation at persistence boundaries
- No backend, no cloud sync

### III. Privacy & Security by Default
- iOS Data Protection API with `FileProtectionType.complete`
- No external network calls
- No analytics or tracking
- Secure PDF export (user-controlled via share sheet)

### IV. iOS-Native User Experience
- SwiftUI with native controls
- Human Interface Guidelines compliance
- Dark mode support
- Dynamic Type for accessibility
- VoiceOver labels

### V. Pragmatic Testing & Quality
- Unit tests for business logic
- UI tests for critical flows (create invoice → export PDF)
- Focus on value over coverage
- Tests written after implementation but before feature completion

---

## Key Implementation Decisions

### 1. PDF Generation
**Decision**: UIGraphicsPDFRenderer (native iOS)
**Rationale**: Zero dependencies, full layout control, multi-page support, excellent performance
**See**: [specs/001-company-info/research.md](./specs/001-company-info/research.md#1-pdf-generation-approach)

### 2. CoreData Schema
**Decision**: Soft-delete pattern for customers, cascade delete for line items
**Entities**: Company (singleton), Customer, Invoice, LineItem
**See**: [specs/001-company-info/data-model.md](./specs/001-company-info/data-model.md)

### 3. Data Encryption
**Decision**: iOS Data Protection API with FileProtectionType.complete
**Rationale**: Sufficient security, zero performance overhead, no key management
**Implementation**: Set on NSPersistentStoreDescription
**See**: [specs/001-company-info/research.md](./specs/001-company-info/research.md#3-data-encryption-implementation)

### 4. Currency Calculations
**Decision**: Swift Decimal type (not Double)
**Rationale**: Exact decimal arithmetic, no floating-point errors
**CoreData**: Use Decimal attribute type (auto-bridges to NSDecimalNumber)
**See**: [specs/001-company-info/research.md](./specs/001-company-info/research.md#4-currency-and-financial-calculations)

### 5. Invoice Numbering
**Decision**: Sequential with year prefix (INV-2026-0001)
**Implementation**: Atomic generation using `performAndWait`, uniqueness constraint
**Rationale**: Accounting standard, user-friendly reference numbers

---

## Project Structure

```
SmallInvoice/
├── App/                           # Entry point, navigation
├── Features/                      # Domain modules
│   ├── Company/                   # FR-001 to FR-005
│   ├── Customer/                  # FR-006 to FR-011
│   ├── Invoice/                   # FR-012 to FR-023
│   └── PDFExport/                 # FR-024 to FR-030
├── Core/                          # Shared infrastructure
│   ├── Data/                      # CoreData stack, entities, repositories
│   ├── Services/                  # Business services
│   ├── Utils/                     # Formatters, extensions
│   └── Security/                  # Data Protection wrapper
├── Resources/                     # Assets, localization
└── Tests/                         # Unit, integration, UI tests
```

---

## Common Patterns to Follow

### Repository Pattern (Data Access)
```swift
// Core/Data/Repositories/CustomerRepository.swift
class CustomerRepository {
    private let context: NSManagedObjectContext

    func createCustomer(name: String, email: String?) throws -> CustomerEntity {
        let customer = CustomerEntity(context: context)
        customer.id = UUID()
        customer.name = name
        customer.email = email
        customer.isArchived = false
        try context.save()
        return customer
    }

    func fetchActiveCustomers() throws -> [CustomerEntity] {
        let request: NSFetchRequest<CustomerEntity> = CustomerEntity.fetchRequest()
        request.predicate = NSPredicate(format: "isArchived == NO")
        return try context.fetch(request)
    }
}
```

### ViewModel Pattern (Business Logic)
```swift
// Features/Customer/ViewModels/CustomerListViewModel.swift
class CustomerListViewModel: ObservableObject {
    @Published var customers: [CustomerEntity] = []
    private let repository: CustomerRepository

    init(repository: CustomerRepository) {
        self.repository = repository
    }

    func loadCustomers() {
        customers = (try? repository.fetchActiveCustomers()) ?? []
    }
}
```

### Decimal for Currency (ALWAYS)
```swift
// ✅ Correct
let price = Decimal(string: "19.99")!
let quantity = Decimal(5)
let total = price * quantity // Exact: 99.95

// ❌ Wrong - causes floating-point errors
let price = 19.99 // Double
```

### Soft Delete (NEVER hard delete customers/companies)
```swift
// ✅ Correct
func archiveCustomer(_ customer: CustomerEntity) throws {
    customer.isArchived = true
    try context.save()
}

// ❌ Wrong - loses audit trail
context.delete(customer)
```

---

## Important: What NOT to Do

❌ **Don't use Double for currency** - use Decimal
❌ **Don't hard-delete customers** - use isArchived flag
❌ **Don't skip layers** - Views must go through ViewModels
❌ **Don't access CoreData directly from Views** - use Repositories
❌ **Don't add external dependencies** - use native iOS frameworks
❌ **Don't make network calls** - this is a local-only app
❌ **Don't use optional chaining on calculations** - validate data first

---

## Testing Guidelines

### Unit Tests
- Test business logic in ViewModels
- Test calculations (line item totals, invoice totals)
- Test validation (email format, date constraints)
- Use in-memory CoreData store for repository tests

### Integration Tests
- Test CoreData operations (CRUD, relationships)
- Test cascade/deny delete rules
- Test invoice number generation uniqueness

### UI Tests
- Test critical flow: Create company → Add customer → Create invoice → Export PDF
- Test form validation (required fields, error messages)
- Test overdue invoice visual indication

---

## Quick Reference

### CoreData Entities
- **CompanyEntity**: Singleton (fetchOrCreate pattern)
- **CustomerEntity**: Soft-delete with isArchived flag
- **InvoiceEntity**: Sequential invoice numbers (INV-YYYY-NNNN)
- **LineItemEntity**: Calculated lineTotal (quantity × unitPrice)

### Validation Layers
1. **CoreData model**: Required/optional, min/max values
2. **NSManagedObject validation**: Business rules (e.g., due date >= issue date)
3. **Service layer**: Complex workflows (e.g., check unpaid invoices before archiving)

### Key Files
- **CoreDataStack.swift**: Persistent container setup with Data Protection
- **CurrencyFormatter.swift**: Decimal ↔ display string conversion
- **InvoiceNumberGenerator.swift**: Atomic sequential number generation
- **PDFGenerator.swift**: UIGraphicsPDFRenderer implementation

---

## Current Feature: 001-company-info

**Status**: Planning complete, ready for implementation
**Spec**: [specs/001-company-info/spec.md](./specs/001-company-info/spec.md)
**Plan**: [specs/001-company-info/plan.md](./specs/001-company-info/plan.md)
**Data Model**: [specs/001-company-info/data-model.md](./specs/001-company-info/data-model.md)
**Quickstart**: [specs/001-company-info/quickstart.md](./specs/001-company-info/quickstart.md)

**Next Step**: Run `/speckit.tasks` to generate implementation tasks.

---

## Resources

- **Spec**: [specs/001-company-info/spec.md](./specs/001-company-info/spec.md) - Requirements
- **Research**: [specs/001-company-info/research.md](./specs/001-company-info/research.md) - Technical decisions
- **Data Model**: [specs/001-company-info/data-model.md](./specs/001-company-info/data-model.md) - CoreData schema
- **Quickstart**: [specs/001-company-info/quickstart.md](./specs/001-company-info/quickstart.md) - Developer guide
- **Constitution**: [.specify/memory/constitution.md](./.specify/memory/constitution.md) - Architecture principles

---

## Notes for Claude Code

When working on this project:

1. **Always check the constitution first** for architecture decisions
2. **Refer to research.md** for technical approach rationales
3. **Follow data-model.md** for CoreData entity definitions
4. **Use quickstart.md** for common development patterns
5. **Preserve existing patterns** (don't introduce new patterns without justification)
6. **Test your changes** (unit tests for logic, integration tests for data operations)
7. **Ask before adding dependencies** (prefer native frameworks)
8. **Document complex logic** with inline comments explaining "why", not "what"

**Remember**: This is a **local-only, privacy-focused iOS app**. All design decisions should prioritize data integrity, user privacy, and iOS native experience.
