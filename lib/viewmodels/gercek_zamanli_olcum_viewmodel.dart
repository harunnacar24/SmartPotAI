import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:image_picker/image_picker.dart';
import '../services/api_service.dart';

class GercekZamanliOlcumViewModel extends ChangeNotifier {
  final ApiService _apiService = ApiService();

  CameraController? cameraController;
  bool kameraHazir = false;
  bool analizediliyor = false;
  double? olculenBoy;
  double? guven;
  String durum = "Kamera baslatiliyor...";

  // [DUZELTME] dispose sonrasi notifyListeners() cagrilmasini onlemek icin flag
  bool _disposed = false;

  @override
  void notifyListeners() {
    if (!_disposed) super.notifyListeners();
  }

  Future<void> kameraBaslat() async {
    try {
      final cameras = await availableCameras();
      if (cameras.isEmpty) {
        durum = "Kamera bulunamadi.";
        notifyListeners();
        return;
      }

      cameraController = CameraController(
        cameras.first,
        ResolutionPreset.medium,
        enableAudio: false,
      );

      await cameraController!.initialize();

      if (_disposed) return;

      kameraHazir = true;
      durum = "Bitkiyi kameraya goster, olc butonuna bas";
      notifyListeners();
    } catch (e) {
      if (_disposed) return;
      durum = "Kamera hatasi: $e";
      notifyListeners();
    }
  }

  Future<void> olc({int? potId}) async {
    if (!kameraHazir || analizediliyor || cameraController == null) return;

    analizediliyor = true;
    durum = "Analiz yapiliyor...";
    olculenBoy = null;
    guven = null;
    notifyListeners();

    try {
      final XFile foto = await cameraController!.takePicture();

      // [DUZELTME] 30 saniye timeout — sonsuza asili kalmaz
      final sonuc = await _apiService
          .measurePlantHeight(foto)
          .timeout(
            const Duration(seconds: 30),
            onTimeout: () => {
              'error': true,
              'message': 'Sunucu yanit vermedi (30s timeout). Baglantini kontrol et.',
            },
          );

      if (_disposed) return;

      if (sonuc == null) {
        durum = "Gorsel yuklenemedi veya sunucuya ulasilamadi";
      } else if (sonuc['error'] == true) {
        final kod = sonuc['status_code'];
        final msg = sonuc['message'] ?? 'Bilinmeyen hata';
        durum = kod != null ? "Hata $kod: $msg" : msg;
      } else {
        olculenBoy = (sonuc['estimated_height_cm'] ?? 0.0).toDouble();
        guven = ((sonuc['confidence'] ?? 0.0) * 100).toDouble();
        durum = "Olcum tamamlandi!";
      }
    } catch (e) {
      if (_disposed) return;
      durum = "Hata: $e";
    }

    if (_disposed) return;
    analizediliyor = false;
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    cameraController?.dispose();
    super.dispose();
  }
}