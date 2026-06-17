import 'package:flutter/material.dart';
import '../services/api_service.dart';

class SetupCheckViewModel extends ChangeNotifier {
  final ApiService _apiService = ApiService();

  bool isLoading = true;
  Map<String, dynamic>? setupData;
  String? errorMessage;

  bool get tumKontrollerTamam {
    if (setupData == null) return false;
    return setupData!['light_ok'] == true &&
        setupData!['moisture_ok'] == true &&
        setupData!['temperature_ok'] == true &&
        setupData!['connection_ok'] == true;
  }

  Future<void> setupKontrolEt(int potId) async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();

    final result = await _apiService.getSetupStatus(potId);

    if (result == null) {
      errorMessage = "Kurulum durumu alınamadı. Lütfen tekrar deneyin.";
    } else {
      setupData = result;
    }

    isLoading = false;
    notifyListeners();
  }
}
