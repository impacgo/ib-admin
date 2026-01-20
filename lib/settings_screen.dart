import 'package:flutter/material.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late AppSettings _settings;

  @override
  void initState() {
    super.initState();

    _settings = AppSettings(
      businessName: 'Laundry Express',
      businessEmail: 'contact@laundryexpress.com',
      businessPhone: '+1 (555) 123-4567',
      businessAddress: '123 Main Street, Suite 101, Anytown, ST 12345',
      enableOnlineBooking: true,
      enableSmsNotifications: true,
      enableEmailNotifications: true,
      orderIdPrefix: 'ORD-',
      enableOnlinePayments: true,
      currency: 'USD - United States Dollar',
      taxRate: 5.5,
    );
  }

  void _saveSettings() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Settings saved successfully'),
        backgroundColor: Colors.green,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F5F7),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 22),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ---------- TITLE ----------
              const Text(
                "Settings",
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                "Manage your laundry application preferences",
                style: TextStyle(fontSize: 14, color: Colors.grey),
              ),
              const SizedBox(height: 28),

              // ---------- GENERAL SETTINGS ----------
              _sectionTitle("General"),
              _settingsCard(
                Column(
                  children: [
                    _inputItem(
                      label: "Business Name",
                      value: _settings.businessName,
                      onChanged: (v) =>
                          setState(() => _settings = _settings.copyWith(businessName: v)),
                    ),
                    _divider(),
                    _inputItem(
                      label: "Business Email",
                      value: _settings.businessEmail,
                      onChanged: (v) =>
                          setState(() => _settings = _settings.copyWith(businessEmail: v)),
                    ),
                    _divider(),
                    _inputItem(
                      label: "Business Phone",
                      value: _settings.businessPhone,
                      onChanged: (v) =>
                          setState(() => _settings = _settings.copyWith(businessPhone: v)),
                    ),
                    _divider(),
                    _inputItem(
                      label: "Business Address",
                      value: _settings.businessAddress,
                      onChanged: (v) =>
                          setState(() => _settings = _settings.copyWith(businessAddress: v)),
                      maxLines: 2,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 26),

              // ---------- APPLICATION SETTINGS ----------
              _sectionTitle("Application"),
              _settingsCard(
                Column(
                  children: [
                    _toggleItem(
                      title: "Enable Online Booking",
                      subtitle: "Customers can book pickups online",
                      value: _settings.enableOnlineBooking,
                      onChanged: (v) =>
                          setState(() => _settings = _settings.copyWith(enableOnlineBooking: v)),
                    ),
                    _divider(),
                    _toggleItem(
                      title: "SMS Notifications",
                      subtitle: "Send SMS alerts to customers",
                      value: _settings.enableSmsNotifications,
                      onChanged: (v) =>
                          setState(() => _settings = _settings.copyWith(enableSmsNotifications: v)),
                    ),
                    _divider(),
                    _toggleItem(
                      title: "Email Notifications",
                      subtitle: "Send email updates to customers",
                      value: _settings.enableEmailNotifications,
                      onChanged: (v) =>
                          setState(() => _settings = _settings.copyWith(enableEmailNotifications: v)),
                    ),

                    const SizedBox(height: 18),

                    _smallLabel("Order ID Prefix"),
                    _smallField(
                      _settings.orderIdPrefix,
                      (v) =>
                          setState(() => _settings = _settings.copyWith(orderIdPrefix: v)),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 26),

              // ---------- PAYMENT SETTINGS ----------
              _sectionTitle("Payments"),
              _settingsCard(
                Column(
                  children: [
                    _toggleItem(
                      title: "Online Payments",
                      subtitle: "Allow customers to pay online",
                      value: _settings.enableOnlinePayments,
                      onChanged: (v) =>
                          setState(() => _settings = _settings.copyWith(enableOnlinePayments: v)),
                    ),

                    const SizedBox(height: 20),

                    _smallLabel("Currency"),
                    _dropdownField(
                      value: _settings.currency,
                      items: const [
                        "USD - United States Dollar",
                        "GBP - British Pound (UK)",
                        "EUR - Euro (Europe)",
                      ],
                      onChanged: (v) =>
                          setState(() => _settings = _settings.copyWith(currency: v!)),
                    ),

                    const SizedBox(height: 20),

                    _smallLabel("Tax Rate (%)"),
                    _smallField(
                      _settings.taxRate.toString(),
                      (v) {
                        final rate = double.tryParse(v) ?? 0.0;
                        setState(() => _settings = _settings.copyWith(taxRate: rate));
                      },
                      keyboard: TextInputType.number,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 40),

              // ---------- SAVE BUTTON (WHITE) ----------
             SizedBox(
  width: double.infinity,
  child: ElevatedButton(
    onPressed: _saveSettings,
    style: ElevatedButton.styleFrom(
      backgroundColor: Colors.blue.shade700,  // BLUE background
      foregroundColor: Colors.white,          // WHITE text
      padding: const EdgeInsets.symmetric(vertical: 16),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
      ),
      elevation: 2,
    ),
    child: const Text(
      "Save Settings",
      style: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w700,   // Your original bold style
        color: Colors.white,           // Force white text color
      ),
    ),
  ),
),

              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  // ------------------ UI COMPONENTS ------------------

  Widget _sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 17,
          fontWeight: FontWeight.w700,
          color: Colors.black87,
        ),
      ),
    );
  }

  Widget _settingsCard(Widget child) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: child,
    );
  }

  Widget _divider() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: Divider(
        color: Colors.grey.shade300,
        height: 1,
      ),
    );
  }

  Widget _inputItem({
    required String label,
    required String value,
    required Function(String) onChanged,
    int maxLines = 1,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 14, color: Colors.black54)),
        const SizedBox(height: 6),
        TextField(
          controller: TextEditingController(text: value),
          maxLines: maxLines,
          onChanged: onChanged,
          decoration: InputDecoration(
            filled: true,
            fillColor: const Color(0xFFF7F8FA),
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.grey.shade300),
            ),
          ),
        )
      ],
    );
  }

  Widget _toggleItem({
    required String title,
    required String subtitle,
    required bool value,
    required Function(bool) onChanged,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title,
                  style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: Colors.black87)),
              const SizedBox(height: 4),
              Text(subtitle, style: const TextStyle(fontSize: 13, color: Colors.grey)),
            ],
          ),
        ),
        Switch(
          value: value,
          onChanged: onChanged,
          activeColor: Colors.blue,
        ),
      ],
    );
  }

  Widget _smallLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(
        text,
        style: const TextStyle(
            fontSize: 14, color: Colors.black54, fontWeight: FontWeight.w500),
      ),
    );
  }

  Widget _smallField(
    String value,
    Function(String) onChanged, {
    TextInputType keyboard = TextInputType.text,
  }) {
    return SizedBox(
      width: 150,
      child: TextField(
        controller: TextEditingController(text: value),
        keyboardType: keyboard,
        onChanged: onChanged,
        decoration: InputDecoration(
          filled: true,
          fillColor: const Color(0xFFF7F8FA),
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: Colors.grey.shade300),
          ),
        ),
      ),
    );
  }

  Widget _dropdownField({
    required String value,
    required List<String> items,
    required Function(String?) onChanged,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade300),
        color: Colors.white,
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton(
          value: value,
          isExpanded: true,
          onChanged: onChanged,
          items: items
              .map((e) => DropdownMenuItem(value: e, child: Text(e)))
              .toList(),
        ),
      ),
    );
  }
}

class AppSettings {
  final String businessName;
  final String businessEmail;
  final String businessPhone;
  final String businessAddress;
  final bool enableOnlineBooking;
  final bool enableSmsNotifications;
  final bool enableEmailNotifications;
  final String orderIdPrefix;
  final bool enableOnlinePayments;
  final String currency;
  final double taxRate;

  AppSettings({
    required this.businessName,
    required this.businessEmail,
    required this.businessPhone,
    required this.businessAddress,
    required this.enableOnlineBooking,
    required this.enableSmsNotifications,
    required this.enableEmailNotifications,
    required this.orderIdPrefix,
    required this.enableOnlinePayments,
    required this.currency,
    required this.taxRate,
  });

  AppSettings copyWith({
    String? businessName,
    String? businessEmail,
    String? businessPhone,
    String? businessAddress,
    bool? enableOnlineBooking,
    bool? enableSmsNotifications,
    bool? enableEmailNotifications,
    String? orderIdPrefix,
    bool? enableOnlinePayments,
    String? currency,
    double? taxRate,
  }) {
    return AppSettings(
      businessName: businessName ?? this.businessName,
      businessEmail: businessEmail ?? this.businessEmail,
      businessPhone: businessPhone ?? this.businessPhone,
      businessAddress: businessAddress ?? this.businessAddress,
      enableOnlineBooking: enableOnlineBooking ?? this.enableOnlineBooking,
      enableSmsNotifications: enableSmsNotifications ?? this.enableSmsNotifications,
      enableEmailNotifications: enableEmailNotifications ?? this.enableEmailNotifications,
      orderIdPrefix: orderIdPrefix ?? this.orderIdPrefix,
      enableOnlinePayments: enableOnlinePayments ?? this.enableOnlinePayments,
      currency: currency ?? this.currency,
      taxRate: taxRate ?? this.taxRate,
    );
  }
}
