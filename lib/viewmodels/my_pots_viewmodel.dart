import 'package:flutter/material.dart';
import '../services/api_service.dart';

class MyPotsViewModel extends ChangeNotifier {
  List<dynamic> pots = [];
  bool isLoadingPots = false;

  Future<bool> saksiSil(int potId) async {
    final basarili = await _apiService.deletePot(potId);
    if (basarili) await saksilariYukle();
    return basarili;
  }

  Future<void> saksilariYukle() async {
    isLoadingPots = true;
    notifyListeners();
    final result = await _apiService.getMyPots();
    pots = result ?? [];
    isLoadingPots = false;
    notifyListeners();
  }
  final ApiService _apiService = ApiService();
  bool isProcessing = false;

  Future<Map<String, dynamic>?> saksiyiDogrula(String deviceId) async {
    try {
      return await _apiService.verifyPot(deviceId);
    } catch (e) {
      return null;
    }
  }

  Future<Map<String, dynamic>?> saksiyiAktiveEt(String deviceId) async {
    try {
      return await _apiService.activatePot(deviceId);
    } catch (e) {
      return null;
    }
  }

  Future<Map<String, dynamic>?> qrOkundu(String rawValue) async {
    if (isProcessing) return null;
    isProcessing = true;
    notifyListeners();

    final potData = await saksiyiDogrula(rawValue);

    isProcessing = false;
    notifyListeners();

    return potData;
  }

  void setProcessing(bool value) {
    isProcessing = value;
    notifyListeners();
  }
}