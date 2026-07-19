import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';
import '../models/invoice.dart';
import '../models/settings_model.dart';

/// Handles all local database operations using Hive.
class DatabaseService {
  static const String _invoicesBox = 'invoices';
  static const String _settingsBox = 'settings';
  static const String _settingsKey = 'app_settings';

  static final DatabaseService _instance = DatabaseService._();
  factory DatabaseService() => _instance;
  DatabaseService._();

  final _uuid = const Uuid();

  Box get _invoices => Hive.box(_invoicesBox);
  Box get _settings => Hive.box(_settingsBox);

  // ─── Invoice CRUD ──────────────────────────────────────────────

  /// Get all invoices, sorted by date (newest first).
  List<Invoice> getAllInvoices() {
    final List<Invoice> invoices = [];
    for (final key in _invoices.keys) {
      final data = _invoices.get(key);
      if (data != null) {
        invoices.add(Invoice.fromMap(Map<dynamic, dynamic>.from(data)));
      }
    }
    invoices.sort((a, b) => b.invoiceDate.compareTo(a.invoiceDate));
    return invoices;
  }

  /// Get a single invoice by ID.
  Invoice? getInvoice(String id) {
    final data = _invoices.get(id);
    if (data == null) return null;
    return Invoice.fromMap(Map<dynamic, dynamic>.from(data));
  }

  /// Create a new invoice and return its ID.
  String createInvoice(Invoice invoice) {
    final id = invoice.id.isEmpty ? _uuid.v4() : invoice.id;
    final saved = Invoice(
      id: id,
      invoiceNumber: invoice.invoiceNumber,
      invoiceDate: invoice.invoiceDate,
      dueDate: invoice.dueDate,
      status: invoice.status,
      businessInfo: invoice.businessInfo,
      customerInfo: invoice.customerInfo,
      items: invoice.items,
      notes: invoice.notes,
      taxPercentage: invoice.taxPercentage,
    );
    _invoices.put(id, saved.toMap());
    return id;
  }

  /// Update an existing invoice.
  void updateInvoice(Invoice invoice) {
    _invoices.put(invoice.id, invoice.toMap());
  }

  /// Delete an invoice by ID.
  void deleteInvoice(String id) {
    _invoices.delete(id);
  }

  /// Duplicate an invoice with a new ID and invoice number.
  String duplicateInvoice(String id) {
    final original = getInvoice(id);
    if (original == null) return '';

    final newId = _uuid.v4();
    final newNumber = generateInvoiceNumber();
    final duplicate = Invoice(
      id: newId,
      invoiceNumber: newNumber,
      invoiceDate: DateTime.now(),
      dueDate: DateTime.now().add(const Duration(days: 30)),
      status: InvoiceStatus.unpaid,
      businessInfo: original.businessInfo,
      customerInfo: original.customerInfo,
      items: original.items
          .map((item) => InvoiceItem(
                name: item.name,
                quantity: item.quantity,
                unitPrice: item.unitPrice,
                discount: item.discount,
              ))
          .toList(),
      notes: original.notes,
      taxPercentage: original.taxPercentage,
    );
    _invoices.put(newId, duplicate.toMap());
    return newId;
  }

  // ─── Invoice Number Generation ─────────────────────────────────

  /// Generate the next invoice number based on prefix and existing invoices.
  /// e.g. INV-001, INV-002, etc.
  String generateInvoiceNumber() {
    final settings = getSettings();
    final prefix = settings.invoicePrefix;
    final invoices = getAllInvoices();

    int maxNumber = 0;
    for (final invoice in invoices) {
      final number = invoice.invoiceNumber;
      if (number.startsWith(prefix)) {
        final numPart = number.substring(prefix.length);
        final parsed = int.tryParse(numPart);
        if (parsed != null && parsed > maxNumber) {
          maxNumber = parsed;
        }
      }
    }

    final nextNumber = (maxNumber + 1).toString().padLeft(3, '0');
    return '$prefix$nextNumber';
  }

  // ─── Search ────────────────────────────────────────────────────

  /// Search invoices by invoice number or customer name.
  List<Invoice> searchInvoices(String query) {
    if (query.isEmpty) return getAllInvoices();
    final lower = query.toLowerCase();
    return getAllInvoices().where((invoice) {
      return invoice.invoiceNumber.toLowerCase().contains(lower) ||
          invoice.customerInfo.name.toLowerCase().contains(lower);
    }).toList();
  }

  // ─── Dashboard Stats ──────────────────────────────────────────

  int get totalInvoices => _invoices.length;

  int get paidInvoices => getAllInvoices()
      .where((i) => i.status == InvoiceStatus.paid)
      .length;

  int get unpaidInvoices => getAllInvoices()
      .where((i) => i.status == InvoiceStatus.unpaid)
      .length;

  int get overdueInvoices => getAllInvoices()
      .where((i) => i.status == InvoiceStatus.overdue)
      .length;

  double get totalRevenue => getAllInvoices()
      .where((i) => i.status == InvoiceStatus.paid)
      .fold(0.0, (sum, i) => sum + i.grandTotal);

  /// Get the most recent invoices (for dashboard).
  List<Invoice> getRecentInvoices({int limit = 5}) {
    final all = getAllInvoices();
    return all.take(limit).toList();
  }

  // ─── Settings ──────────────────────────────────────────────────

  /// Get app settings, or defaults if none saved.
  AppSettings getSettings() {
    final data = _settings.get(_settingsKey);
    if (data == null) return AppSettings();
    return AppSettings.fromMap(Map<dynamic, dynamic>.from(data));
  }

  /// Save app settings.
  void saveSettings(AppSettings settings) {
    _settings.put(_settingsKey, settings.toMap());
  }
}
