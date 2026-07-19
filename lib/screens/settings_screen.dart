import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../database/database_service.dart';
import '../models/settings_model.dart';
import '../utils/app_colors.dart';

/// Settings screen — configure company details, currency, tax, and invoice prefix.
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _db = DatabaseService();
  final _formKey = GlobalKey<FormState>();

  late AppSettings _settings;

  // Controllers
  final _companyNameCtrl = TextEditingController();
  final _addressCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _taxCtrl = TextEditingController();
  final _prefixCtrl = TextEditingController();

  final List<String> _currencies = ['USD', 'EUR', 'GBP', 'PKR', 'INR'];

  @override
  void initState() {
    super.initState();
    _settings = _db.getSettings();
    _companyNameCtrl.text = _settings.companyName;
    _addressCtrl.text = _settings.address;
    _emailCtrl.text = _settings.email;
    _phoneCtrl.text = _settings.phone;
    _taxCtrl.text = _settings.taxPercentage.toStringAsFixed(1);
    _prefixCtrl.text = _settings.invoicePrefix;
  }

  @override
  void dispose() {
    _companyNameCtrl.dispose();
    _addressCtrl.dispose();
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
    _taxCtrl.dispose();
    _prefixCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Settings')),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Company Logo
              _sectionTitle('Company Logo'),
              _card([
                Center(
                  child: GestureDetector(
                    onTap: _pickLogo,
                    child: Container(
                      width: 100,
                      height: 100,
                      decoration: BoxDecoration(
                        color: AppColors.background,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: AppColors.divider,
                          width: 2,
                          strokeAlign: BorderSide.strokeAlignInside,
                        ),
                      ),
                      child: _settings.logoPath != null
                          ? ClipRRect(
                              borderRadius: BorderRadius.circular(14),
                              child: Image.asset(
                                _settings.logoPath!,
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) => _logoPlaceholder(),
                              ),
                            )
                          : _logoPlaceholder(),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Center(
                  child: Text(
                    'Tap to upload logo',
                    style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
                  ),
                ),
              ]),
              const SizedBox(height: 20),

              // Company Details
              _sectionTitle('Company Details'),
              _card([
                _textField(
                  controller: _companyNameCtrl,
                  label: 'Company Name',
                  icon: Icons.business,
                ),
                const SizedBox(height: 14),
                _textField(
                  controller: _addressCtrl,
                  label: 'Address',
                  icon: Icons.location_on_outlined,
                ),
                const SizedBox(height: 14),
                _textField(
                  controller: _emailCtrl,
                  label: 'Email',
                  icon: Icons.email_outlined,
                  keyboardType: TextInputType.emailAddress,
                ),
                const SizedBox(height: 14),
                _textField(
                  controller: _phoneCtrl,
                  label: 'Phone',
                  icon: Icons.phone_outlined,
                  keyboardType: TextInputType.phone,
                ),
              ]),
              const SizedBox(height: 20),

              // Invoice Preferences
              _sectionTitle('Invoice Preferences'),
              _card([
                // Currency dropdown
                DropdownButtonFormField<String>(
                  initialValue: _settings.currency,
                  decoration: const InputDecoration(
                    labelText: 'Currency',
                    prefixIcon: Icon(Icons.attach_money),
                  ),
                  items: _currencies
                      .map((c) => DropdownMenuItem(
                            value: c,
                            child: Text(c),
                          ))
                      .toList(),
                  onChanged: (v) => setState(() => _settings.currency = v!),
                ),
                const SizedBox(height: 14),
                _textField(
                  controller: _taxCtrl,
                  label: 'Default Tax (%)',
                  icon: Icons.percent,
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: 14),
                _textField(
                  controller: _prefixCtrl,
                  label: 'Invoice Prefix',
                  icon: Icons.tag,
                  hint: 'e.g. INV-',
                ),
              ]),
              const SizedBox(height: 32),

              // Save button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _saveSettings,
                  icon: const Icon(Icons.save),
                  label: const Text('Save Settings'),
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
    IconData? icon,
    String? hint,
    TextInputType? keyboardType,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: icon != null ? Icon(icon) : null,
      ),
    );
  }

  Widget _logoPlaceholder() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(Icons.add_a_photo_outlined, size: 32, color: AppColors.neutral),
        const SizedBox(height: 4),
        Text('Logo', style: TextStyle(fontSize: 10, color: AppColors.neutral)),
      ],
    );
  }

  void _pickLogo() async {
    final picker = ImagePicker();
    final image = await picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      setState(() => _settings.logoPath = image.path);
    }
  }

  void _saveSettings() {
    _settings.companyName = _companyNameCtrl.text;
    _settings.address = _addressCtrl.text;
    _settings.email = _emailCtrl.text;
    _settings.phone = _phoneCtrl.text;
    _settings.taxPercentage = double.tryParse(_taxCtrl.text) ?? 0.0;
    _settings.invoicePrefix = _prefixCtrl.text;

    _db.saveSettings(_settings);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Settings saved'),
        backgroundColor: AppColors.success,
      ),
    );
  }
}
