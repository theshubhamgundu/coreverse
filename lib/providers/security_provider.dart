import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SecurityProvider extends ChangeNotifier {
  bool _biometricEnabled = false;
  bool _twoFactorEnabled = false;
  bool _pinEnabled = false;
  String _pin = '';
  String _twoFactorSecret = '';

  bool get biometricEnabled => _biometricEnabled;
  bool get twoFactorEnabled => _twoFactorEnabled;
  bool get pinEnabled => _pinEnabled;

  SecurityProvider() {
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    _biometricEnabled = prefs.getBool('biometric_enabled') ?? false;
    _twoFactorEnabled = prefs.getBool('two_factor_enabled') ?? false;
    _pinEnabled = prefs.getBool('pin_enabled') ?? false;
    _pin = prefs.getString('pin') ?? '';
    _twoFactorSecret = prefs.getString('two_factor_secret') ?? '';
    notifyListeners();
  }

  Future<void> _saveSettings() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('biometric_enabled', _biometricEnabled);
    await prefs.setBool('two_factor_enabled', _twoFactorEnabled);
    await prefs.setBool('pin_enabled', _pinEnabled);
    await prefs.setString('pin', _pin);
    await prefs.setString('two_factor_secret', _twoFactorSecret);
  }

  Future<void> toggleBiometric(bool enabled) async {
    _biometricEnabled = enabled;
    await _saveSettings();
    notifyListeners();
  }

  Future<void> toggleTwoFactor(bool enabled) async {
    _twoFactorEnabled = enabled;
    if (enabled && _twoFactorSecret.isEmpty) {
      _twoFactorSecret = _generateSecret();
    }
    await _saveSettings();
    notifyListeners();
  }

  Future<void> setPin(String pin) async {
    _pin = pin;
    _pinEnabled = pin.isNotEmpty;
    await _saveSettings();
    notifyListeners();
  }

  bool verifyPin(String pin) {
    return _pin == pin;
  }

  String _generateSecret() {
    // Generate a random secret for 2FA
    // In a real app, use a proper TOTP library
    return DateTime.now().millisecondsSinceEpoch.toString();
  }

  String get twoFactorSecret => _twoFactorSecret;

  bool verifyTwoFactorCode(String code) {
    // Simplified verification - in real app, use TOTP verification
    // For demo purposes, accept any 6-digit code
    return code.length == 6 && int.tryParse(code) != null;
  }
}
