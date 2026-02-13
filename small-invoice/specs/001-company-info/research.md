# Research: Invoice Management System Technical Decisions

**Date**: 2026-02-13
**Feature**: Invoice Management System (001-company-info)
**Purpose**: Resolve technical unknowns identified in plan.md before Phase 1 design

This document consolidates research findings for key technical decisions required to implement the iOS invoice management system.

---

## 1. PDF Generation Approach

### Decision: UIGraphicsPDFRenderer

Use iOS native `UIGraphicsPDFRenderer` for generating invoice PDFs.

### Rationale

- **Purpose-built for PDF creation**: Unlike PDFKit (primarily for viewing/editing), UIGraphicsPDFRenderer is designed to create PDFs from scratch
- **Zero dependencies**: Native iOS API reduces app size and maintenance overhead
- **Full layout control**: Direct access to Core Graphics for precise invoice formatting
- **Multi-page support**: Built-in `beginPage()` method handles pagination for invoices with many line items
- **Performance**: Excellent performance with built-in optimizations (can generate 1000+ page PDFs in seconds)
- **Native text rendering**: Full support for attributed strings, fonts, and text wrapping

### Implementation Pattern

```swift
struct InvoiceGenerator {
    let pageWidth: CGFloat = 612  // US Letter
    let pageHeight: CGFloat = 792
    let margin: CGFloat = 50

    func generateInvoicePDF(invoice: Invoice) -> Data {
        let format = UIGraphicsPDFRendererFormat()
        let pageRect = CGRect(x: 0, y: 0, width: pageWidth, height: pageHeight)
        let renderer = UIGraphicsPDFRenderer(bounds: pageRect, format: format)

        return renderer.pdfData { context in
            context.beginPage()
            var currentY: CGFloat = margin

            // Draw sections
            currentY = drawCompanyHeader(at: currentY, in: context.cgContext, company: invoice.company)
            currentY = drawCustomerInfo(at: currentY, in: context.cgContext, customer: invoice.customer)
            currentY = drawInvoiceMetadata(at: currentY, in: context.cgContext, invoice: invoice)
            currentY = drawTableHeader(at: currentY, in: context.cgContext)

            // Draw line items with automatic pagination
            for lineItem in invoice.lineItems {
                let rowHeight: CGFloat = 30
                if currentY + rowHeight > pageHeight - margin - 100 {
                    context.beginPage()
                    currentY = margin
                    currentY = drawTableHeader(at: currentY, in: context.cgContext)
                }
                currentY = drawLineItem(lineItem, at: currentY, in: context.cgContext)
            }

            drawTotal(invoice.total, at: currentY, in: context.cgContext)
        }
    }
}
```

### Alternatives Considered

- **PDFKit**: Not designed for creating PDFs from scratch (primarily for viewing/editing)
- **UIPrintPageRenderer + HTML**: Less precise control, CSS rendering issues, base64 image problems
- **TPPDF (third-party)**: Higher-level API but adds dependency; overkill for straightforward invoice generation

### Implementation Recommendations

1. Create reusable drawing functions for each invoice section (header, table, footer)
2. Calculate all row heights before drawing to handle pagination correctly
3. Use attributed strings with `.usesLineFragmentOrigin` for automatic text wrapping
4. Define spacing constants (margins, padding, row heights) for consistency
5. Test with various line item counts (1, 5, 10, 50) to verify pagination

---

## 2. CoreData Schema Design

### Decision: Soft-Delete Pattern with Cascade Relationships

Use **soft-delete (archive) pattern** for Customers to preserve invoice history, combined with **cascade delete rules** for Invoice → LineItem hierarchy. Company enforced as **application-layer singleton**.

### Entity Definitions

#### Company (Singleton)
**Attributes:**
- `id: UUID` (unique, with constraint)
- `name: String` (required)
- `email: String?`
- `phone: String?`
- `address: String?`
- `taxId: String?`
- `createdAt: Date`
- `updatedAt: Date`

**Relationships:**
- `invoices` → Invoice (one-to-many, inverse: `company`)
- Delete rule: **Deny** (prevents deletion of company profile)

**Singleton Enforcement:**
```swift
func fetchOrCreateCompany() -> Company {
    let request: NSFetchRequest<Company> = Company.fetchRequest()
    request.fetchLimit = 1

    if let existing = try? context.fetch(request).first {
        return existing
    }

    let company = Company(context: context)
    company.id = UUID()
    company.createdAt = Date()
    return company
}
```

#### Customer
**Attributes:**
- `id: UUID` (unique, with constraint)
- `name: String` (required)
- `email: String?`
- `phone: String?`
- `address: String?`
- `taxId: String?`
- `isArchived: Bool` (default: false) ⭐ **Soft-delete flag**
- `createdAt: Date`
- `updatedAt: Date`

**Relationships:**
- `invoices` → Invoice (one-to-many, inverse: `customer`)
- Delete rule: **Deny** (prevents deletion if invoices exist)

#### Invoice
**Attributes:**
- `id: UUID` (unique, with constraint)
- `invoiceNumber: String` (unique, sequential)
- `issueDate: Date` (required)
- `dueDate: Date?`
- `status: String` (draft/sent/paid/overdue/cancelled)
- `subtotal: Decimal` (calculated)
- `tax: Decimal` (default: 0)
- `total: Decimal` (subtotal + tax)
- `notes: String?`
- `createdAt: Date`
- `updatedAt: Date`

**Relationships:**
- `company` → Company (many-to-one, inverse: `invoices`, delete rule: **Nullify**)
- `customer` → Customer (many-to-one, inverse: `invoices`, delete rule: **Nullify**)
- `lineItems` → LineItem (one-to-many, inverse: `invoice`, delete rule: **Cascade** ⭐)

#### LineItem
**Attributes:**
- `id: UUID`
- `itemDescription: String` (required)
- `quantity: Decimal` (required, default: 1)
- `unitPrice: Decimal` (required)
- `lineTotal: Decimal` (calculated: quantity × unitPrice)
- `sortOrder: Int16` (for ordering)
- `createdAt: Date`

**Relationships:**
- `invoice` → Invoice (many-to-one, inverse: `lineItems`, delete rule: **Nullify**)

### Validation Strategy

**Layered Validation:**

1. **CoreData Model-Level** (simple constraints):
   - Required vs optional attributes
   - Min/max values (e.g., `quantity >= 0`)
   - Uniqueness constraints (id, invoiceNumber)
   - Default values

2. **NSManagedObject Validation** (entity business rules):
```swift
extension Invoice {
    public override func validateDueDate(_ value: AutoreleasingUnsafeMutablePointer<AnyObject?>) throws {
        try super.validateDueDate(value)
        guard let dueDate = value.pointee as? Date,
              let issueDate = self.issueDate else { return }
        if dueDate < issueDate {
            throw ValidationError.dueDateBeforeIssueDate
        }
    }
}
```

3. **Service Layer** (complex logic & workflows):
```swift
class InvoiceService {
    func calculateTotals(for invoice: Invoice) {
        let subtotal = invoice.lineItems?.reduce(Decimal(0)) {
            $0 + ($1.lineTotal ?? 0)
        } ?? 0
        invoice.subtotal = subtotal
        invoice.total = subtotal + invoice.tax
    }
}
```

### Invoice Number Generation

**Atomic Counter with Year-Based Formatting:**

```swift
class InvoiceNumberGenerator {
    func generateNextInvoiceNumber() throws -> String {
        return try context.performAndWait {
            let request: NSFetchRequest<Invoice> = Invoice.fetchRequest()
            request.sortDescriptors = [NSSortDescriptor(key: "invoiceNumber", ascending: false)]
            request.fetchLimit = 1

            let lastInvoice = try context.fetch(request).first
            let lastNumber: Int
            if let lastInvoiceNumber = lastInvoice?.invoiceNumber,
               let number = Int(lastInvoiceNumber.filter { $0.isNumber }) {
                lastNumber = number
            } else {
                lastNumber = 0
            }

            let nextNumber = lastNumber + 1
            let year = Calendar.current.component(.year, from: Date())
            return String(format: "INV-%d-%04d", year, nextNumber)
        }
    }
}
```

**Key points:**
- Use `performAndWait` for atomic operations
- Set uniqueness constraint on `invoiceNumber` in model
- Year-based formatting for accounting clarity (INV-2026-0001)

### Customer Deletion Handling

**Soft Delete (Archive Pattern) - RECOMMENDED:**

```swift
func archiveCustomer(_ customer: Customer) throws {
    // Optional: Check for unpaid invoices
    let unpaidInvoices = customer.invoices?.filter {
        $0.status == "draft" || $0.status == "sent" || $0.status == "overdue"
    } ?? []

    if !unpaidInvoices.isEmpty {
        throw CustomerError.hasUnpaidInvoices(count: unpaidInvoices.count)
    }

    customer.isArchived = true
    try context.save()
}

// Filter archived customers in UI
func fetchActiveCustomers() -> [Customer] {
    let request: NSFetchRequest<Customer> = Customer.fetchRequest()
    request.predicate = NSPredicate(format: "isArchived == NO")
    return (try? context.fetch(request)) ?? []
}
```

**Rationale:**
- Accounting best practice: Never lose transaction history
- Legal compliance: Audit trails for tax purposes
- Can restore accidentally "deleted" customers
- No risk of orphaned invoices

### Rationale for Design Choices

1. **Soft Delete for Customers**: Industry standard for accounting systems; preserves audit trails
2. **Cascade Delete for LineItems**: Logical dependency - line items cannot exist without invoice
3. **Deny Delete Rules**: Prevents accidental data loss; forces proper handling
4. **Application-Layer Singleton**: CoreData has no built-in singleton support; fetch-or-create pattern is flexible
5. **Inverse Relationships**: CoreData best practice for graph integrity and performance

---

## 3. Data Encryption Implementation

### Decision: iOS Data Protection API with FileProtectionType.complete

Use iOS Data Protection API for data-at-rest encryption without field-level encryption complexity.

### Implementation Strategy

**Data Protection Level**: `FileProtectionType.complete`
- Highest security level for financial data
- Data inaccessible when device is locked
- Appropriate for invoice app (no background operations needed)

**CoreData Integration:**

```swift
class CoreDataStack {
    lazy var persistentContainer: NSPersistentContainer = {
        let container = NSPersistentContainer(name: "SmallInvoice")

        guard let description = container.persistentStoreDescriptions.first else {
            fatalError("Failed to retrieve persistent store description")
        }

        // Set highest protection level for financial data
        description.setOption(
            FileProtectionType.complete as NSObject,
            forKey: NSPersistentStoreFileProtectionKey
        )

        // Enable automatic lightweight migration
        description.setOption(true as NSNumber,
                            forKey: NSMigratePersistentStoresAutomaticallyOption)
        description.setOption(true as NSNumber,
                            forKey: NSInferMappingModelAutomaticallyOption)

        container.loadPersistentStores { storeDescription, error in
            if let error = error as NSError? {
                fatalError("Unresolved error \(error), \(error.userInfo)")
            }
        }

        container.viewContext.automaticallyMergesChangesFromParent = true
        container.viewContext.mergePolicy = NSMergeByPropertyObjectTrumpMergePolicy

        return container
    }()
}
```

### Rationale

**Why iOS Data Protection alone is sufficient:**

1. **Automatic Encryption**: AES-256 encryption at rest when device is locked
2. **Transparent to CoreData**: No schema changes, all queries work normally
3. **Zero Performance Overhead**: Encryption/decryption at file I/O boundaries only
4. **No Key Management**: iOS handles encryption keys via user's passcode/biometrics
5. **Compliance Ready**: Meets PCI-DSS and GDPR data-at-rest requirements

**Security vs Performance Trade-offs:**
- Complete Protection: Strongest security, data unavailable when locked (acceptable for invoice app)
- No Query Limitations: All CoreData predicates/sorts work (unlike field-level encryption)
- Minimal Launch Impact: <100ms on modern devices
- No Memory Overhead: iOS manages encryption transparently

### Alternatives Considered

- **SQLCipher (database-level)**: 5-15% performance overhead, complex integration, manual key management
- **Field-level encryption**: Cannot query encrypted fields, implementation complexity, key management
- **Hybrid (Data Protection + Keychain)**: Added complexity for no significant benefit

**Recommendation**: iOS Data Protection provides sufficient security for invoice app without complexity.

### Migration Considerations

If adding encryption to existing unencrypted database:

```swift
func migrateToEncryptedStore() {
    let coordinator = persistentContainer.persistentStoreCoordinator
    guard let store = coordinator.persistentStores.first,
          let storeURL = store.url else { return }

    try? coordinator.remove(store)

    let description = NSPersistentStoreDescription(url: storeURL)
    description.setOption(
        FileProtectionType.complete as NSObject,
        forKey: NSPersistentStoreFileProtectionKey
    )

    persistentContainer.persistentStoreDescriptions = [description]
    persistentContainer.loadPersistentStores { _, error in
        if let error = error {
            print("Failed to enable encryption: \(error)")
        }
    }
}
```

**Note**: iOS automatically re-encrypts the file on next save - no manual data migration needed.

---

## 4. Currency and Financial Calculations

### Decision: Swift Decimal Type

Use Swift's `Decimal` type for all monetary values with CoreData's Decimal attribute type.

### Implementation Pattern

```swift
import Foundation

class LineItem {
    var quantity: Int
    var unitPrice: Decimal

    var subtotal: Decimal {
        return Decimal(quantity) * unitPrice
    }
}

class Invoice {
    var lineItems: [LineItem]

    var total: Decimal {
        return lineItems.reduce(Decimal(0)) { $0 + $1.subtotal }
    }

    func calculateTax(rate: Decimal) -> Decimal {
        let taxAmount = total * rate
        return taxAmount.rounded(scale: 2, roundingMode: .bankers)
    }
}

// Rounding extension
extension Decimal {
    func rounded(scale: Int, roundingMode: NSDecimalNumber.RoundingMode) -> Decimal {
        var result = Decimal()
        var value = self
        NSDecimalRound(&result, &value, scale, roundingMode)
        return result
    }
}
```

### Rationale

**Why Decimal is best:**

1. **Exact Decimal Representation**: Base-10 arithmetic (not binary) eliminates floating-point errors
2. **No Accumulating Errors**: Maintains precision through multiple calculations
3. **Native Swift Type**: Modern syntax with Foundation framework support
4. **Sufficient Precision**: Up to 38 decimal digits (more than enough for invoices)

**How it avoids floating-point errors:**
- Stores values in decimal form, not binary approximations
- Fixed-point precision maintains exact decimal places
- Explicit rounding with full control

### CoreData Integration

**Attribute Type**: Use `Decimal` in .xcdatamodeld
- `quantity`: Integer 16 or Integer 32
- `unitPrice`: **Decimal**
- `subtotal`: Decimal (or computed)
- `total`: **Decimal**

**No Transformers Needed**: CoreData natively supports Decimal type with automatic bridging to NSDecimalNumber.

### Formatting for Display

```swift
class CurrencyFormatter {
    static let shared = CurrencyFormatter()

    private let formatter: NumberFormatter

    private init() {
        formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.locale = Locale.current
        formatter.minimumFractionDigits = 2
        formatter.maximumFractionDigits = 2
    }

    func string(from decimal: Decimal) -> String? {
        return formatter.string(for: decimal)
    }

    func decimal(from string: String) -> Decimal? {
        guard let number = formatter.number(from: string) else { return nil }
        return number.decimalValue
    }
}

// Usage
let price = Decimal(string: "19.99")!
let formatted = CurrencyFormatter.shared.string(from: price) // "$19.99"
```

### Alternatives Considered

- **Double**: ❌ Binary floating-point causes precision errors (0.1 + 0.2 ≠ 0.3)
- **NSDecimalNumber**: Objective-C class; Decimal is the modern Swift equivalent with better syntax
- **Int (cents)**: ✅ Exact arithmetic but less flexible for multi-currency, requires manual conversion

**Verdict**: Decimal provides best balance of accuracy, flexibility, and developer experience.

### Edge Cases

**Division and Rounding:**
```swift
let price = Decimal(10)
let quantity = Decimal(3)
let unitPrice = price / quantity // 3.333...

// Apply banker's rounding at 2 decimal places
var rounded = Decimal()
NSDecimalRound(&rounded, &unitPrice, 2, .bankers) // 3.33
```

**Rounding Modes:**
- `.bankers`: Round to nearest even (reduces bias) - **RECOMMENDED**
- `.plain`: Standard rounding (0.5 always rounds up)
- `.up`: Always round toward positive infinity
- `.down`: Always truncate

**Best Practice**: Round at display stage, not during intermediate calculations, for maximum precision.

**Very Large Amounts**: Decimal supports up to 2^96 - 1 (more than sufficient for invoices)

**Negative Amounts**: Fully supported for credit memos/refunds
```swift
let credit = Decimal(string: "-50.00")!
if credit.sign == .minus {
    print("Credit balance")
}
```

**Multi-Currency Support**: Handle different decimal places (0 for JPY, 2 for USD, 3 for KWD):
```swift
func formatAmount(_ amount: Decimal, currencyCode: String, fractionDigits: Int) -> String? {
    let formatter = NumberFormatter()
    formatter.numberStyle = .currency
    formatter.currencyCode = currencyCode
    formatter.minimumFractionDigits = fractionDigits
    formatter.maximumFractionDigits = fractionDigits
    return formatter.string(for: amount)
}
```

---

## Summary of Decisions

| Area | Decision | Rationale |
|------|----------|-----------|
| PDF Generation | UIGraphicsPDFRenderer | Native API, full control, zero dependencies |
| CoreData Schema | Soft-delete + Cascade | Preserves audit trails, logical dependencies |
| Data Encryption | iOS Data Protection (complete) | Sufficient security, zero performance impact |
| Currency Calculations | Swift Decimal | Exact decimal arithmetic, no floating-point errors |
| Invoice Numbering | Sequential with year prefix | Accounting standard (INV-2026-0001) |
| Customer Deletion | Archive pattern (isArchived flag) | Industry best practice, preserves history |

All decisions align with the Small Invoice iOS Constitution v1.0.0 principles:
- ✅ Modular architecture with clear layers
- ✅ Local-first data integrity
- ✅ Privacy & security by default
- ✅ iOS-native user experience
- ✅ Pragmatic testing approach

---

## Next Steps

With all technical unknowns resolved, proceed to **Phase 1: Design & Contracts**:
1. Generate data-model.md with detailed CoreData entity definitions
2. Generate quickstart.md with developer onboarding guide
3. Update agent context with iOS technologies
