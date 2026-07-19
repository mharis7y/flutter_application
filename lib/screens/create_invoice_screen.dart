import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';
import '../database/database_service.dart';
import '../models/invoice.dart';
import '../utils/app_colors.dart';

/// Screen for creating or editing an invoice.
class CreateInvoiceScreen extends StatefulWidget {
  /// If provided, we're editing an existing invoice.
  final String? invoiceId;

  const CreateInvoiceScreen({super.key, this.invoiceId});

  @override
  State<CreateInvoiceScreen> createState() => _CreateInvoiceScreenState();
}

class _CreateInvoiceScreenState extends State<CreateInvoiceScreen> {
  final _db = DatabaseService();
  final _formKey = GlobalKey<FormState>();
  final _uuid = const Uuid();

  bool get _isEditing => widget.invoiceId != null;

  // Invoice fields
  late String _invoiceNumber;
  late DateTime _invoiceDate;
  late DateTime _dueDate;
  late double _taxPercentage;

  // Business info controllers
  final _companyNameCtrl = TextEditingController();
  final _companyAddressCtrl = TextEditingController();
  final _companyEmailCtrl = TextEditingController();
  final _companyPhoneCtrl = TextEditingController();

  // Customer info controllers
  final _customerNameCtrl = TextEditingController();
  final _customerAddressCtrl = TextEditingController();
  final _customerEmailCtrl = TextEditingController();
  final _customerPhoneCtrl = TextEditingController();

  // Notes controller
  final _notesCtrl = TextEditingController();

  // Line items
  List<InvoiceItem> _items = [];

  @override
  void initState() {
    super.initState();
    _initFields();
  }

  void _initFields() {
    if (_isEditing) {
      final invoice = _db.getInvoice(widget.invoiceId!);
      if (invoice != null) {
        _invoiceNumber = invoice.invoiceNumber;
        _invoiceDate = invoice.invoiceDate;
        _dueDate = invoice.dueDate;
        _taxPercentage = invoice.taxPercentage;

        _companyNameCtrl.text = invoice.businessInfo.companyName;
        _companyAddressCtrl.text = invoice.businessInfo.address;
        _companyEmailCtrl.text = invoice.businessInfo.email;
        _companyPhoneCtrl.text = invoice.businessInfo.phone;

        _customerNameCtrl.text = invoice.customerInfo.name;
        _customerAddressCtrl.text = invoice.customerInfo.address;
        _customerEmailCtrl.text = invoice.customerInfo.email;
        _customerPhoneCtrl.text = invoice.customerInfo.phone;

        _notesCtrl.text = invoice.notes;
        _items = invoice.items;
      } else {
        _setDefaults();
      }
    } else {
      _setDefaults();
    }
  }

  void _setDefaults() {
    final settings = _db.getSettings();
    _invoiceNumber = _db.generateInvoiceNumber();
    _invoiceDate = DateTime.now();
    _dueDate = DateTime.now().add(const Duration(days: 30));
    _taxPercentage = settings.taxPercentage;

    // Pre-fill business info from settings
    _companyNameCtrl.text = settings.companyName;
    _companyAddressCtrl.text = settings.address;
    _companyEmailCtrl.text = settings.email;
    _companyPhoneCtrl.text = settings.phone;

    // Start with one empty item
    _items = [InvoiceItem()];
  }

  @override
  void dispose() {
    _companyNameCtrl.dispose();
    _companyAddressCtrl.dispose();
    _companyEmailCtrl.dispose();
    _companyPhoneCtrl.dispose();
    _customerNameCtrl.dispose();
    _customerAddressCtrl.dispose();
    _customerEmailCtrl.dispose();
    _customerPhoneCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  // ─── Calculations ──────────────────────────────────────────────

  double get _subtotal => _items.fold(0.0, (sum, item) => sum + item.total);
  double get _taxAmount => _subtotal * _taxPercentage / 100;
  double get _grandTotal => _subtotal + _taxAmount;

  // ─── Build ─────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final settings = _db.getSettings();
    final currencySymbol = _currencySymbol(settings.currency);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit Invoice' : 'New Invoice'),
        actions: [
          TextButton(
            onPressed: _saveInvoice,
            child: const Text('Save', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Invoice Info ──
              _sectionTitle('Invoice Details'),
              _card([
                _readOnlyField('Invoice Number', _invoiceNumber),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: _datePicker(
                        label: 'Invoice Date',
                        value: _invoiceDate,
                        onPick: (d) => setState(() => _invoiceDate = d),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: _datePicker(
                        label: 'Due Date',
                        value: _dueDate,
                        onPick: (d) => setState(() => _dueDate = d),
                      ),
                    ),
                  ],
                ),
              ]),
              const SizedBox(height: 20),

              // ── Business Info ──
              _sectionTitle('Business Information'),
              _card([
                _textField(
                  controller: _companyNameCtrl,
                  label: 'Company Name',
                  validator: _requiredValidator,
                ),
                const SizedBox(height: 14),
                _textField(
                  controller: _companyAddressCtrl,
                  label: 'Address',
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: _textField(
                        controller: _companyEmailCtrl,
                        label: 'Email',
                        keyboardType: TextInputType.emailAddress,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: _textField(
                        controller: _companyPhoneCtrl,
                        label: 'Phone',
                        keyboardType: TextInputType.phone,
                      ),
                    ),
                  ],
                ),
              ]),
              const SizedBox(height: 20),

              // ── Customer Info ──
              _sectionTitle('Customer Information'),
              _card([
                _textField(
                  controller: _customerNameCtrl,
                  label: 'Customer Name',
                  validator: _requiredValidator,
                ),
                const SizedBox(height: 14),
                _textField(
                  controller: _customerAddressCtrl,
                  label: 'Address',
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: _textField(
                        controller: _customerEmailCtrl,
                        label: 'Email',
                        keyboardType: TextInputType.emailAddress,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: _textField(
                        controller: _customerPhoneCtrl,
                        label: 'Phone',
                        keyboardType: TextInputType.phone,
                      ),
                    ),
                  ],
                ),
              ]),
              const SizedBox(height: 20),

              // ── Line Items ──
              _sectionTitle('Products / Services'),
              ..._items.asMap().entries.map(
                    (entry) => _itemCard(entry.key, entry.value, currencySymbol),
                  ),
              const SizedBox(height: 8),
              Center(
                child: OutlinedButton.icon(
                  onPressed: () => setState(() => _items.add(InvoiceItem())),
                  icon: const Icon(Icons.add, size: 18),
                  label: const Text('Add Item'),
                ),
              ),
              const SizedBox(height: 20),

              // ── Totals ──
              _sectionTitle('Summary'),
              _card([
                _summaryRow('Subtotal', '$currencySymbol${_subtotal.toStringAsFixed(2)}'),
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Text('Tax', style: TextStyle(fontSize: 14)),
                    const SizedBox(width: 8),
                    SizedBox(
                      width: 60,
                      child: TextFormField(
                        initialValue: _taxPercentage.toStringAsFixed(1),
                        keyboardType: TextInputType.number,
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontSize: 14),
                        decoration: const InputDecoration(
                          isDense: true,
                          contentPadding: EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 8,
                          ),
                          suffixText: '%',
                        ),
                        onChanged: (v) {
                          setState(() {
                            _taxPercentage = double.tryParse(v) ?? 0.0;
                          });
                        },
                      ),
                    ),
                    const Spacer(),
                    Text(
                      '$currencySymbol${_taxAmount.toStringAsFixed(2)}',
                      style: const TextStyle(fontSize: 14),
                    ),
                  ],
                ),
                const Divider(height: 24),
                _summaryRow(
                  'Grand Total',
                  '$currencySymbol${_grandTotal.toStringAsFixed(2)}',
                  isBold: true,
                  fontSize: 18,
                ),
              ]),
              const SizedBox(height: 20),

              // ── Notes ──
              _sectionTitle('Notes / Payment Instructions'),
              _card([
                TextFormField(
                  controller: _notesCtrl,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    hintText: 'e.g. Payment due within 30 days...',
                    border: OutlineInputBorder(),
                  ),
                ),
              ]),
              const SizedBox(height: 32),

              // ── Save Button ──
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _saveInvoice,
                  icon: const Icon(Icons.save),
                  label: Text(_isEditing ? 'Update Invoice' : 'Save Invoice'),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  // ─── Helpers ───────────────────────────────────────────────────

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

  Widget _textField({
    required TextEditingController controller,
    required String label,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      validator: validator,
      decoration: InputDecoration(labelText: label),
    );
  }

  Widget _readOnlyField(String label, String value) {
    return TextFormField(
      initialValue: value,
      readOnly: true,
      decoration: InputDecoration(
        labelText: label,
        filled: true,
        fillColor: AppColors.background,
      ),
    );
  }

  Widget _datePicker({
    required String label,
    required DateTime value,
    required ValueChanged<DateTime> onPick,
  }) {
    final dateFormat = DateFormat('dd MMM yyyy');
    return GestureDetector(
      onTap: () async {
        final picked = await showDatePicker(
          context: context,
          initialDate: value,
          firstDate: DateTime(2020),
          lastDate: DateTime(2100),
        );
        if (picked != null) onPick(picked);
      },
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: label,
          suffixIcon: const Icon(Icons.calendar_today, size: 18),
        ),
        child: Text(
          dateFormat.format(value),
          style: const TextStyle(fontSize: 14),
        ),
      ),
    );
  }

  Widget _itemCard(int index, InvoiceItem item, String currencySymbol) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.divider),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Item ${index + 1}',
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                    color: AppColors.primary,
                  ),
                ),
              ),
              if (_items.length > 1)
                IconButton(
                  icon: const Icon(Icons.delete_outline,
                      color: AppColors.warning, size: 20),
                  onPressed: () => setState(() => _items.removeAt(index)),
                  constraints: const BoxConstraints(),
                  padding: EdgeInsets.zero,
                ),
            ],
          ),
          const SizedBox(height: 10),
          TextFormField(
            initialValue: item.name,
            decoration: const InputDecoration(labelText: 'Name'),
            validator: _requiredValidator,
            onChanged: (v) => item.name = v,
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  initialValue: item.quantity > 0 ? '${item.quantity}' : '',
                  decoration: const InputDecoration(labelText: 'Qty'),
                  keyboardType: TextInputType.number,
                  onChanged: (v) => setState(() {
                    item.quantity = int.tryParse(v) ?? 0;
                  }),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: TextFormField(
                  initialValue: item.unitPrice > 0
                      ? item.unitPrice.toStringAsFixed(2)
                      : '',
                  decoration: InputDecoration(labelText: 'Price ($currencySymbol)'),
                  keyboardType: TextInputType.number,
                  onChanged: (v) => setState(() {
                    item.unitPrice = double.tryParse(v) ?? 0.0;
                  }),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: TextFormField(
                  initialValue:
                      item.discount > 0 ? '${item.discount}' : '',
                  decoration: const InputDecoration(labelText: 'Disc %'),
                  keyboardType: TextInputType.number,
                  onChanged: (v) => setState(() {
                    item.discount = double.tryParse(v) ?? 0.0;
                  }),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerRight,
            child: Text(
              'Total: $currencySymbol${item.total.toStringAsFixed(2)}',
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                color: AppColors.primary,
                fontSize: 14,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _summaryRow(String label, String value,
      {bool isBold = false, double fontSize = 14}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: fontSize,
            fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: fontSize,
            fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
            color: isBold ? AppColors.primary : null,
          ),
        ),
      ],
    );
  }

  String? _requiredValidator(String? value) {
    if (value == null || value.trim().isEmpty) return 'Required';
    return null;
  }

  // ─── Save ──────────────────────────────────────────────────────

  void _saveInvoice() {
    if (!_formKey.currentState!.validate()) return;

    final invoice = Invoice(
      id: _isEditing ? widget.invoiceId! : _uuid.v4(),
      invoiceNumber: _invoiceNumber,
      invoiceDate: _invoiceDate,
      dueDate: _dueDate,
      status: InvoiceStatus.unpaid,
      businessInfo: BusinessInfo(
        companyName: _companyNameCtrl.text,
        address: _companyAddressCtrl.text,
        email: _companyEmailCtrl.text,
        phone: _companyPhoneCtrl.text,
      ),
      customerInfo: CustomerInfo(
        name: _customerNameCtrl.text,
        address: _customerAddressCtrl.text,
        email: _customerEmailCtrl.text,
        phone: _customerPhoneCtrl.text,
      ),
      items: _items,
      notes: _notesCtrl.text,
      taxPercentage: _taxPercentage,
    );

    if (_isEditing) {
      // Preserve original status when editing
      final original = _db.getInvoice(widget.invoiceId!);
      if (original != null) {
        invoice.status = original.status;
      }
      _db.updateInvoice(invoice);
    } else {
      _db.createInvoice(invoice);
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(_isEditing ? 'Invoice updated' : 'Invoice saved'),
        backgroundColor: AppColors.success,
      ),
    );
    Navigator.pop(context);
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
