/// Invoice status options.
enum InvoiceStatus { paid, unpaid, overdue }

/// A single line item on an invoice.
class InvoiceItem {
  String name;
  int quantity;
  double unitPrice;
  double discount; // percentage, 0-100

  InvoiceItem({
    this.name = '',
    this.quantity = 1,
    this.unitPrice = 0.0,
    this.discount = 0.0,
  });

  /// Total for this line item after discount.
  double get total {
    final subtotal = quantity * unitPrice;
    return subtotal - (subtotal * discount / 100);
  }

  Map<String, dynamic> toMap() => {
        'name': name,
        'quantity': quantity,
        'unitPrice': unitPrice,
        'discount': discount,
      };

  factory InvoiceItem.fromMap(Map<dynamic, dynamic> map) => InvoiceItem(
        name: map['name'] ?? '',
        quantity: map['quantity'] ?? 1,
        unitPrice: (map['unitPrice'] ?? 0.0).toDouble(),
        discount: (map['discount'] ?? 0.0).toDouble(),
      );
}

/// Business information (who sends the invoice).
class BusinessInfo {
  String companyName;
  String address;
  String email;
  String phone;
  String? logoPath;

  BusinessInfo({
    this.companyName = '',
    this.address = '',
    this.email = '',
    this.phone = '',
    this.logoPath,
  });

  Map<String, dynamic> toMap() => {
        'companyName': companyName,
        'address': address,
        'email': email,
        'phone': phone,
        'logoPath': logoPath,
      };

  factory BusinessInfo.fromMap(Map<dynamic, dynamic> map) => BusinessInfo(
        companyName: map['companyName'] ?? '',
        address: map['address'] ?? '',
        email: map['email'] ?? '',
        phone: map['phone'] ?? '',
        logoPath: map['logoPath'],
      );
}

/// Customer information (who receives the invoice).
class CustomerInfo {
  String name;
  String address;
  String email;
  String phone;

  CustomerInfo({
    this.name = '',
    this.address = '',
    this.email = '',
    this.phone = '',
  });

  Map<String, dynamic> toMap() => {
        'name': name,
        'address': address,
        'email': email,
        'phone': phone,
      };

  factory CustomerInfo.fromMap(Map<dynamic, dynamic> map) => CustomerInfo(
        name: map['name'] ?? '',
        address: map['address'] ?? '',
        email: map['email'] ?? '',
        phone: map['phone'] ?? '',
      );
}

/// The main Invoice model.
class Invoice {
  final String id;
  String invoiceNumber;
  DateTime invoiceDate;
  DateTime dueDate;
  InvoiceStatus status;
  BusinessInfo businessInfo;
  CustomerInfo customerInfo;
  List<InvoiceItem> items;
  String notes;
  double taxPercentage;

  Invoice({
    required this.id,
    required this.invoiceNumber,
    required this.invoiceDate,
    required this.dueDate,
    this.status = InvoiceStatus.unpaid,
    required this.businessInfo,
    required this.customerInfo,
    List<InvoiceItem>? items,
    this.notes = '',
    this.taxPercentage = 0.0,
  }) : items = items ?? [];

  /// Sum of all line item totals.
  double get subtotal =>
      items.fold(0.0, (sum, item) => sum + item.total);

  /// Tax amount based on subtotal.
  double get taxAmount => subtotal * taxPercentage / 100;

  /// Grand total = subtotal + tax.
  double get grandTotal => subtotal + taxAmount;

  /// Status label for display.
  String get statusLabel {
    switch (status) {
      case InvoiceStatus.paid:
        return 'Paid';
      case InvoiceStatus.unpaid:
        return 'Unpaid';
      case InvoiceStatus.overdue:
        return 'Overdue';
    }
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'invoiceNumber': invoiceNumber,
        'invoiceDate': invoiceDate.toIso8601String(),
        'dueDate': dueDate.toIso8601String(),
        'status': status.index,
        'businessInfo': businessInfo.toMap(),
        'customerInfo': customerInfo.toMap(),
        'items': items.map((i) => i.toMap()).toList(),
        'notes': notes,
        'taxPercentage': taxPercentage,
      };

  factory Invoice.fromMap(Map<dynamic, dynamic> map) => Invoice(
        id: map['id'] ?? '',
        invoiceNumber: map['invoiceNumber'] ?? '',
        invoiceDate: DateTime.parse(map['invoiceDate']),
        dueDate: DateTime.parse(map['dueDate']),
        status: InvoiceStatus.values[map['status'] ?? 1],
        businessInfo: BusinessInfo.fromMap(map['businessInfo'] ?? {}),
        customerInfo: CustomerInfo.fromMap(map['customerInfo'] ?? {}),
        items: (map['items'] as List?)
                ?.map((i) => InvoiceItem.fromMap(i))
                .toList() ??
            [],
        notes: map['notes'] ?? '',
        taxPercentage: (map['taxPercentage'] ?? 0.0).toDouble(),
      );
}
