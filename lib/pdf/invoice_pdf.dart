import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import '../models/invoice.dart';

/// Generates a professional PDF document from an Invoice.
class InvoicePdf {
  static Future<pw.Document> generate(Invoice invoice, {String currency = 'USD'}) async {
    final pdf = pw.Document();
    final currencySymbol = _currencySymbol(currency);

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(40),
        build: (context) => [
          _buildHeader(invoice),
          pw.SizedBox(height: 20),
          _buildInfoSection(invoice),
          pw.SizedBox(height: 20),
          _buildItemsTable(invoice, currencySymbol),
          pw.SizedBox(height: 16),
          _buildTotals(invoice, currencySymbol),
          if (invoice.notes.isNotEmpty) ...[
            pw.SizedBox(height: 24),
            _buildNotes(invoice),
          ],
        ],
        footer: (context) => _buildFooter(invoice),
      ),
    );

    return pdf;
  }

  static pw.Widget _buildHeader(Invoice invoice) {
    return pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text(
              'INVOICE',
              style: pw.TextStyle(
                fontSize: 32,
                fontWeight: pw.FontWeight.bold,
                color: PdfColor.fromHex('#2B4570'),
              ),
            ),
            pw.SizedBox(height: 4),
            pw.Text(
              invoice.invoiceNumber,
              style: pw.TextStyle(
                fontSize: 16,
                color: PdfColor.fromHex('#568EA6'),
              ),
            ),
          ],
        ),
        pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.end,
          children: [
            _headerDetail('Date', _formatDate(invoice.invoiceDate)),
            pw.SizedBox(height: 4),
            _headerDetail('Due Date', _formatDate(invoice.dueDate)),
            pw.SizedBox(height: 4),
            _headerDetail('Status', invoice.statusLabel),
          ],
        ),
      ],
    );
  }

  static pw.Widget _headerDetail(String label, String value) {
    return pw.Row(
      children: [
        pw.Text('$label: ',
            style: pw.TextStyle(
                fontSize: 10, color: PdfColor.fromHex('#9AA5B1'))),
        pw.Text(value,
            style: pw.TextStyle(
                fontSize: 10, fontWeight: pw.FontWeight.bold)),
      ],
    );
  }

  static pw.Widget _buildInfoSection(Invoice invoice) {
    return pw.Row(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Expanded(
          child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text('From',
                  style: pw.TextStyle(
                      fontSize: 10,
                      color: PdfColor.fromHex('#9AA5B1'),
                      fontWeight: pw.FontWeight.bold)),
              pw.SizedBox(height: 4),
              pw.Text(invoice.businessInfo.companyName,
                  style: pw.TextStyle(
                      fontSize: 14, fontWeight: pw.FontWeight.bold)),
              if (invoice.businessInfo.address.isNotEmpty)
                pw.Text(invoice.businessInfo.address,
                    style: const pw.TextStyle(fontSize: 10)),
              if (invoice.businessInfo.email.isNotEmpty)
                pw.Text(invoice.businessInfo.email,
                    style: const pw.TextStyle(fontSize: 10)),
              if (invoice.businessInfo.phone.isNotEmpty)
                pw.Text(invoice.businessInfo.phone,
                    style: const pw.TextStyle(fontSize: 10)),
            ],
          ),
        ),
        pw.SizedBox(width: 40),
        pw.Expanded(
          child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text('Bill To',
                  style: pw.TextStyle(
                      fontSize: 10,
                      color: PdfColor.fromHex('#9AA5B1'),
                      fontWeight: pw.FontWeight.bold)),
              pw.SizedBox(height: 4),
              pw.Text(invoice.customerInfo.name,
                  style: pw.TextStyle(
                      fontSize: 14, fontWeight: pw.FontWeight.bold)),
              if (invoice.customerInfo.address.isNotEmpty)
                pw.Text(invoice.customerInfo.address,
                    style: const pw.TextStyle(fontSize: 10)),
              if (invoice.customerInfo.email.isNotEmpty)
                pw.Text(invoice.customerInfo.email,
                    style: const pw.TextStyle(fontSize: 10)),
              if (invoice.customerInfo.phone.isNotEmpty)
                pw.Text(invoice.customerInfo.phone,
                    style: const pw.TextStyle(fontSize: 10)),
            ],
          ),
        ),
      ],
    );
  }

  static pw.Widget _buildItemsTable(Invoice invoice, String currencySymbol) {
    final headers = ['Item', 'Qty', 'Unit Price', 'Discount', 'Total'];

    return pw.TableHelper.fromTextArray(
      headers: headers,
      data: invoice.items.map((item) => [
        item.name,
        '${item.quantity}',
        '$currencySymbol${item.unitPrice.toStringAsFixed(2)}',
        item.discount > 0 ? '${item.discount.toStringAsFixed(1)}%' : '-',
        '$currencySymbol${item.total.toStringAsFixed(2)}',
      ]).toList(),
      headerStyle: pw.TextStyle(
        fontWeight: pw.FontWeight.bold,
        fontSize: 10,
        color: PdfColors.white,
      ),
      headerDecoration: const pw.BoxDecoration(
        color: PdfColor.fromInt(0xFF2B4570),
      ),
      headerAlignment: pw.Alignment.centerLeft,
      cellStyle: const pw.TextStyle(fontSize: 10),
      cellPadding: const pw.EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      cellAlignment: pw.Alignment.centerLeft,
      border: pw.TableBorder.all(color: PdfColor.fromHex('#E2E8F0'), width: 0.5),
    );
  }

  static pw.Widget _buildTotals(Invoice invoice, String currencySymbol) {
    return pw.Container(
      alignment: pw.Alignment.centerRight,
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.end,
        children: [
          _totalLine('Subtotal', '$currencySymbol${invoice.subtotal.toStringAsFixed(2)}'),
          pw.SizedBox(height: 4),
          _totalLine('Tax (${invoice.taxPercentage.toStringAsFixed(1)}%)',
              '$currencySymbol${invoice.taxAmount.toStringAsFixed(2)}'),
          pw.Divider(color: PdfColor.fromHex('#2B4570')),
          pw.SizedBox(height: 4),
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.end,
            children: [
              pw.Text('Grand Total  ',
                  style: pw.TextStyle(
                      fontSize: 14, fontWeight: pw.FontWeight.bold)),
              pw.Text(
                '$currencySymbol${invoice.grandTotal.toStringAsFixed(2)}',
                style: pw.TextStyle(
                  fontSize: 16,
                  fontWeight: pw.FontWeight.bold,
                  color: PdfColor.fromHex('#2B4570'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  static pw.Widget _totalLine(String label, String value) {
    return pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.end,
      children: [
        pw.Text('$label  ', style: const pw.TextStyle(fontSize: 10)),
        pw.SizedBox(width: 60, child: pw.Text(value,
            textAlign: pw.TextAlign.right,
            style: const pw.TextStyle(fontSize: 10))),
      ],
    );
  }

  static pw.Widget _buildNotes(Invoice invoice) {
    return pw.Container(
      padding: const pw.EdgeInsets.all(12),
      decoration: pw.BoxDecoration(
        color: PdfColor.fromHex('#F7F9FB'),
        borderRadius: const pw.BorderRadius.all(pw.Radius.circular(4)),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text('Notes',
              style: pw.TextStyle(
                  fontSize: 10,
                  fontWeight: pw.FontWeight.bold,
                  color: PdfColor.fromHex('#2B4570'))),
          pw.SizedBox(height: 4),
          pw.Text(invoice.notes, style: const pw.TextStyle(fontSize: 10)),
        ],
      ),
    );
  }

  static pw.Widget _buildFooter(Invoice invoice) {
    return pw.Container(
      alignment: pw.Alignment.center,
      margin: const pw.EdgeInsets.only(top: 10),
      child: pw.Text(
        'Thank you for your business!',
        style: pw.TextStyle(
          fontSize: 10,
          color: PdfColor.fromHex('#9AA5B1'),
          fontStyle: pw.FontStyle.italic,
        ),
      ),
    );
  }

  static String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
  }

  static String _currencySymbol(String currency) {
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
}
