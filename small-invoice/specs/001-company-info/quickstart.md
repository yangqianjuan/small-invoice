# Quickstart Guide: Invoice Management System

**Feature**: 001-company-info
**Date**: 2026-02-13
**Audience**: Developers implementing the invoice management system

This guide helps developers get started with the Small Invoice iOS project, understand the architecture, and follow key patterns and conventions.

---

## Table of Contents

1. [Setup Instructions](#setup-instructions)
2. [Architecture Overview](#architecture-overview)
3. [Project Structure](#project-structure)
4. [Key Patterns & Conventions](#key-patterns--conventions)
5. [How to Run Tests](#how-to-run-tests)
6. [Common Development Tasks](#common-development-tasks)
7. [Troubleshooting](#troubleshooting)

---

## Setup Instructions

### Prerequisites

- **macOS**: 13.0 (Ventura) or later
- **Xcode**: 15.0 or later (includes Swift 5.9+)
- **iOS Deployment Target**: iOS 16.0+
- **Git**: For version control

### Initial Setup

1. **Clone the repository**:
```bash
cd /Users/kate/Desktop/Small\ Invoice/small-invoice
```

2. **Open the project in Xcode**:
```bash
open SmallInvoice.xcodeproj
```

3. **Select a simulator or device**:
   - iPhone 15 Pro (iOS 17) for development
   - iPhone SE (3rd gen, iOS 16) for performance testing

4. **Build and run** (⌘R):
   - First launch will initialize CoreData stack
   - App creates company profile on first run

5. **Run tests** (⌘U):
   - Verify all unit tests pass
   - Check test coverage (⇧⌘9)

### Dependencies

**No external dependencies**. This project uses only native iOS frameworks:
- SwiftUI (UI framework)
- CoreData (local persistence)
- PDFKit (PDF generation)
- Foundation (core utilities)

---

## Architecture Overview

### Layered Architecture

Small Invoice follows a **clean architecture** pattern with clear layer separation per the project constitution:

```
┌─────────────────────────────────────┐
│      Presentation Layer             │  SwiftUI Views
│  (Views + ViewModels)               │  User interaction
└──────────────┬──────────────────────┘
               │
┌──────────────▼──────────────────────┐
│      Business Logic Layer           │  ViewModels + Services
│  (Application Logic)                │  Use cases, validation
└──────────────┬──────────────────────┘
               │
┌──────────────▼──────────────────────┐
│      Data Layer                     │  Repositories
│  (Repositories + CoreData)          │  Data access, persistence
└──────────────┬──────────────────────┘
               │
┌──────────────▼──────────────────────┐
│      CoreData Stack                 │  NSManagedObjectContext
│  (Persistence)                      │  SQLite storage
└─────────────────────────────────────┘
```

**Key Principles**:
1. **Dependency Direction**: Each layer depends only on the layer below
2. **No Layer Skipping**: Views → ViewModels → Repositories → CoreData (no direct CoreData access from Views)
3. **Single Responsibility**: Each class/struct has one clear purpose
4. **Testability**: Each layer can be tested independently

### Data Flow Example

**Creating an Invoice**:
```
User taps "Create Invoice" in InvoiceListView
    ↓
InvoiceFormView presents form
    ↓
User fills in details and taps "Save"
    ↓
InvoiceFormViewModel.saveInvoice() called
    ↓
InvoiceRepository.createInvoice() called
    ↓
CoreData creates InvoiceEntity + relationships
    ↓
Changes saved to persistent store
    ↓
ViewModel updates @Published property
    ↓
SwiftUI re-renders InvoiceListView with new invoice
```

---

## Project Structure

### Directory Layout

```
SmallInvoice/                           # iOS project root
├── SmallInvoice.xcodeproj/             # Xcode project
├── App/
│   ├── SmallInvoiceApp.swift           # App entry point (@main)
│   └── AppCoordinator.swift            # Navigation coordination
├── Features/                            # Feature modules (one per domain)
│   ├── Company/
│   │   ├── Views/
│   │   │   ├── CompanyProfileView.swift
│   │   │   └── CompanyFormView.swift
│   │   ├── ViewModels/
│   │   │   └── CompanyViewModel.swift
│   │   └── Models/
│   │       └── CompanyValidation.swift
│   ├── Customer/                       # FR-006 to FR-011
│   │   ├── Views/
│   │   │   ├── CustomerListView.swift
│   │   │   ├── CustomerDetailView.swift
│   │   │   └── CustomerFormView.swift
│   │   ├── ViewModels/
│   │   │   ├── CustomerListViewModel.swift
│   │   │   └── CustomerDetailViewModel.swift
│   │   └── Models/
│   │       └── CustomerValidation.swift
│   ├── Invoice/                        # FR-012 to FR-023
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
│   └── PDFExport/                      # FR-024 to FR-030
│       ├── Views/
│       │   └── PDFPreviewView.swift
│       ├── Services/
│       │   ├── PDFGenerator.swift
│       │   └── InvoiceLayoutEngine.swift
│       └── Models/
│           └── PDFTemplate.swift
├── Core/                               # Shared infrastructure
│   ├── Data/
│   │   ├── Models/                     # CoreData entities
│   │   │   ├── CompanyEntity+CoreDataClass.swift
│   │   │   ├── CompanyEntity+CoreDataProperties.swift
│   │   │   ├── CustomerEntity+CoreDataClass.swift
│   │   │   ├── CustomerEntity+CoreDataProperties.swift
│   │   │   ├── InvoiceEntity+CoreDataClass.swift
│   │   │   ├── InvoiceEntity+CoreDataProperties.swift
│   │   │   ├── LineItemEntity+CoreDataClass.swift
│   │   │   └── LineItemEntity+CoreDataProperties.swift
│   │   ├── Repositories/               # Data access layer
│   │   │   ├── CompanyRepository.swift
│   │   │   ├── CustomerRepository.swift
│   │   │   └── InvoiceRepository.swift
│   │   ├── CoreDataStack.swift         # Persistence setup
│   │   └── SmallInvoice.xcdatamodeld/  # CoreData model
│   ├── Services/                       # Business services
│   │   ├── ValidationService.swift
│   │   └── InvoiceNumberGenerator.swift
│   ├── Utils/                          # Helpers and extensions
│   │   ├── Extensions/
│   │   │   ├── String+Validation.swift
│   │   │   ├── Decimal+Currency.swift
│   │   │   └── Date+Formatting.swift
│   │   ├── Formatters/
│   │   │   ├── CurrencyFormatter.swift
│   │   │   └── DateFormatter+App.swift
│   │   └── Constants.swift
│   └── Security/
│       └── DataProtection.swift        # iOS Data Protection wrapper
├── Resources/
│   ├── Assets.xcassets/
│   │   ├── AppIcon.appiconset/
│   │   └── Colors/                     # Custom color sets
│   └── Localizable.strings             # English strings
└── Tests/
    ├── SmallInvoiceTests/              # Unit tests
    │   ├── CompanyViewModelTests.swift
    │   ├── CustomerRepositoryTests.swift
    │   ├── InvoiceCalculationsTests.swift
    │   ├── ValidationServiceTests.swift
    │   └── InvoiceNumberGeneratorTests.swift
    ├── SmallInvoiceIntegrationTests/   # Data layer integration
    │   └── CoreDataStackTests.swift
    └── SmallInvoiceUITests/            # UI tests
        └── InvoiceCreationFlowTests.swift
```

### Module Organization

Each **feature module** (Company, Customer, Invoice, PDFExport) is self-contained:
- **Views**: SwiftUI views for this feature only
- **ViewModels**: Business logic and state management
- **Models**: Feature-specific models (validation, calculations)

The **Core** directory contains shared code:
- **Data**: CoreData entities and repositories (data access layer)
- **Services**: Business services used by multiple features
- **Utils**: Reusable utilities (formatters, extensions)
- **Security**: Data protection utilities

---

## Key Patterns & Conventions

### 1. Repository Pattern (Data Access)

**Purpose**: Abstract CoreData operations behind a clean interface

**Example**:
```swift
// Core/Data/Repositories/CustomerRepository.swift
class CustomerRepository {
    private let context: NSManagedObjectContext

    init(context: NSManagedObjectContext) {
        self.context = context
    }

    func createCustomer(name: String, email: String?) throws -> CustomerEntity {
        let customer = CustomerEntity(context: context)
        customer.id = UUID()
        customer.name = name
        customer.email = email
        customer.isArchived = false
        customer.createdAt = Date()
        customer.updatedAt = Date()

        try context.save()
        return customer
    }

    func fetchActiveCustomers() throws -> [CustomerEntity] {
        let request: NSFetchRequest<CustomerEntity> = CustomerEntity.fetchRequest()
        request.predicate = NSPredicate(format: "isArchived == NO")
        request.sortDescriptors = [NSSortDescriptor(key: "name", ascending: true)]
        return try context.fetch(request)
    }
}
```

**Usage in ViewModel**:
```swift
class CustomerListViewModel: ObservableObject {
    @Published var customers: [CustomerEntity] = []
    private let repository: CustomerRepository

    init(repository: CustomerRepository) {
        self.repository = repository
    }

    func loadCustomers() {
        do {
            customers = try repository.fetchActiveCustomers()
        } catch {
            // Handle error
        }
    }
}
```

**Benefits**:
- ViewModels don't directly use CoreData
- Easy to mock repositories for testing
- Centralized data access logic

### 2. ObservableObject ViewModels (State Management)

**Purpose**: Manage feature state and handle user actions

**Example**:
```swift
// Features/Invoice/ViewModels/InvoiceFormViewModel.swift
class InvoiceFormViewModel: ObservableObject {
    @Published var customer: CustomerEntity?
    @Published var lineItems: [LineItem] = []
    @Published var dueDate: Date = Date().addingTimeInterval(30 * 24 * 3600)
    @Published var errorMessage: String?

    private let repository: InvoiceRepository
    private let company: CompanyEntity

    init(company: CompanyEntity, repository: InvoiceRepository) {
        self.company = company
        self.repository = repository
    }

    func addLineItem(description: String, quantity: Decimal, unitPrice: Decimal) {
        let item = LineItem(description: description, quantity: quantity, unitPrice: unitPrice)
        lineItems.append(item)
    }

    func saveInvoice() {
        guard let customer = customer else {
            errorMessage = "Please select a customer"
            return
        }

        do {
            let invoice = try repository.createInvoice(for: customer, company: company, dueDate: dueDate)
            // Add line items...
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
```

**View Usage**:
```swift
struct InvoiceFormView: View {
    @StateObject private var viewModel: InvoiceFormViewModel

    var body: some View {
        Form {
            // Form fields bound to viewModel properties
        }
        .onAppear {
            viewModel.loadData()
        }
    }
}
```

### 3. Dependency Injection

**Purpose**: Pass dependencies explicitly for testability

**Example**:
```swift
// App/SmallInvoiceApp.swift
@main
struct SmallInvoiceApp: App {
    let coreDataStack = CoreDataStack.shared

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(\.managedObjectContext, coreDataStack.viewContext)
        }
    }
}

// Features/Customer/Views/CustomerListView.swift
struct CustomerListView: View {
    @Environment(\.managedObjectContext) private var context
    @StateObject private var viewModel: CustomerListViewModel

    init() {
        let context = // get from environment
        let repository = CustomerRepository(context: context)
        _viewModel = StateObject(wrappedValue: CustomerListViewModel(repository: repository))
    }
}
```

### 4. Decimal for Currency

**Always use `Decimal` for monetary values**:

```swift
// ✅ Correct
let unitPrice = Decimal(string: "19.99")!
let quantity = Decimal(3)
let total = unitPrice * quantity // Exact: 59.97

// ❌ Wrong - causes floating-point errors
let unitPrice = 19.99 // Double
let total = unitPrice * 3 // 59.96999999999999
```

**Formatting for display**:
```swift
// Core/Utils/Formatters/CurrencyFormatter.swift
extension Decimal {
    func currencyFormatted() -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.locale = Locale.current
        return formatter.string(for: self) ?? "$0.00"
    }
}

// Usage in View
Text(invoice.total.currencyFormatted()) // "$59.97"
```

### 5. Error Handling

**Custom error types**:
```swift
// Core/Utils/Errors.swift
enum ValidationError: LocalizedError {
    case customerNameRequired
    case invalidEmailFormat
    case dueDateBeforeIssueDate

    var errorDescription: String? {
        switch self {
        case .customerNameRequired:
            return "Customer name is required"
        case .invalidEmailFormat:
            return "Please enter a valid email address"
        case .dueDateBeforeIssueDate:
            return "Due date cannot be before issue date"
        }
    }
}
```

**Error handling in ViewModels**:
```swift
class CustomerFormViewModel: ObservableObject {
    @Published var errorMessage: String?
    @Published var showingError = false

    func saveCustomer(name: String, email: String?) {
        do {
            try repository.createCustomer(name: name, email: email)
        } catch let error as ValidationError {
            errorMessage = error.localizedDescription
            showingError = true
        } catch {
            errorMessage = "An unexpected error occurred"
            showingError = true
        }
    }
}
```

**Error display in Views**:
```swift
.alert("Error", isPresented: $viewModel.showingError) {
    Button("OK") { }
} message: {
    Text(viewModel.errorMessage ?? "Unknown error")
}
```

### 6. Soft Delete Pattern

**Never hard-delete customers or companies**. Use `isArchived` flag:

```swift
// ✅ Correct - soft delete
func archiveCustomer(_ customer: CustomerEntity) throws {
    customer.isArchived = true
    customer.updatedAt = Date()
    try context.save()
}

// Fetch only active customers
let request: NSFetchRequest<CustomerEntity> = CustomerEntity.fetchRequest()
request.predicate = NSPredicate(format: "isArchived == NO")

// ❌ Wrong - hard delete loses audit trail
context.delete(customer) // Don't do this!
```

---

## How to Run Tests

### Unit Tests (Business Logic)

**Run all tests**: ⌘U

**Run specific test**:
1. Open test file (e.g., `InvoiceCalculationsTests.swift`)
2. Click diamond icon next to test method
3. Or: ⌃⌥⌘U with cursor in test method

**Test Coverage**:
1. Open test navigator (⌘6)
2. Click coverage tab
3. View coverage per file

**Example Unit Test**:
```swift
// Tests/SmallInvoiceTests/InvoiceCalculationsTests.swift
import XCTest
@testable import SmallInvoice

class InvoiceCalculationsTests: XCTestCase {
    func testLineItemSubtotalCalculation() {
        // Given
        let quantity = Decimal(5)
        let unitPrice = Decimal(string: "19.99")!

        // When
        let subtotal = quantity * unitPrice

        // Then
        XCTAssertEqual(subtotal, Decimal(string: "99.95")!)
    }

    func testInvoiceTotalCalculation() {
        // Given
        let lineItem1 = Decimal(string: "99.95")!
        let lineItem2 = Decimal(string: "45.50")!
        let tax = Decimal(string: "12.00")!

        // When
        let subtotal = lineItem1 + lineItem2
        let total = subtotal + tax

        // Then
        XCTAssertEqual(subtotal, Decimal(string: "145.45")!)
        XCTAssertEqual(total, Decimal(string: "157.45")!)
    }
}
```

### Integration Tests (CoreData)

**Purpose**: Test repository operations against in-memory CoreData store

**Example**:
```swift
// Tests/SmallInvoiceIntegrationTests/CoreDataStackTests.swift
class CustomerRepositoryIntegrationTests: XCTestCase {
    var context: NSManagedObjectContext!
    var repository: CustomerRepository!

    override func setUp() {
        super.setUp()

        // Create in-memory store for testing
        let container = NSPersistentContainer(name: "SmallInvoice")
        let description = NSPersistentStoreDescription()
        description.type = NSInMemoryStoreType
        container.persistentStoreDescriptions = [description]

        container.loadPersistentStores { _, error in
            XCTAssertNil(error)
        }

        context = container.viewContext
        repository = CustomerRepository(context: context)
    }

    override func tearDown() {
        context = nil
        repository = nil
        super.tearDown()
    }

    func testCreateAndFetchCustomer() throws {
        // When
        let customer = try repository.createCustomer(name: "Test Customer", email: "test@example.com")
        let customers = try repository.fetchActiveCustomers()

        // Then
        XCTAssertEqual(customers.count, 1)
        XCTAssertEqual(customers.first?.name, "Test Customer")
        XCTAssertEqual(customers.first?.id, customer.id)
    }
}
```

### UI Tests (Critical Flows)

**Run UI tests**: ⌃⌥⌘U (or Product > Test)

**Recording UI tests**:
1. Place cursor in empty test method
2. Click red record button at bottom
3. Interact with app
4. Xcode generates test code

**Example**:
```swift
// Tests/SmallInvoiceUITests/InvoiceCreationFlowTests.swift
class InvoiceCreationFlowTests: XCTestCase {
    func testCreateInvoiceFlow() {
        let app = XCUIApplication()
        app.launch()

        // Navigate to invoice creation
        app.buttons["Create Invoice"].tap()

        // Select customer
        app.pickers["Customer"].tap()
        app.pickerWheels.element.adjust(toPickerWheelValue: "Acme Corp")

        // Add line item
        app.buttons["Add Line Item"].tap()
        app.textFields["Description"].typeText("Consulting Services")
        app.textFields["Quantity"].typeText("5")
        app.textFields["Unit Price"].typeText("150.00")

        // Save invoice
        app.buttons["Save Invoice"].tap()

        // Verify invoice appears in list
        XCTAssertTrue(app.staticTexts["INV-2026-0001"].exists)
    }
}
```

---

## Common Development Tasks

### Adding a New Field to an Entity

**Example**: Add "website" field to Company

1. **Update CoreData model**:
   - Open `SmallInvoice.xcdatamodeld`
   - Select `CompanyEntity`
   - Click "+" under Attributes
   - Name: `website`, Type: `String`, Optional: Yes

2. **Regenerate CoreData classes** (if manual):
   - Editor > Create NSManagedObject Subclass
   - Or use Xcode's automatic code generation

3. **Update Repository**:
```swift
// Core/Data/Repositories/CompanyRepository.swift
func updateCompany(_ company: CompanyEntity, website: String?) throws {
    company.website = website // New field
    company.updatedAt = Date()
    try context.save()
}
```

4. **Update ViewModel**:
```swift
// Features/Company/ViewModels/CompanyViewModel.swift
@Published var website: String = ""

func saveCompany() {
    try? repository.updateCompany(company, website: website)
}
```

5. **Update View**:
```swift
// Features/Company/Views/CompanyFormView.swift
TextField("Website", text: $viewModel.website)
    .keyboardType(.URL)
    .autocapitalization(.none)
```

6. **Update Tests**:
```swift
// Tests/SmallInvoiceTests/CompanyViewModelTests.swift
func testSaveCompanyWithWebsite() {
    viewModel.website = "https://example.com"
    viewModel.saveCompany()
    XCTAssertEqual(company.website, "https://example.com")
}
```

7. **Enable lightweight migration** (already configured in CoreDataStack):
   - CoreData automatically handles adding optional attributes

### Creating a New View

**Example**: Create CustomerDetailView

1. **Create SwiftUI file**:
   - Right-click `Features/Customer/Views`
   - New File > SwiftUI View
   - Name: `CustomerDetailView.swift`

2. **Implement view**:
```swift
// Features/Customer/Views/CustomerDetailView.swift
import SwiftUI

struct CustomerDetailView: View {
    @ObservedObject var viewModel: CustomerDetailViewModel

    var body: some View {
        List {
            Section("Contact Information") {
                LabeledContent("Name", value: viewModel.customer.name ?? "")
                LabeledContent("Email", value: viewModel.customer.email ?? "—")
                LabeledContent("Phone", value: viewModel.customer.phone ?? "—")
            }

            Section("Invoices") {
                ForEach(viewModel.invoices) { invoice in
                    NavigationLink(destination: InvoiceDetailView(invoice: invoice)) {
                        InvoiceRowView(invoice: invoice)
                    }
                }
            }
        }
        .navigationTitle(viewModel.customer.name ?? "Customer")
        .navigationBarTitleDisplayMode(.inline)
    }
}

#Preview {
    NavigationStack {
        CustomerDetailView(viewModel: CustomerDetailViewModel(customer: sampleCustomer))
    }
}
```

3. **Create ViewModel**:
```swift
// Features/Customer/ViewModels/CustomerDetailViewModel.swift
class CustomerDetailViewModel: ObservableObject {
    @Published var customer: CustomerEntity
    @Published var invoices: [InvoiceEntity] = []

    init(customer: CustomerEntity) {
        self.customer = customer
        loadInvoices()
    }

    private func loadInvoices() {
        invoices = customer.invoices?.sorted(by: { $0.issueDate > $1.issueDate }) ?? []
    }
}
```

4. **Add navigation**:
```swift
// Features/Customer/Views/CustomerListView.swift
NavigationLink(destination: CustomerDetailView(viewModel: CustomerDetailViewModel(customer: customer))) {
    CustomerRowView(customer: customer)
}
```

### Adding Validation Logic

**Example**: Validate phone number format

1. **Create validation extension**:
```swift
// Core/Utils/Extensions/String+Validation.swift
extension String {
    var isValidPhoneNumber: Bool {
        let phoneRegex = "^[0-9\\s\\-\\(\\)\\+]{10,}$"
        let phonePredicate = NSPredicate(format: "SELF MATCHES %@", phoneRegex)
        return phonePredicate.evaluate(with: self)
    }
}
```

2. **Add CoreData validation**:
```swift
// Core/Data/Models/CustomerEntity+CoreDataClass.swift
extension CustomerEntity {
    public override func validatePhone(_ value: AutoreleasingUnsafeMutablePointer<AnyObject?>) throws {
        try super.validatePhone(value)

        if let phone = value.pointee as? String, !phone.isEmpty {
            if !phone.isValidPhoneNumber {
                throw ValidationError.invalidPhoneFormat
            }
        }
    }
}
```

3. **Test validation**:
```swift
// Tests/SmallInvoiceTests/ValidationServiceTests.swift
func testValidPhoneNumber() {
    XCTAssertTrue("(555) 123-4567".isValidPhoneNumber)
    XCTAssertTrue("+1 555 123 4567".isValidPhoneNumber)
    XCTAssertFalse("invalid".isValidPhoneNumber)
    XCTAssertFalse("123".isValidPhoneNumber)
}
```

---

## Troubleshooting

### CoreData: Cannot find model

**Problem**: App crashes with "Failed to load persistent stores"

**Solution**:
1. Verify `.xcdatamodeld` file is included in target
2. Check target membership (File Inspector > Target Membership)
3. Ensure model name matches `NSPersistentContainer(name: "SmallInvoice")`

### CoreData: Migration failed

**Problem**: Schema changes cause migration errors

**Solution**:
1. For development: Delete app from simulator and reinstall
2. For production: Create new model version (Editor > Add Model Version)
3. Verify lightweight migration options are enabled in CoreDataStack

### UI not updating after data changes

**Problem**: Changes in CoreData not reflected in SwiftUI views

**Solution**:
1. Ensure ViewModel uses `@Published` properties
2. Verify ViewModel conforms to `ObservableObject`
3. Use `@StateObject` for ViewModel ownership in View
4. Check that CoreData context merges changes: `automaticallyMergesChangesFromParent = true`

### Decimal calculation precision issues

**Problem**: Currency calculations don't match expectations

**Solution**:
1. Always initialize Decimal from String: `Decimal(string: "19.99")!`
2. Never use Double literals: `let price = Decimal(19.99)` ← WRONG
3. Round explicitly at display time using `NSDecimalRound`

### PDF generation is slow

**Problem**: Exporting PDF takes more than 10 seconds

**Solution**:
1. Profile with Instruments (Time Profiler)
2. Optimize image drawing (scale down large images before rendering)
3. Cache attributed string sizing calculations
4. Consider background threading for PDF generation (but present on main thread)

### Tests failing with "No such file or directory"

**Problem**: Unit tests can't find test data files

**Solution**:
1. Add test data files to test target (not app target)
2. Load test data via Bundle: `Bundle(for: type(of: self)).url(forResource:withExtension:)`

---

## Additional Resources

### Documentation

- **Feature Spec**: [spec.md](./spec.md) - Product requirements
- **Research**: [research.md](./research.md) - Technical decisions
- **Data Model**: [data-model.md](./data-model.md) - CoreData schema
- **Project Constitution**: [.specify/memory/constitution.md](../../.specify/memory/constitution.md) - Architecture principles

### Apple Documentation

- [SwiftUI Documentation](https://developer.apple.com/documentation/swiftui)
- [CoreData Programming Guide](https://developer.apple.com/library/archive/documentation/Cocoa/Conceptual/CoreData/)
- [PDFKit Documentation](https://developer.apple.com/documentation/pdfkit)
- [Human Interface Guidelines](https://developer.apple.com/design/human-interface-guidelines/)

### Getting Help

- Check project documentation first
- Review constitution for architecture questions
- Search Apple Developer Forums
- Consult data-model.md for CoreData questions

---

## Summary

You should now be able to:

✅ Set up the project and run it
✅ Understand the layered architecture
✅ Navigate the project structure
✅ Follow key patterns (Repository, ViewModel, Decimal, Soft Delete)
✅ Run and write tests
✅ Perform common development tasks (add fields, create views, add validation)
✅ Troubleshoot common issues

**Next Step**: Review [tasks.md](./tasks.md) for the implementation task breakdown (generated via `/speckit.tasks`).
