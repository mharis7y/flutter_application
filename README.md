# Flutter Invoice Generator App

A professional, offline-first Flutter application designed to enable users to create, manage, and export professional invoices. Built using a modern Material Design UI with a polished navy and steel-blue color palette, the app features clean navigation, robust validation, local database support, and PDF invoice generation/sharing.

## Features

- **Dashboard**: Get an overview of total invoices, paid vs. unpaid status, and total revenue alongside recent invoices.
- **Invoice Management**: Create, edit, delete, and duplicate invoices. Easily mark invoices as *Paid*, *Unpaid*, or *Overdue*.
- **Customer & Business Info**: Store and configure business/customer details (Name, Address, Email, Phone Number).
- **Flexible Items**: Add multiple products or services with custom quantities, unit prices, and optional discounts.
- **Automatic Calculations**: Auto-calculates subtotal, tax rates, discounts, and the grand total dynamically.
- **Offline Storage**: Secure local storage using a local database implementation.
- **Export & Share**: Generate PDF invoices and save them locally or share directly via the system share options (WhatsApp, Email, etc.).
- **Global Settings**: Customize company details, upload a logo, set default tax percentages, choose currency symbols, and define invoice number prefixes (e.g., `INV-`).

---

## App Screens & Visuals

Here is a visual walkthrough of the application:

### 1. Dashboard
An overview showing total revenue, invoice counts (Total, Paid, Unpaid), and a list of recent invoices.
![Dashboard](screenshots/Dashboard.png)

### 2. Invoice List
Search and view all generated invoices, filterable by status, and search by customer name or invoice number.
![Invoice List](screenshots/invoiceScreen.png)

### 3. Create / Edit Invoice
A comprehensive, validated form to set dates, invoice number, customer details, and build a list of line items with real-time tax and total calculations.
![Create Invoice](screenshots/newinvoice.png)

### 4. Invoice Details
View detailed invoice summaries, manage item breakdowns, change payment status, duplicate, delete, or initiate sharing.
![Invoice Details](screenshots/invoicedetails.png)

### 5. PDF Preview & Sharing
Rendered PDF template ready to be saved, printed, or shared via standard device options.
![PDF Preview](screenshots/invoice.png)

### 6. Settings
Configure global defaults, business information, base tax rate, currency, and invoice prefix.
![Settings](screenshots/settings.png)

---

## Architecture & Technologies Used

- **Framework**: [Flutter](https://flutter.dev) (Dart)
- **Database**: Local persistence using SQFlite/Hive.
- **PDF Generation**: `pdf` and `printing` packages.
- **State/Utils**: Clean folder structures (`lib/screens`, `lib/widgets`, `lib/models`, `lib/services`, `lib/utils`, `lib/database`, `lib/pdf`).
- **Icons & Theme**: Custom navy-blue (#2B4570) and steel-blue (#568EA6) branding palette.

## Getting Started

To get a local copy up and running, follow these simple steps:

1. Clone the repository:
   ```bash
   git clone <repository-url>
   ```
2. Navigate to the project directory:
   ```bash
   cd invoice-generator-app
   ```
3. Get packages:
   ```bash
   flutter pub get
   ```
4. Run the application:
   ```bash
   flutter run
   ```
