import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../services/api_service.dart';

class CanliOlcumViewModel extends ChangeNotifier {
  final ApiService _apiService = ApiService();
  final ImagePicker _picker = ImagePicker();

  XFile? cekilenFoto;
  bool analizediliyor = false;
  double? olculenBoy;
  double? guven;
  bool hazir = false;

  Future<void> fotografCek(BuildContext context) async {
    try {
      final XFile? foto = await _picker.pickImage(
        source: ImageSource.camera,
        maxWidth: 1024,
        imageQuality: 80,
      );
      if (foto != null) {
        cekilenFoto = foto;
        olculenBoy = null;
        guven = null;
        hazir = false;
        notifyListeners();
        await analizeEt(foto, context);
      }
    } catch (e) {
      debugPrint("Kamera Hatası: $e");
    }
  }

  Future<void> analizeEt(XFile foto, BuildContext context) async {
    analizediliyor = true;
    notifyListeners();

    final sonuc = await _apiService.measurePlantHeight(foto);

    analizediliyor = false;
    if (sonuc != null) {
      olculenBoy = (sonuc['estimated_height_cm'] ?? 0.0).toDouble();
      guven = ((sonuc['confidence'] ?? 0.0) * 100).toDouble();
      hazir = true;
    }
    notifyListeners();
  }
}
