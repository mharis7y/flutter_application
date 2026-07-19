/// App settings model for company defaults and preferences.
class AppSettings {
  String companyName;
  String address;
  String email;
  String phone;
  String? logoPath;
  String currency;
  double taxPercentage;
  String invoicePrefix;

  AppSettings({
    this.companyName = '',
    this.address = '',
    this.email = '',
    this.phone = '',
    this.logoPath,
    this.currency = 'USD',
    this.taxPercentage = 0.0,
    this.invoicePrefix = 'INV-',
  });

  Map<String, dynamic> toMap() => {
        'companyName': companyName,
        'address': address,
        'email': email,
        'phone': phone,
        'logoPath': logoPath,
        'currency': currency,
        'taxPercentage': taxPercentage,
        'invoicePrefix': invoicePrefix,
      };

  factory AppSettings.fromMap(Map<dynamic, dynamic> map) => AppSettings(
        companyName: map['companyName'] ?? '',
        address: map['address'] ?? '',
        email: map['email'] ?? '',
        phone: map['phone'] ?? '',
        logoPath: map['logoPath'],
        currency: map['currency'] ?? 'USD',
        taxPercentage: (map['taxPercentage'] ?? 0.0).toDouble(),
        invoicePrefix: map['invoicePrefix'] ?? 'INV-',
      );
}
