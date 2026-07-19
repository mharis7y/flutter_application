import 'package:flutter/material.dart';
import '../database/database_service.dart';
import '../models/invoice.dart';
import '../utils/app_colors.dart';
import '../widgets/invoice_card.dart';
import 'create_invoice_screen.dart';
import 'invoice_detail_screen.dart';

/// Lists all invoices with search, delete, duplicate, and status actions.
class InvoiceListScreen extends StatefulWidget {
  const InvoiceListScreen({super.key});

  @override
  State<InvoiceListScreen> createState() => _InvoiceListScreenState();
}

class _InvoiceListScreenState extends State<InvoiceListScreen> {
  final _db = DatabaseService();
  String _searchQuery = '';
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<Invoice> get _filteredInvoices => _db.searchInvoices(_searchQuery);

  @override
  Widget build(BuildContext context) {
    final settings = _db.getSettings();
    final invoices = _filteredInvoices;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Invoices')),
      body: Column(
        children: [
          // Search bar
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
            child: TextField(
              controller: _searchController,
              onChanged: (value) => setState(() => _searchQuery = value),
              decoration: InputDecoration(
                hintText: 'Search by invoice # or customer...',
                prefixIcon: const Icon(Icons.search, color: AppColors.neutral),
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear, size: 20),
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _searchQuery = '');
                        },
                      )
                    : null,
              ),
            ),
          ),

          // Invoice list
          Expanded(
            child: invoices.isEmpty
                ? _buildEmptyState()
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 8,
                    ),
                    itemCount: invoices.length,
                    itemBuilder: (context, index) {
                      final invoice = invoices[index];
                      return InvoiceCard(
                        invoice: invoice,
                        currency: settings.currency,
                        onTap: () => _openInvoiceDetail(invoice),
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _createNewInvoice,
        icon: const Icon(Icons.add),
        label: const Text('New Invoice'),
      ),
    );
  }

  Widget _buildEmptyState() {
    final isSearch = _searchQuery.isNotEmpty;
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isSearch ? Icons.search_off : Icons.receipt_long_outlined,
            size: 64,
            color: AppColors.neutral.withValues(alpha: 0.5),
          ),
          const SizedBox(height: 16),
          Text(
            isSearch ? 'No invoices found' : 'No invoices yet',
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            isSearch
                ? 'Try a different search term'
                : 'Tap + to create your first invoice',
            style: TextStyle(fontSize: 14, color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }

  void _createNewInvoice() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const CreateInvoiceScreen()),
    );
    setState(() {}); // Refresh list
  }

  void _openInvoiceDetail(Invoice invoice) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => InvoiceDetailScreen(invoiceId: invoice.id),
      ),
    );
    setState(() {}); // Refresh after potential edits/deletes
  }
}
