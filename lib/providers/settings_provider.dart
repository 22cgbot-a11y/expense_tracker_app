import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsProvider with ChangeNotifier {
  bool _darkMode = true; // Default: dark theme
  String _currency = 'USD';

  bool get darkMode => _darkMode;
  String get currency => _currency;

  static const Map<String, String> currencySymbols = {
    'USD': '\$',
    'KHR': '៛',
    'EUR': '€',
  };

  /// Returns the background gradient colors based on dark/light mode.
  static List<Color> backgroundGradient(bool isDark) => isDark
      ? const [Color(0xFF1A1A2E), Color(0xFF16213E), Color(0xFF0F3460)]
      : const [Color(0xFF4C48A5), Color(0xFF3A3880), Color(0xFF2D3E8F)];

  String get currencySymbol => currencySymbols[_currency] ?? '\$';

  SettingsProvider() {
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    _darkMode = prefs.getBool('darkMode') ?? true;
    _currency = prefs.getString('currency') ?? 'USD';
    notifyListeners();
  }

  String formatAmount(double amount) {
    return '$currencySymbol${amount.toStringAsFixed(2)}';
  }

  Future<void> setDarkMode(bool value) async {
    _darkMode = value;
    notifyListeners(); // Immediately update UI before SharedPreferences write
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('darkMode', value);
  }

  Future<void> setCurrency(String value) async {
    _currency = value;
    notifyListeners(); // Immediately update UI
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('currency', value);
  }
}
