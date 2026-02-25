import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsProvider extends ChangeNotifier {
  bool _notificationsEnabled = true;
  bool _autoConnectEnabled = true;
  bool _darkModeEnabled = true;

  bool get notificationsEnabled => _notificationsEnabled;
  bool get autoConnectEnabled => _autoConnectEnabled;
  bool get darkModeEnabled => _darkModeEnabled;

  SettingsProvider() {
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    _notificationsEnabled = prefs.getBool('notifications') ?? true;
    _autoConnectEnabled = prefs.getBool('auto_connect') ?? true;
    _darkModeEnabled = prefs.getBool('dark_mode') ?? true;
    notifyListeners();
  }

  Future<void> setNotifications(bool value) async {
    _notificationsEnabled = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('notifications', value);
    notifyListeners();
  }

  Future<void> setAutoConnect(bool value) async {
    _autoConnectEnabled = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('auto_connect', value);
    notifyListeners();
  }

  Future<void> setDarkMode(bool value) async {
    _darkModeEnabled = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('dark_mode', value);
    notifyListeners();
  }
}
