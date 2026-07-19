import 'dart:io';
import 'dart:typed_data';
import 'package:path_provider/path_provider.dart';
import 'package:printing/printing.dart';
import 'package:share_plus/share_plus.dart';
import '../models/invoice.dart';
import '../pdf/invoice_pdf.dart';

/// Handles PDF saving, sharing, and printing.
class PdfService {
  /// Generate PDF bytes from an invoice.
  static Future<Uint8List> generatePdfBytes(Invoice invoice, {String currency = 'USD'}) async {
    final pdf = await InvoicePdf.generate(invoice, currency: currency);
    return pdf.save();
  }

  /// Save PDF to device and return the file path.
  static Future<String> savePdf(Invoice invoice, {String currency = 'USD'}) async {
    final bytes = await generatePdfBytes(invoice, currency: currency);
    final dir = await getApplicationDocumentsDirectory();
    final file = File('${dir.path}/${invoice.invoiceNumber}.pdf');
    await file.writeAsBytes(bytes);
    return file.path;
  }

  /// Share PDF using the device's share options.
  static Future<void> sharePdf(Invoice invoice, {String currency = 'USD'}) async {
    final path = await savePdf(invoice, currency: currency);
    await Share.shareXFiles(
      [XFile(path)],
      subject: 'Invoice ${invoice.invoiceNumber}',
    );
  }

  /// Open the print dialog for the invoice.
  static Future<void> printPdf(Invoice invoice, {String currency = 'USD'}) async {
    final bytes = await generatePdfBytes(invoice, currency: currency);
    await Printing.layoutPdf(onLayout: (_) async => bytes);
  }
}
