import 'package:flutter/material.dart';
import '../services/api_service.dart';

class RegisterViewModel extends ChangeNotifier {
  final ApiService _apiService = ApiService();

  bool isLoading = false;
  bool isPasswordVisible = false;

  void togglePasswordVisibility() {
    isPasswordVisible = !isPasswordVisible;
    notifyListeners();
  }

  String? validasyonKontrol({
    required String username,
    required String email,
    required String password,
    required String passwordConfirm,
  }) {
    if (username.trim().isEmpty || email.trim().isEmpty || password.isEmpty) {
      return "Tüm alanları doldurun.";
    }
    if (password != passwordConfirm) return "Şifreler eşleşmiyor!";
    if (password.length < 8) return "Şifre en az 8 karakter olmalıdır.";
    if (!password.contains(RegExp(r'[A-Z]')) ||
        !password.contains(RegExp(r'[^a-zA-Z0-9]'))) {
      return "Şifre en az 1 büyük harf ve 1 özel karakter içermelidir. (Örn: Sifre123.)";
    }
    return null;
  }

  Future<String?> kayitOl({
    required String username,
    required String email,
    required String password,
    required String passwordConfirm,
  }) async {
    final validasyonHatasi = validasyonKontrol(
      username: username,
      email: email,
      password: password,
      passwordConfirm: passwordConfirm,
    );
    if (validasyonHatasi != null) return validasyonHatasi;

    isLoading = true;
    notifyListeners();

    final error = await _apiService.register(
      email.trim(),
      password,
      username: username.trim(),
    );

    isLoading = false;
    notifyListeners();

    return error; // null = başarılı
  }
}
