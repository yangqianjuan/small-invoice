# Data Model: Invoice Management System

**Feature**: 001-company-info
**Date**: 2026-02-13
**Based on**: [spec.md](./spec.md), [research.md](./research.md)

This document defines the CoreData entities, attributes, relationships, and validation rules for the invoice management system.

---

## Entity Relationship Diagram

```
┌──────────────┐
│   Company    │ (Singleton)
│              │
│ - name       │
│ - address    │
│ - taxId      │
│ - email      │
│ - phone      │
└──────┬───────┘
       │
       │ 1:N
       │
┌──────▼───────┐         ┌──────────────┐
│   Invoice    │◄────┐   │   Customer   │
│              │     │   │              │
│ - number     │     │   │ - name       │
│ - issueDate  │     │   │ - email      │
│ - dueDate    │     │   │ - phone      │
│ - subtotal   │     └───│ - address    │
│ - tax        │     N:1 │ - taxId      │
│ - total      │         │ - isArchived │
│ - status     │         └──────────────┘
└──────┬───────┘
       │
       │ 1:N (Cascade delete)
       │
┌──────▼───────┐
│   LineItem   │
│              │
│ - description│
│ - quantity   │
│ - unitPrice  │
│ - lineTotal  │
│ - sortOrder  │
└──────────────┘
```

---

## Entity Definitions

### 1. CompanyEntity

Represents the user's business entity. **Singleton pattern** enforced at application layer.

#### Attributes

| Attribute | Type | Optional | Default | Constraints | Description |
|-----------|------|----------|---------|-------------|-------------|
| `id` | UUID | No | UUID() | Unique | Primary identifier |
| `name` | String | No | - | - | Company legal name (FR-001) |
| `address` | String | Yes | nil | - | Business address |
| `taxId` | String | Yes | nil | - | Tax identification number |
| `email` | String | Yes | nil | Valid email format | Contact email (FR-003) |
| `phone` | String | Yes | nil | - | Contact phone number |
| `logoData` | Binary Data | Yes | nil | Max 5MB | Company logo for invoices (optional) |
| `createdAt` | Date | No | Date() | - | Record creation timestamp |
| `updatedAt` | Date | No | Date() | - | Last modification timestamp |

#### Relationships

| Relationship | Destination | Cardinality | Delete Rule | Inverse |
|--------------|-------------|-------------|-------------|---------|
| `invoices` | InvoiceEntity | One-to-Many | **Deny** | `company` |

**Delete Rule Rationale**: Deny prevents accidental deletion of company profile. Company should always exist for the app to function.

#### Validation Rules

**Model-Level (CoreData):**
- `name`: Required (non-optional)
- `id`: Unique constraint

**Application-Level:**
```swift
extension CompanyEntity {
    public override func validateForInsert() throws {
        try super.validateForInsert()

        // FR-002: Validate required fields
        guard let name = name, !name.trimmingCharacters(in: .whitespaces).isEmpty else {
            throw ValidationError.companyNameRequired
        }
    }

    public override func validateEmail(_ value: AutoreleasingUnsafeMutablePointer<AnyObject?>) throws {
        try super.validateEmail(value)

        // FR-003: Validate email format
        if let email = value.pointee as? String, !email.isEmpty {
            let emailRegex = "[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,64}"
            let emailPredicate = NSPredicate(format: "SELF MATCHES %@", emailRegex)
            if !emailPredicate.evaluate(with: email) {
                throw ValidationError.invalidEmailFormat
            }
        }
    }
}
```

#### Business Logic

**Singleton Access Pattern:**
```swift
// CompanyRepository.swift
class CompanyRepository {
    private let context: NSManagedObjectContext

    func fetchOrCreateCompany() -> CompanyEntity {
        let request: NSFetchRequest<CompanyEntity> = CompanyEntity.fetchRequest()
        request.fetchLimit = 1

        if let existing = try? context.fetch(request).first {
            return existing
        }

        // FR-005: Only one company profile per user
        let company = CompanyEntity(context: context)
        company.id = UUID()
        company.createdAt = Date()
        company.updatedAt = Date()
        return company
    }

    func updateCompany(_ company: CompanyEntity, name: String, address: String?, taxId: String?, email: String?, phone: String?) throws {
        company.name = name
        company.address = address
        company.taxId = taxId
        company.email = email
        company.phone = phone
        company.updatedAt = Date()

        try context.save() // FR-004: Persist across sessions
    }
}
```

---

### 2. CustomerEntity

Represents a client or customer of the business.

#### Attributes

| Attribute | Type | Optional | Default | Constraints | Description |
|-----------|------|----------|---------|-------------|-------------|
| `id` | UUID | No | UUID() | Unique | Primary identifier |
| `name` | String | No | - | - | Customer name (FR-006) |
| `companyName` | String | Yes | nil | - | Customer's company name |
| `email` | String | Yes | nil | Valid email format | Contact email (FR-003) |
| `phone` | String | Yes | nil | - | Contact phone number |
| `address` | String | Yes | nil | - | Billing address |
| `taxId` | String | Yes | nil | - | Customer's tax ID |
| `isArchived` | Bool | No | false | - | Soft-delete flag (hide from UI) |
| `createdAt` | Date | No | Date() | - | Record creation timestamp |
| `updatedAt` | Date | No | Date() | - | Last modification timestamp |

#### Relationships

| Relationship | Destination | Cardinality | Delete Rule | Inverse |
|--------------|-------------|-------------|-------------|---------|
| `invoices` | InvoiceEntity | One-to-Many | **Deny** | `customer` |

**Delete Rule Rationale**: Deny prevents deletion of customers with existing invoices, preserving audit trails. Use `isArchived` flag for soft-delete instead.

#### Validation Rules

**Model-Level:**
- `name`: Required (non-optional)
- `id`: Unique constraint
- `isArchived`: Default value false

**Application-Level:**
```swift
extension CustomerEntity {
    public override func validateForInsert() throws {
        try super.validateForInsert()

        // FR-006: Validate required fields
        guard let name = name, !name.trimmingCharacters(in: .whitespaces).isEmpty else {
            throw ValidationError.customerNameRequired
        }
    }

    public override func validateEmail(_ value: AutoreleasingUnsafeMutablePointer<AnyObject?>) throws {
        try super.validateEmail(value)

        // FR-003: Validate email format (same as Company)
        if let email = value.pointee as? String, !email.isEmpty {
            let emailRegex = "[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,64}"
            let emailPredicate = NSPredicate(format: "SELF MATCHES %@", emailRegex)
            if !emailPredicate.evaluate(with: email) {
                throw ValidationError.invalidEmailFormat
            }
        }
    }
}
```

#### Business Logic

**CRUD Operations:**
```swift
// CustomerRepository.swift
class CustomerRepository {
    private let context: NSManagedObjectContext

    // FR-006: Add new customer
    func createCustomer(name: String, companyName: String?, email: String?, phone: String?, address: String?, taxId: String?) throws -> CustomerEntity {
        let customer = CustomerEntity(context: context)
        customer.id = UUID()
        customer.name = name
        customer.companyName = companyName
        customer.email = email
        customer.phone = phone
        customer.address = address
        customer.taxId = taxId
        customer.isArchived = false
        customer.createdAt = Date()
        customer.updatedAt = Date()

        try context.save() // FR-011: Persist across sessions
        return customer
    }

    // FR-007: Edit existing customer
    func updateCustomer(_ customer: CustomerEntity, name: String, companyName: String?, email: String?, phone: String?, address: String?, taxId: String?) throws {
        customer.name = name
        customer.companyName = companyName
        customer.email = email
        customer.phone = phone
        customer.address = address
        customer.taxId = taxId
        customer.updatedAt = Date()

        try context.save()
    }

    // FR-008: Delete customer (soft-delete via archive)
    func archiveCustomer(_ customer: CustomerEntity) throws {
        // Check for unpaid invoices before archiving
        let unpaidInvoices = customer.invoices?.filter {
            $0.status == "draft" || $0.status == "sent" || $0.status == "overdue"
        } ?? []

        if !unpaidInvoices.isEmpty {
            throw CustomerError.hasUnpaidInvoices(count: unpaidInvoices.count)
        }

        customer.isArchived = true
        customer.updatedAt = Date()
        try context.save()
    }

    // FR-009: Fetch all active customers
    func fetchActiveCustomers() throws -> [CustomerEntity] {
        let request: NSFetchRequest<CustomerEntity> = CustomerEntity.fetchRequest()
        request.predicate = NSPredicate(format: "isArchived == NO")
        request.sortDescriptors = [NSSortDescriptor(key: "name", ascending: true)]
        return try context.fetch(request)
    }

    // FR-010: Search/filter customers
    func searchCustomers(query: String) throws -> [CustomerEntity] {
        let request: NSFetchRequest<CustomerEntity> = CustomerEntity.fetchRequest()
        request.predicate = NSCompoundPredicate(andPredicateWithSubpredicates: [
            NSPredicate(format: "isArchived == NO"),
            NSPredicate(format: "name CONTAINS[cd] %@ OR companyName CONTAINS[cd] %@", query, query)
        ])
        request.sortDescriptors = [NSSortDescriptor(key: "name", ascending: true)]
        return try context.fetch(request)
    }
}
```

---

### 3. InvoiceEntity

Represents a billing document.

#### Attributes

| Attribute | Type | Optional | Default | Constraints | Description |
|-----------|------|----------|---------|-------------|-------------|
| `id` | UUID | No | UUID() | Unique | Primary identifier |
| `invoiceNumber` | String | No | - | Unique | Sequential invoice number (FR-012) |
| `issueDate` | Date | No | Date() | - | Invoice creation date (FR-017) |
| `dueDate` | Date | Yes | nil | >= issueDate | Expiration/due date (FR-018, FR-019) |
| `subtotal` | Decimal | No | 0 | >= 0 | Sum of line items (FR-016) |
| `tax` | Decimal | No | 0 | >= 0 | Tax amount |
| `total` | Decimal | No | 0 | >= 0 | Subtotal + tax |
| `status` | String | No | "draft" | Enum values | draft, sent, paid, overdue, cancelled |
| `notes` | String | Yes | nil | - | Additional notes/comments |
| `createdAt` | Date | No | Date() | - | Record creation timestamp |
| `updatedAt` | Date | No | Date() | - | Last modification timestamp |

#### Relationships

| Relationship | Destination | Cardinality | Delete Rule | Inverse |
|--------------|-------------|-------------|-------------|---------|
| `company` | CompanyEntity | Many-to-One | **Nullify** | `invoices` |
| `customer` | CustomerEntity | Many-to-One | **Nullify** | `invoices` |
| `lineItems` | LineItemEntity | One-to-Many | **Cascade** | `invoice` |

**Delete Rule Rationale**:
- Nullify for company/customer: Preserve invoices even if relationships break (though Deny rules should prevent this)
- Cascade for line items: Line items have no meaning without parent invoice, so delete them when invoice is deleted

#### Validation Rules

**Model-Level:**
- `invoiceNumber`: Required, Unique constraint
- `issueDate`: Required
- `subtotal`, `tax`, `total`: Min value 0
- `status`: Default "draft"
- `id`: Unique constraint

**Application-Level:**
```swift
extension InvoiceEntity {
    public override func validateForInsert() throws {
        try super.validateForInsert()

        // FR-013: Customer required
        guard customer != nil else {
            throw ValidationError.customerRequired
        }

        // FR-013: Company required
        guard company != nil else {
            throw ValidationError.companyRequired
        }

        // Invoice number must be set
        guard let number = invoiceNumber, !number.isEmpty else {
            throw ValidationError.invoiceNumberRequired
        }
    }

    public override func validateDueDate(_ value: AutoreleasingUnsafeMutablePointer<AnyObject?>) throws {
        try super.validateDueDate(value)

        // FR-019: Validate due date is not before issue date
        guard let dueDate = value.pointee as? Date else { return }
        if let issueDate = self.issueDate, dueDate < issueDate {
            throw ValidationError.dueDateBeforeIssueDate
        }
    }

    public override func validateForUpdate() throws {
        try super.validateForUpdate()

        // Business rule: Cannot modify paid invoices
        if status == "paid", hasChanges {
            throw ValidationError.cannotModifyPaidInvoice
        }
    }
}
```

#### Business Logic

**Invoice Management:**
```swift
// InvoiceRepository.swift
class InvoiceRepository {
    private let context: NSManagedObjectContext
    private let numberGenerator: InvoiceNumberGenerator

    // Create new invoice (FR-012, FR-013, FR-017, FR-018)
    func createInvoice(for customer: CustomerEntity, company: CompanyEntity, dueDate: Date?) throws -> InvoiceEntity {
        let invoice = InvoiceEntity(context: context)
        invoice.id = UUID()
        invoice.invoiceNumber = try numberGenerator.generateNextInvoiceNumber()
        invoice.customer = customer
        invoice.company = company
        invoice.issueDate = Date() // FR-017: defaults to current date
        invoice.dueDate = dueDate // FR-018
        invoice.subtotal = 0
        invoice.tax = 0
        invoice.total = 0
        invoice.status = "draft"
        invoice.createdAt = Date()
        invoice.updatedAt = Date()

        try context.save() // FR-020: Persist across sessions
        return invoice
    }

    // FR-021: Edit existing invoice
    func updateInvoice(_ invoice: InvoiceEntity, dueDate: Date?, notes: String?) throws {
        invoice.dueDate = dueDate
        invoice.notes = notes
        invoice.updatedAt = Date()

        try context.save()
    }

    // FR-016: Calculate totals from line items
    func recalculateTotals(for invoice: InvoiceEntity) {
        let subtotal = invoice.lineItems?.reduce(Decimal(0)) {
            $0 + ($1.lineTotal)
        } ?? 0

        invoice.subtotal = subtotal
        invoice.total = subtotal + invoice.tax
        invoice.updatedAt = Date()
    }

    // FR-022: Fetch all invoices
    func fetchAllInvoices() throws -> [InvoiceEntity] {
        let request: NSFetchRequest<InvoiceEntity> = InvoiceEntity.fetchRequest()
        request.sortDescriptors = [NSSortDescriptor(key: "issueDate", ascending: false)]
        return try context.fetch(request)
    }

    // FR-023: Check if invoice is overdue
    func updateOverdueStatus(for invoice: InvoiceEntity) {
        guard let dueDate = invoice.dueDate else { return }

        if dueDate < Date() && (invoice.status == "draft" || invoice.status == "sent") {
            invoice.status = "overdue"
            invoice.updatedAt = Date()
        }
    }
}

// InvoiceNumberGenerator.swift
class InvoiceNumberGenerator {
    private let context: NSManagedObjectContext

    // FR-012: Generate unique sequential invoice number
    func generateNextInvoiceNumber() throws -> String {
        return try context.performAndWait {
            // Fetch highest existing invoice number
            let request: NSFetchRequest<InvoiceEntity> = InvoiceEntity.fetchRequest()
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
            let invoiceNumber = String(format: "INV-%d-%04d", year, nextNumber)

            // Verify uniqueness
            let checkRequest: NSFetchRequest<InvoiceEntity> = InvoiceEntity.fetchRequest()
            checkRequest.predicate = NSPredicate(format: "invoiceNumber == %@", invoiceNumber)

            if try context.count(for: checkRequest) > 0 {
                throw InvoiceError.numberCollision
            }

            return invoiceNumber
        }
    }
}
```

---

### 4. LineItemEntity

Represents a single product or service entry on an invoice.

#### Attributes

| Attribute | Type | Optional | Default | Constraints | Description |
|-----------|------|----------|---------|-------------|-------------|
| `id` | UUID | No | UUID() | Unique | Primary identifier |
| `itemDescription` | String | No | - | - | Product/service description (FR-014) |
| `quantity` | Decimal | No | 1.0 | > 0 | Quantity sold (FR-014) |
| `unitPrice` | Decimal | No | 0 | >= 0 | Price per unit (FR-014) |
| `lineTotal` | Decimal | No | 0 | >= 0 | Calculated: quantity × unitPrice (FR-015) |
| `sortOrder` | Int16 | No | 0 | - | Order within invoice |
| `createdAt` | Date | No | Date() | - | Record creation timestamp |

#### Relationships

| Relationship | Destination | Cardinality | Delete Rule | Inverse |
|--------------|-------------|-------------|-------------|---------|
| `invoice` | InvoiceEntity | Many-to-One | **Nullify** | `lineItems` |

**Delete Rule Rationale**: Nullify is standard for child entities; parent (invoice) controls lifecycle via cascade rule on its side.

#### Validation Rules

**Model-Level:**
- `itemDescription`: Required
- `quantity`: Min value 0.01 (must be positive)
- `unitPrice`: Min value 0
- `id`: Unique constraint

**Application-Level:**
```swift
extension LineItemEntity {
    public override func validateForInsert() throws {
        try super.validateForInsert()

        // FR-014: Required fields
        guard let description = itemDescription, !description.trimmingCharacters(in: .whitespaces).isEmpty else {
            throw ValidationError.itemDescriptionRequired
        }

        // FR-014: Quantity must be positive
        if quantity <= 0 {
            throw ValidationError.quantityMustBePositive
        }

        // FR-014: Unit price must be non-negative
        if unitPrice < 0 {
            throw ValidationError.unitPriceMustBeNonNegative
        }
    }
}
```

#### Business Logic

**Line Item Management:**
```swift
// LineItemRepository.swift
class LineItemRepository {
    private let context: NSManagedObjectContext
    private let invoiceRepository: InvoiceRepository

    // FR-014: Add line item to invoice
    func addLineItem(to invoice: InvoiceEntity, description: String, quantity: Decimal, unitPrice: Decimal) throws -> LineItemEntity {
        let lineItem = LineItemEntity(context: context)
        lineItem.id = UUID()
        lineItem.itemDescription = description
        lineItem.quantity = quantity
        lineItem.unitPrice = unitPrice
        lineItem.lineTotal = quantity * unitPrice // FR-015: Calculate subtotal
        lineItem.invoice = invoice
        lineItem.createdAt = Date()

        // Set sort order to maintain insertion order
        let currentCount = invoice.lineItems?.count ?? 0
        lineItem.sortOrder = Int16(currentCount)

        try context.save()

        // FR-016: Recalculate invoice totals
        invoiceRepository.recalculateTotals(for: invoice)
        try context.save()

        return lineItem
    }

    // Update line item and recalculate
    func updateLineItem(_ lineItem: LineItemEntity, description: String, quantity: Decimal, unitPrice: Decimal) throws {
        lineItem.itemDescription = description
        lineItem.quantity = quantity
        lineItem.unitPrice = unitPrice
        lineItem.lineTotal = quantity * unitPrice // FR-015

        try context.save()

        // FR-016: Recalculate invoice totals
        if let invoice = lineItem.invoice {
            invoiceRepository.recalculateTotals(for: invoice)
            try context.save()
        }
    }

    // Delete line item and recalculate
    func deleteLineItem(_ lineItem: LineItemEntity) throws {
        let invoice = lineItem.invoice
        context.delete(lineItem)
        try context.save()

        // FR-016: Recalculate invoice totals
        if let invoice = invoice {
            invoiceRepository.recalculateTotals(for: invoice)
            try context.save()
        }
    }
}
```

---

## Data Type Decisions

### Decimal for Currency

**Usage**: All monetary values (`unitPrice`, `lineTotal`, `subtotal`, `tax`, `total`)

**Rationale**:
- Exact decimal arithmetic without floating-point errors
- Native CoreData support (no transformers needed)
- Precision up to 38 decimal digits
- Bridges seamlessly to NSDecimalNumber

**Implementation**:
```swift
// Calculation example
let quantity = Decimal(5)
let unitPrice = Decimal(string: "19.99")!
let lineTotal = quantity * unitPrice // Exact: 99.95

// Formatting for display
let formatter = NumberFormatter()
formatter.numberStyle = .currency
let formatted = formatter.string(for: lineTotal) // "$99.95"
```

### UUID for IDs

**Usage**: Primary identifiers for all entities

**Rationale**:
- Guaranteed uniqueness without coordination
- Better for distributed systems (future-proof)
- Standard iOS pattern

### Date for Timestamps

**Usage**: `createdAt`, `updatedAt`, `issueDate`, `dueDate`

**Rationale**:
- Native CoreData support
- Timezone-aware via DateFormatter
- Works with NSPredicate for date range queries

---

## Constraints Summary

| Entity | Unique Constraints | Required Attributes | Default Values |
|--------|-------------------|---------------------|----------------|
| Company | id | id, name, createdAt, updatedAt | - |
| Customer | id | id, name, isArchived, createdAt, updatedAt | isArchived: false |
| Invoice | id, invoiceNumber | id, invoiceNumber, issueDate, subtotal, tax, total, status, createdAt, updatedAt | status: "draft", subtotal/tax/total: 0 |
| LineItem | id | id, itemDescription, quantity, unitPrice, lineTotal, sortOrder, createdAt | quantity: 1.0, sortOrder: 0 |

---

## Indexing Strategy

For performance with 500+ invoices and 100+ customers:

| Entity | Indexed Attributes | Rationale |
|--------|-------------------|-----------|
| Customer | name, isArchived | Frequent searches by name, filter by archived status |
| Invoice | invoiceNumber, issueDate, status | Lookup by number, sort by date, filter by status |
| LineItem | invoice (relationship) | Fetch all line items for an invoice |

**Implementation**: Set "Indexed" property in Xcode's CoreData model editor for these attributes.

---

## Fetch Request Examples

### Fetch Active Customers with Invoice Count
```swift
let request: NSFetchRequest<CustomerEntity> = CustomerEntity.fetchRequest()
request.predicate = NSPredicate(format: "isArchived == NO")
request.sortDescriptors = [NSSortDescriptor(key: "name", ascending: true)]

let customers = try context.fetch(request)
for customer in customers {
    let invoiceCount = customer.invoices?.count ?? 0
    print("\(customer.name): \(invoiceCount) invoices")
}
```

### Fetch Overdue Invoices (FR-023)
```swift
let request: NSFetchRequest<InvoiceEntity> = InvoiceEntity.fetchRequest()
request.predicate = NSCompoundPredicate(andPredicateWithSubpredicates: [
    NSPredicate(format: "dueDate < %@", Date() as NSDate),
    NSPredicate(format: "status IN %@", ["draft", "sent", "overdue"])
])
request.sortDescriptors = [NSSortDescriptor(key: "dueDate", ascending: true)]

let overdueInvoices = try context.fetch(request)
```

### Fetch Invoice with Line Items
```swift
let request: NSFetchRequest<InvoiceEntity> = InvoiceEntity.fetchRequest()
request.predicate = NSPredicate(format: "invoiceNumber == %@", "INV-2026-0001")
request.relationshipKeyPathsForPrefetching = ["lineItems", "customer", "company"] // Optimize fetch

if let invoice = try context.fetch(request).first {
    print("Invoice \(invoice.invoiceNumber)")
    for lineItem in invoice.lineItems ?? [] {
        print("  - \(lineItem.itemDescription): \(lineItem.lineTotal)")
    }
}
```

---

## Migration Strategy

### Initial Schema (Version 1)

First release includes all four entities as defined above.

**CoreData Model Version**: SmallInvoice.xcdatamodeld (Version 1)

### Lightweight Migration Support

Enable automatic lightweight migration in CoreDataStack:

```swift
description.setOption(true as NSNumber,
                    forKey: NSMigratePersistentStoresAutomaticallyOption)
description.setOption(true as NSNumber,
                    forKey: NSInferMappingModelAutomaticallyOption)
```

**Lightweight migration handles:**
- Adding new optional attributes
- Adding new entities
- Changing delete rules
- Renaming entities/attributes (with renaming identifiers)

**Requires heavyweight migration:**
- Changing attribute types (e.g., String → Integer)
- Removing attributes with data
- Splitting entities
- Complex data transformations

### Future Schema Changes (Examples)

**Adding Currency Support (Version 2):**
```swift
// Add to InvoiceEntity:
currencyCode: String = "USD" (optional, default USD)

// Lightweight migration: Add as optional attribute with default value
```

**Adding Company Logo (Already planned):**
- `logoData: Binary Data?` already in schema
- No migration needed when user uploads logo (just sets value)

---

## Testing Strategy

### Unit Tests (Data Layer)

1. **Validation Tests**:
   - Test email validation (valid/invalid formats)
   - Test due date validation (before/after issue date)
   - Test required field validation

2. **Calculation Tests**:
   - Test line item total = quantity × unitPrice (FR-015)
   - Test invoice subtotal = sum of line items (FR-016)
   - Test invoice total = subtotal + tax
   - Test decimal precision (no floating-point errors)

3. **Relationship Tests**:
   - Test cascade delete: Deleting invoice deletes line items
   - Test deny delete: Cannot delete customer with invoices
   - Test soft delete: Archiving customer preserves invoices

4. **Invoice Number Tests**:
   - Test sequential generation (FR-012)
   - Test uniqueness constraint
   - Test year-based formatting

### Integration Tests (CoreData Stack)

1. **CRUD Operations**:
   - Create, read, update, delete for each entity
   - Test persistence across app launches

2. **Performance Tests**:
   - Fetch 100 customers (SC-008: no degradation)
   - Fetch 500 invoices (SC-009: no degradation)
   - Query time should be <100ms for typical fetches

3. **Concurrency Tests**:
   - Multiple simultaneous invoice creations
   - Invoice number generation under concurrent load

---

## Summary

This data model provides:

✅ **Complete entity definitions** for Company, Customer, Invoice, LineItem
✅ **Validation rules** at model and application levels
✅ **Relationship integrity** with appropriate delete rules
✅ **Soft-delete pattern** for customers (audit trail preservation)
✅ **Sequential invoice numbering** with uniqueness guarantees
✅ **Decimal precision** for all financial calculations
✅ **Performance optimization** via indexing and fetch strategies
✅ **Migration support** for future schema evolution

All requirements from spec.md (FR-001 through FR-030) are addressed in this data model.

**Next Steps**: Implement CoreData model in Xcode, create repository layer, write unit tests for validation and calculations.
