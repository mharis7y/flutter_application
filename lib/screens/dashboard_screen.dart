import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../database/database_service.dart';
import '../models/invoice.dart';
import '../utils/app_colors.dart';
import '../widgets/stat_card.dart';
import '../widgets/invoice_card.dart';

/// Dashboard screen — shows stats and recent invoices.
class DashboardScreen extends StatefulWidget {
  final VoidCallback? onNavigateToInvoices;

  const DashboardScreen({super.key, this.onNavigateToInvoices});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final _db = DatabaseService();

  @override
  Widget build(BuildContext context) {
    final settings = _db.getSettings();
    final currency = settings.currency;
    final currencyFormat = NumberFormat.currency(
      symbol: _currencySymbol(currency),
      decimalDigits: 2,
    );

    final recentInvoices = _db.getRecentInvoices();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Dashboard'),
      ),
      body: RefreshIndicator(
        onRefresh: () async => setState(() {}),
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Greeting
              Text(
                'Overview',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 4),
              Text(
                'Your invoice summary at a glance',
                style: TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 20),

              // Stats grid
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 14,
                crossAxisSpacing: 14,
                childAspectRatio: 1.4,
                children: [
                  StatCard(
                    label: 'Total Invoices',
                    value: '${_db.totalInvoices}',
                    icon: Icons.receipt_long,
                    color: AppColors.primary,
                  ),
                  StatCard(
                    label: 'Total Revenue',
                    value: currencyFormat.format(_db.totalRevenue),
                    icon: Icons.account_balance_wallet,
                    color: AppColors.success,
                  ),
                  StatCard(
                    label: 'Paid',
                    value: '${_db.paidInvoices}',
                    icon: Icons.check_circle_outline,
                    color: AppColors.success,
                  ),
                  StatCard(
                    label: 'Unpaid',
                    value: '${_db.unpaidInvoices}',
                    icon: Icons.pending_outlined,
                    color: AppColors.neutral,
                  ),
                ],
              ),

              const SizedBox(height: 28),

              // Recent invoices header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Recent Invoices',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  if (recentInvoices.isNotEmpty)
                    TextButton(
                      onPressed: widget.onNavigateToInvoices,
                      child: const Text('View All'),
                    ),
                ],
              ),
              const SizedBox(height: 12),

              // Recent invoices list or empty state
              if (recentInvoices.isEmpty) _buildEmptyState(context),

              if (recentInvoices.isNotEmpty)
                ...recentInvoices.map(
                  (invoice) => InvoiceCard(
                    invoice: invoice,
                    currency: currency,
                    onTap: () => _onInvoiceTap(invoice),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 48, horizontal: 24),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        children: [
          Icon(
            Icons.receipt_long_outlined,
            size: 64,
            color: AppColors.neutral.withValues(alpha: 0.5),
          ),
          const SizedBox(height: 16),
          const Text(
            'No invoices yet',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Create your first invoice to get started!',
            style: TextStyle(
              fontSize: 14,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  void _onInvoiceTap(Invoice invoice) {
    // Will navigate to invoice detail in Phase 6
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
}
