import 'package:flutter/material.dart';
import '../models/invoice.dart';
import '../utils/app_colors.dart';

/// A small colored badge showing invoice status (Paid, Unpaid, Overdue).
class StatusBadge extends StatelessWidget {
  final InvoiceStatus status;

  const StatusBadge({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: _backgroundColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        _label,
        style: TextStyle(
          color: _textColor,
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  String get _label {
    switch (status) {
      case InvoiceStatus.paid:
        return 'Paid';
      case InvoiceStatus.unpaid:
        return 'Unpaid';
      case InvoiceStatus.overdue:
        return 'Overdue';
    }
  }

  Color get _textColor {
    switch (status) {
      case InvoiceStatus.paid:
        return AppColors.success;
      case InvoiceStatus.unpaid:
        return AppColors.neutral;
      case InvoiceStatus.overdue:
        return AppColors.warning;
    }
  }

  Color get _backgroundColor {
    switch (status) {
      case InvoiceStatus.paid:
        return AppColors.success.withValues(alpha: 0.1);
      case InvoiceStatus.unpaid:
        return AppColors.neutral.withValues(alpha: 0.1);
      case InvoiceStatus.overdue:
        return AppColors.warning.withValues(alpha: 0.1);
    }
  }
}
