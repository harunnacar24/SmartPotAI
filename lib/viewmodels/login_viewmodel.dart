import 'package:flutter/material.dart';
import '../services/api_service.dart'; // ApiService'i buraya dahil ettik

class LoginViewModel extends ChangeNotifier {
  // Az önce yazdığın ApiService sınıfından bir örnek oluşturuyoruz
  final ApiService _apiService = ApiService();

  bool _isLoading = false;
  bool _isPasswordVisible = false;

  bool get isLoading => _isLoading;
  bool get isPasswordVisible => _isPasswordVisible;

  // Şifre gizle/göster fonksiyonun (Aynen koruduk)
  void togglePasswordVisibility() {
    _isPasswordVisible = !_isPasswordVisible;
    notifyListeners();
  }

  // GERÇEK GİRİŞ FONKSİYONU (MOB-011)
  Future<bool> login(String email, String password) async {
    // 1. Ekranda yükleniyor simgesini başlat
    _isLoading = true;
    notifyListeners();

    // 2. ApiService üzerinden Tuana'nın backend'ine soruyoruz
    // Bu işlem internet hızına göre vakit alacaktır
    bool success = await _apiService.login(email, password);

    // 3. İşlem bitti, yükleniyor simgesini kapat
    _isLoading = false;
    notifyListeners();

    // 4. Sonucu dön (True ise ana sayfaya, False ise hata mesajına)
    return success;
  }
}