import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../services/api_service.dart';

class PotDetailViewModel extends ChangeNotifier {
  final ApiService _apiService = ApiService();

  bool isLoading = true;
  bool isAnalyzing = false;
  Map<String, dynamic>? statusData;
  Map<String, dynamic>? plantData;
  Map<String, dynamic>? healthData;
  String? errorMessage;
  String? analysisError;

  Future<void> verileriYukle(int potId) async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();

    final results = await Future.wait([
      _apiService.getPotStatus(potId),
      _apiService.getPotDetail(potId),
    ]);

    statusData = results[0];
    plantData = results[1];
    if (statusData == null && plantData == null) {
      errorMessage = "Saksı bilgileri alınamadı. Lütfen tekrar deneyin.";
    }

    isLoading = false;
    notifyListeners();
  }

  Future<void> saglikAnaliziYap(int potId) async {
    final picker = ImagePicker();
    final photo = await picker.pickImage(source: ImageSource.camera);
    if (photo == null) return;

    isAnalyzing = true;
    analysisError = null;
    healthData = null;
    notifyListeners();

    final result = await _apiService.analyzePlant(photo, potId);

    if (result == null) {
      analysisError = "Analiz başarısız. Lütfen tekrar deneyin.";
    } else {
      healthData = result;
    }

    isAnalyzing = false;
    notifyListeners();
  }

  Color nemRengi(dynamic moisture) {
    if (moisture == null) return Colors.grey;
    final val = (moisture as num).toDouble();
    if (val < 30) return Colors.red;
    if (val < 60) return const Color(0xFF2E7D32);
    return const Color(0xFF29B6F6);
  }
}