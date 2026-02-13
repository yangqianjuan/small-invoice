# Feature Specification: Invoice Management System

**Feature Branch**: `001-company-info`
**Created**: 2026-02-13
**Status**: Draft
**Input**: User description: "创建发票功能，用户可以输入自己公司信息、客户信息、项目明细和金额。导出PDF发票。客户管理模块。自己公司管理模块。发票需要有创建日期和过期日期"

## User Scenarios & Testing *(mandatory)*

### User Story 1 - Manage Own Company Information (Priority: P1)

A business owner needs to set up their company profile with basic information that will appear on all invoices they generate. This includes company name, contact details, tax identification numbers, and business address.

**Why this priority**: This is the foundational requirement - users cannot create professional invoices without first establishing their company identity. This forms the basis for all invoice operations.

**Independent Test**: Can be fully tested by creating, viewing, updating, and deleting company profile information. Delivers standalone value as a company profile management tool even without invoice creation.

**Acceptance Scenarios**:

1. **Given** a new user opens the application, **When** they navigate to company settings, **Then** they see an empty company profile form
2. **Given** a user is on the company profile form, **When** they enter company name, address, tax ID, contact email, and phone number and save, **Then** the system stores this information and displays a success confirmation
3. **Given** a user has saved company information, **When** they return to the company profile page, **Then** they see all previously entered information displayed correctly
4. **Given** a user is viewing their company profile, **When** they update any field and save, **Then** the changes are persisted and reflected immediately
5. **Given** a user has entered invalid data (e.g., malformed email), **When** they attempt to save, **Then** they see clear validation error messages indicating which fields need correction

---

### User Story 2 - Manage Customer Information (Priority: P2)

A business owner needs to maintain a directory of customers with their contact and billing information. This allows quick access to customer details when creating invoices without repeatedly entering the same information.

**Why this priority**: Customer management is the second foundational piece. While technically possible to create invoices without a customer database, this feature significantly improves user efficiency and reduces errors. It must exist before invoice creation for the best user experience.

**Independent Test**: Can be tested independently by adding, editing, searching, and deleting customer records. Delivers value as a standalone customer relationship management (CRM) tool.

**Acceptance Scenarios**:

1. **Given** a user is on the customer management page, **When** they click "Add New Customer", **Then** they see a form to enter customer details (name, company, email, phone, address, tax ID)
2. **Given** a user fills in customer information, **When** they save the customer record, **Then** the customer appears in the customer list
3. **Given** multiple customers exist, **When** the user searches by name or company, **Then** only matching customers are displayed
4. **Given** a user views the customer list, **When** they select a customer, **Then** they can view full details and edit or delete the record
5. **Given** a user attempts to delete a customer, **When** they confirm the deletion, **Then** the customer is removed from the system

---

### User Story 3 - Create and Manage Invoices (Priority: P3)

A business owner needs to create invoices for their customers by selecting the customer, adding line items (project details, quantities, prices), and setting invoice dates. Each invoice should have a creation date and an expiration/due date.

**Why this priority**: This is the core business functionality that brings together company and customer information. It depends on P1 and P2 being complete but represents the primary value proposition of the system.

**Independent Test**: Can be tested by creating an invoice with company info, customer info, and line items, then viewing and editing it. Delivers the core business value of invoice generation.

**Acceptance Scenarios**:

1. **Given** a user is on the invoice creation page, **When** they select a customer from their customer list, **Then** the customer's information is auto-filled on the invoice
2. **Given** a user is creating an invoice, **When** they add line items with description, quantity, and unit price, **Then** the system calculates subtotals for each line and a total amount
3. **Given** a user is creating an invoice, **When** they set a creation date and an expiration/due date, **Then** both dates are recorded with the invoice
4. **Given** a user has filled in all invoice details, **When** they save the invoice, **Then** the invoice is stored with a unique invoice number and appears in the invoice list
5. **Given** a user views the invoice list, **When** they select an invoice, **Then** they can view complete details including company info, customer info, all line items, dates, and total amount
6. **Given** a user is viewing an invoice, **When** they edit line items or dates and save, **Then** the changes are persisted and reflected immediately
7. **Given** an invoice expiration date has passed, **When** the user views the invoice list, **Then** expired invoices are visually indicated (e.g., highlighted or marked as overdue)

---

### User Story 4 - Export Invoices as PDF (Priority: P4)

A business owner needs to export completed invoices as professionally formatted PDF documents that can be emailed or printed for customers. The PDF should include all invoice details in a clear, professional layout.

**Why this priority**: While critical for real-world use, PDF export is a delivery mechanism that depends on having invoice data to export. It provides the final polish but can be tested independently once invoices exist.

**Independent Test**: Can be tested by creating an invoice and exporting it to PDF, then verifying the PDF contains all correct information in a readable format. Delivers value as the final output mechanism for sharing invoices with customers.

**Acceptance Scenarios**:

1. **Given** a user is viewing an invoice, **When** they click "Export as PDF", **Then** a PDF file is generated and downloaded to their device
2. **Given** an invoice PDF is generated, **When** the user opens the PDF, **Then** it displays company information at the top (logo if provided, name, address, contact details)
3. **Given** an invoice PDF is generated, **When** the user views the document, **Then** it shows customer information, invoice number, creation date, and expiration/due date clearly
4. **Given** an invoice PDF is generated, **When** the user views the line items, **Then** each item shows description, quantity, unit price, and line total in a table format
5. **Given** an invoice PDF is generated, **When** the user scrolls to the bottom, **Then** they see the total amount due prominently displayed

---

### Edge Cases

- What happens when a user tries to create an invoice without first setting up their company information?
- What happens when a user deletes a customer who has existing invoices?
- How does the system handle invoices with zero line items or zero amounts?
- What happens when an expiration date is set before the creation date?
- How does the system handle very long company names, customer names, or line item descriptions in PDF export?
- What happens if the user's system date/time is incorrect when creating invoices?
- How are partial payments or invoice revisions handled (if at all in this initial version)?

## Requirements *(mandatory)*

### Functional Requirements

**Company Management:**
- **FR-001**: System MUST allow users to create and edit a company profile with fields: company name (required), address, tax identification number, email, phone number
- **FR-002**: System MUST validate that required company fields (company name) are filled before allowing save
- **FR-003**: System MUST validate email format for company and customer email addresses
- **FR-004**: System MUST persist company information across sessions
- **FR-005**: System MUST allow only one company profile per user/account

**Customer Management:**
- **FR-006**: System MUST allow users to add new customer records with fields: customer name (required), company name, email, phone, address, tax ID
- **FR-007**: System MUST allow users to edit existing customer records
- **FR-008**: System MUST allow users to delete customer records
- **FR-009**: System MUST provide a searchable list of all customers
- **FR-010**: System MUST allow filtering customers by name or company
- **FR-011**: System MUST persist customer records across sessions

**Invoice Creation:**
- **FR-012**: System MUST generate unique invoice numbers automatically for each new invoice
- **FR-013**: System MUST allow users to select a customer from the customer list when creating an invoice
- **FR-014**: System MUST allow users to add multiple line items to an invoice, each with: description (required), quantity (required), unit price (required)
- **FR-015**: System MUST automatically calculate line item subtotals (quantity × unit price)
- **FR-016**: System MUST automatically calculate invoice total by summing all line item subtotals
- **FR-017**: System MUST require a creation date for each invoice (defaults to current date)
- **FR-018**: System MUST require an expiration/due date for each invoice
- **FR-019**: System MUST validate that expiration date is not before creation date
- **FR-020**: System MUST allow users to save invoices and persist them across sessions
- **FR-021**: System MUST allow users to edit existing invoices
- **FR-022**: System MUST display a list of all created invoices with basic information (invoice number, customer name, date, total amount)
- **FR-023**: System MUST visually indicate invoices whose expiration date has passed

**PDF Export:**
- **FR-024**: System MUST allow users to export any invoice as a PDF document
- **FR-025**: PDF MUST include company information at the top (name, address, contact details)
- **FR-026**: PDF MUST include customer information
- **FR-027**: PDF MUST display invoice number, creation date, and expiration/due date
- **FR-028**: PDF MUST display all line items in a table format showing description, quantity, unit price, and line total
- **FR-029**: PDF MUST display the total amount due prominently
- **FR-030**: PDF MUST use a professional, readable layout and formatting

### Key Entities

- **Company Profile**: Represents the user's business entity. Attributes include company name, business address, tax identification number, contact email, and phone number. Single instance per user.

- **Customer**: Represents a client or customer of the business. Attributes include customer name, company name (optional), email, phone, address, and tax ID. Multiple customers per user.

- **Invoice**: Represents a billing document. Attributes include unique invoice number, creation date, expiration/due date, reference to customer, reference to company, and collection of line items. Multiple invoices per customer.

- **Line Item**: Represents a single product or service entry on an invoice. Attributes include description, quantity, unit price, and calculated subtotal. Multiple line items per invoice.

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: Users can set up their complete company profile in under 3 minutes
- **SC-002**: Users can add a new customer to the system in under 1 minute
- **SC-003**: Users can create a basic invoice (with company info, customer, and 3 line items) in under 5 minutes
- **SC-004**: Invoice totals are calculated automatically and accurately (100% calculation accuracy)
- **SC-005**: Users can export an invoice as a properly formatted PDF in under 10 seconds
- **SC-006**: Generated PDFs are readable and professional-looking on all common PDF readers (Adobe, Preview, Chrome, etc.)
- **SC-007**: 90% of users successfully create their first invoice within the first session
- **SC-008**: The system handles at least 100 customers per user without performance degradation
- **SC-009**: The system handles at least 500 invoices per user without performance degradation
- **SC-010**: Form validation provides clear error messages, reducing user errors by 70%

## Assumptions *(optional - documenting reasonable defaults)*

- Users have basic computer literacy and can fill out web forms
- Users have authority to represent their company and enter business information
- Invoice numbers follow a simple sequential or unique identifier pattern (specific format not specified)
- Currency formatting follows standard conventions (exact currency and format to be determined by implementation)
- The system is designed for single-user or small business use (not multi-user enterprise scenario)
- Data is stored locally or in a user's cloud account (deployment model not specified)
- Tax calculations are not automatically performed (users enter pre-tax amounts)
- Multiple currencies are not required in initial version
- Invoice templates use a standard professional format (specific branding/customization not required initially)

## Out of Scope *(optional - clarifying boundaries)*

The following are explicitly out of scope for this initial version:

- Payment processing or tracking payment status
- Multi-user access or collaboration features
- Invoice templates with custom branding/logos
- Automatic tax calculations
- Multi-currency support
- Email delivery of invoices directly from the system
- Recurring/subscription invoices
- Inventory management integration
- Time tracking integration
- Detailed financial reporting or analytics
- Invoice versioning or revision history
- Digital signatures on invoices
- Integration with accounting software
