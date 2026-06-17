import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../services/api_service.dart';

class TaraViewModel extends ChangeNotifier {
  final ApiService _apiService = ApiService();
  final ImagePicker _picker = ImagePicker();

  XFile? secilenXFile;
  bool yukleniyor = false;
  String? hataMesaji; // [DUZELTME] hata mesaji artik tutuldu

  Future<void> resimSec(ImageSource kaynak) async {
    try {
      final XFile? image = await _picker.pickImage(
        source: kaynak,
        maxWidth: 1024,
        imageQuality: 70,
      );
      if (image != null) {
        secilenXFile = image;
        hataMesaji = null;
        notifyListeners();
      }
    } catch (e) {
      debugPrint("Resim Secme Hatasi: $e");
    }
  }

  // [DUZELTME] Hata durumunda detayli mesaj donduruluyor
  // Donus: {'boy': ..., 'guven': ...} basaridaysa
  //        {'error': true, 'message': '...'} API hatasiysa
  //        null fotoğraf yoksa
  Future<Map<String, dynamic>?> boyuOlc({int? potId}) async {
    if (secilenXFile == null) return null;

    yukleniyor = true;
    hataMesaji = null;
    notifyListeners();

    final sonuc = await _apiService.measurePlantHeight(secilenXFile!);

    yukleniyor = false;
    notifyListeners();

    if (sonuc == null) {
      hataMesaji = "Gorsel yuklenemedi veya baglanti hatasi.";
      notifyListeners();
      return null;
    }

    // API hata bilgisi dondu mu?
    if (sonuc['error'] == true) {
      final kod = sonuc['status_code'];
      final msg = sonuc['message'] ?? 'Bilinmeyen hata';
      hataMesaji = kod != null ? "API Hata $kod: $msg" : "API Hatasi: $msg";
      notifyListeners();
      return {'error': true, 'message': hataMesaji};
    }

    return {
      'boy': (sonuc['estimated_height_cm'] ?? 0.0).toDouble(),
      'guven': ((sonuc['confidence'] ?? 0.0) * 100).toDouble(),
    };
  }
}