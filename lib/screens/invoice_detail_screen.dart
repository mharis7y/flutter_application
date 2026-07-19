import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../database/database_service.dart';
import '../models/invoice.dart';
import '../utils/app_colors.dart';
import '../widgets/status_badge.dart';
import '../services/pdf_service.dart';
import 'create_invoice_screen.dart';

/// Displays a full invoice preview with actions: edit, delete, duplicate, change status.
class InvoiceDetailScreen extends StatefulWidget {
  final String invoiceId;

  const InvoiceDetailScreen({super.key, required this.invoiceId});

  @override
  State<InvoiceDetailScreen> createState() => _InvoiceDetailScreenState();
}

class _InvoiceDetailScreenState extends State<InvoiceDetailScreen> {
  final _db = DatabaseService();

  Invoice? get _invoice => _db.getInvoice(widget.invoiceId);

  @override
  Widget build(BuildContext context) {
    final invoice = _invoice;
    if (invoice == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Invoice')),
        body: const Center(child: Text('Invoice not found')),
      );
    }

    final settings = _db.getSettings();
    final currencySymbol = _currencySymbol(settings.currency);
    final dateFormat = DateFormat('dd MMM yyyy');

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(invoice.invoiceNumber),
        actions: [
          PopupMenuButton<String>(
            onSelected: (action) => _handleAction(action, invoice),
            itemBuilder: (_) => [
              const PopupMenuItem(value: 'edit', child: Text('Edit')),
              const PopupMenuItem(value: 'duplicate', child: Text('Duplicate')),
              const PopupMenuItem(
                value: 'delete',
                child: Text('Delete', style: TextStyle(color: AppColors.warning)),
              ),
            ],
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Status & dates row
            _card([
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  StatusBadge(status: invoice.status),
                  _statusChanger(invoice),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _labelValue('Invoice Date', dateFormat.format(invoice.invoiceDate)),
                  _labelValue('Due Date', dateFormat.format(invoice.dueDate)),
                ],
              ),
            ]),
            const SizedBox(height: 16),

            // Business info
            _sectionTitle('From'),
            _card([
              Text(
                invoice.businessInfo.companyName,
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 16,
                  color: AppColors.textPrimary,
                ),
              ),
              if (invoice.businessInfo.address.isNotEmpty)
                _infoRow(Icons.location_on_outlined, invoice.businessInfo.address),
              if (invoice.businessInfo.email.isNotEmpty)
                _infoRow(Icons.email_outlined, invoice.businessInfo.email),
              if (invoice.businessInfo.phone.isNotEmpty)
                _infoRow(Icons.phone_outlined, invoice.businessInfo.phone),
            ]),
            const SizedBox(height: 16),

            // Customer info
            _sectionTitle('Bill To'),
            _card([
              Text(
                invoice.customerInfo.name,
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 16,
                  color: AppColors.textPrimary,
                ),
              ),
              if (invoice.customerInfo.address.isNotEmpty)
                _infoRow(Icons.location_on_outlined, invoice.customerInfo.address),
              if (invoice.customerInfo.email.isNotEmpty)
                _infoRow(Icons.email_outlined, invoice.customerInfo.email),
              if (invoice.customerInfo.phone.isNotEmpty)
                _infoRow(Icons.phone_outlined, invoice.customerInfo.phone),
            ]),
            const SizedBox(height: 16),

            // Items table
            _sectionTitle('Items'),
            _card([
              // Header
              Row(
                children: const [
                  Expanded(flex: 3, child: Text('Item', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12, color: AppColors.textSecondary))),
                  Expanded(flex: 1, child: Text('Qty', textAlign: TextAlign.center, style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12, color: AppColors.textSecondary))),
                  Expanded(flex: 2, child: Text('Price', textAlign: TextAlign.right, style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12, color: AppColors.textSecondary))),
                  Expanded(flex: 2, child: Text('Total', textAlign: TextAlign.right, style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12, color: AppColors.textSecondary))),
                ],
              ),
              const Divider(height: 16),
              // Rows
              ...invoice.items.map((item) => Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Row(
                      children: [
                        Expanded(
                          flex: 3,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(item.name, style: const TextStyle(fontSize: 14)),
                              if (item.discount > 0)
                                Text(
                                  '${item.discount.toStringAsFixed(1)}% off',
                                  style: TextStyle(fontSize: 11, color: AppColors.success),
                                ),
                            ],
                          ),
                        ),
                        Expanded(flex: 1, child: Text('${item.quantity}', textAlign: TextAlign.center, style: const TextStyle(fontSize: 14))),
                        Expanded(flex: 2, child: Text('$currencySymbol${item.unitPrice.toStringAsFixed(2)}', textAlign: TextAlign.right, style: const TextStyle(fontSize: 14))),
                        Expanded(flex: 2, child: Text('$currencySymbol${item.total.toStringAsFixed(2)}', textAlign: TextAlign.right, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500))),
                      ],
                    ),
                  )),
              const Divider(height: 24),
              // Totals
              _totalRow('Subtotal', '$currencySymbol${invoice.subtotal.toStringAsFixed(2)}'),
              const SizedBox(height: 4),
              _totalRow('Tax (${invoice.taxPercentage.toStringAsFixed(1)}%)', '$currencySymbol${invoice.taxAmount.toStringAsFixed(2)}'),
              const Divider(height: 16),
              _totalRow(
                'Grand Total',
                '$currencySymbol${invoice.grandTotal.toStringAsFixed(2)}',
                isBold: true,
                fontSize: 18,
              ),
            ]),

            // Notes
            if (invoice.notes.isNotEmpty) ...[
              const SizedBox(height: 16),
              _sectionTitle('Notes'),
              _card([
                Text(
                  invoice.notes,
                  style: TextStyle(fontSize: 14, color: AppColors.textSecondary),
                ),
              ]),
            ],

            const SizedBox(height: 24),

            // Action buttons
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _handleAction('edit', invoice),
                    icon: const Icon(Icons.edit_outlined, size: 18),
                    label: const Text('Edit'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () => _sharePdf(invoice),
                    icon: const Icon(Icons.share, size: 18),
                    label: const Text('Share'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _printPdf(invoice),
                    icon: const Icon(Icons.print_outlined, size: 18),
                    label: const Text('Print'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _savePdf(invoice),
                    icon: const Icon(Icons.download_outlined, size: 18),
                    label: const Text('Save PDF'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  // ─── Widgets ───────────────────────────────────────────────────

  Widget _sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          color: AppColors.primary,
        ),
      ),
    );
  }

  Widget _card(List<Widget> children) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: children,
      ),
    );
  }

  Widget _labelValue(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
        const SizedBox(height: 2),
        Text(value, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
      ],
    );
  }

  Widget _infoRow(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Row(
        children: [
          Icon(icon, size: 16, color: AppColors.secondary),
          const SizedBox(width: 8),
          Expanded(child: Text(text, style: const TextStyle(fontSize: 13))),
        ],
      ),
    );
  }

  Widget _totalRow(String label, String value,
      {bool isBold = false, double fontSize = 14}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: TextStyle(fontSize: fontSize, fontWeight: isBold ? FontWeight.bold : FontWeight.normal)),
        Text(value, style: TextStyle(fontSize: fontSize, fontWeight: isBold ? FontWeight.bold : FontWeight.normal, color: isBold ? AppColors.primary : null)),
      ],
    );
  }

  Widget _statusChanger(Invoice invoice) {
    return PopupMenuButton<InvoiceStatus>(
      onSelected: (status) {
        invoice.status = status;
        _db.updateInvoice(invoice);
        setState(() {});
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          border: Border.all(color: AppColors.divider),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: const [
            Icon(Icons.swap_horiz, size: 16, color: AppColors.secondary),
            SizedBox(width: 4),
            Text('Change Status', style: TextStyle(fontSize: 12, color: AppColors.secondary)),
          ],
        ),
      ),
      itemBuilder: (_) => InvoiceStatus.values.map((s) {
        return PopupMenuItem(
          value: s,
          child: Text(s.name[0].toUpperCase() + s.name.substring(1)),
        );
      }).toList(),
    );
  }

  // ─── Actions ───────────────────────────────────────────────────

  void _handleAction(String action, Invoice invoice) async {
    switch (action) {
      case 'edit':
        await Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => CreateInvoiceScreen(invoiceId: invoice.id),
          ),
        );
        setState(() {});
        break;
      case 'duplicate':
        final newId = _db.duplicateInvoice(invoice.id);
        if (newId.isNotEmpty) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Invoice duplicated'),
              backgroundColor: AppColors.success,
            ),
          );
          Navigator.pop(context); // Go back to list
        }
        break;
      case 'delete':
        _confirmDelete(invoice);
        break;
    }
  }

  void _confirmDelete(Invoice invoice) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Invoice'),
        content: Text('Are you sure you want to delete ${invoice.invoiceNumber}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              _db.deleteInvoice(invoice.id);
              Navigator.pop(ctx); // Close dialog
              Navigator.pop(context); // Go back to list
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Invoice deleted'),
                  backgroundColor: AppColors.warning,
                ),
              );
            },
            child: const Text('Delete', style: TextStyle(color: AppColors.warning)),
          ),
        ],
      ),
    );
  }

  String _currencySymbol(String currency) {
    switch (currency) {
      case 'USD':
        return '\$';
      case 'EUR':
        return '€';
      case 'GBP':
        return '£';
      case 'PKR':
        return 'Rs ';
      case 'INR':
        return '₹';
      default:
        return '\$';
    }
  }

  // ─── PDF Actions ───────────────────────────────────────────────

  void _sharePdf(Invoice invoice) async {
    final settings = _db.getSettings();
    try {
      await PdfService.sharePdf(invoice, currency: settings.currency);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error sharing PDF: $e')),
        );
      }
    }
  }

  void _printPdf(Invoice invoice) async {
    final settings = _db.getSettings();
    try {
      await PdfService.printPdf(invoice, currency: settings.currency);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error printing PDF: $e')),
        );
      }
    }
  }

  void _savePdf(Invoice invoice) async {
    final settings = _db.getSettings();
    try {
      final path = await PdfService.savePdf(invoice, currency: settings.currency);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('PDF saved: $path'),
            backgroundColor: AppColors.success,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error saving PDF: $e')),
        );
      }
    }
  }
}
