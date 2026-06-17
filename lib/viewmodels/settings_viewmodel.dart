import 'package:flutter/material.dart';
import '../services/api_service.dart';

class SettingsViewModel extends ChangeNotifier {
  bool _notificationsEnabled = true;
  bool _darkModeEnabled = false;
  String _selectedLanguage = "Türkçe";

  String _username = "";
  String _email = "";
  bool _isLoadingProfile = false;
  String? _profileError;

  bool get notificationsEnabled => _notificationsEnabled;
  bool get darkModeEnabled => _darkModeEnabled;
  String get selectedLanguage => _selectedLanguage;
  String get username => _username;
  String get email => _email;
  bool get isLoadingProfile => _isLoadingProfile;
  String? get profileError => _profileError;

  String get avatarLetter =>
      _username.isNotEmpty ? _username[0].toUpperCase() : "?";

  Future<void> loadProfile() async {
    _isLoadingProfile = true;
    _profileError = null;
    notifyListeners();

    final data = await ApiService().getProfile();
    if (data != null) {
      _username = data['username'] ?? data['name'] ?? "";
      _email = data['email'] ?? "";
    } else {
      _profileError = "Profil yüklenemedi";
    }

    _isLoadingProfile = false;
    notifyListeners();
  }

  Future<String?> updateProfile(String newUsername) async {
    final result = await ApiService().updateProfile(username: newUsername);
    if (result == null) {
      _username = newUsername;
      notifyListeners();
      return null;
    }
    return result;
  }

  Future<String?> changePassword(String oldPassword, String newPassword) async {
    return await ApiService().changePassword(
      oldPassword: oldPassword,
      newPassword: newPassword,
    );
  }

  Future<String?> deleteAccount() async {
    return await ApiService().deleteAccount();
  }

  void toggleNotifications(bool value) {
    _notificationsEnabled = value;
    notifyListeners();
  }

  void toggleDarkMode(bool value) {
    _darkModeEnabled = value;
    notifyListeners();
  }

  void switchLanguage() {
    _selectedLanguage = _selectedLanguage == "Türkçe" ? "English" : "Türkçe";
    notifyListeners();
  }
}
