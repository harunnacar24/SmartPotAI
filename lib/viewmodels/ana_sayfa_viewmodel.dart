import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../services/api_service.dart';

class AnaSayfaViewModel extends ChangeNotifier {
  final ApiService _apiService = ApiService();
  final ImagePicker _picker = ImagePicker();

  int currentPage = 0;
  bool taramaYapiliyor = false;
  bool bitkilerYukleniyor = false;
  List<Map<String, dynamic>> icMekanBitkiler = [];
  List<Map<String, dynamic>> kolayBitkiler = [];

  final List<String> _icMekanIsimleri = ['marginata', 'yuka', 'salon palmiyesi'];
  final List<String> _kolayIsimleri = ['devetabanı', 'spatifilyum', 'şeflera'];

  final List<Map<String, dynamic>> bannerData = [
    {
      "title": "Her Yerden Kontrol Edin",
      "subtitle": "WiFi bağlantısı ile bitkilerinizi uzaktan takip edin",
      "icon": Icons.wifi,
      "image": "https://images.unsplash.com/photo-1518531933037-91b2f5f229cc?q=80&w=1000",
    },
    {
      "title": "Yapay Zeka ile Bitki Bakımı",
      "subtitle": "Bitkileriniz için en iyi bakım önerilerini yapay zeka ile alın",
      "icon": Icons.auto_awesome,
      "image": "https://images.unsplash.com/photo-1550751827-4bd374c3f58b?q=80&w=1000",
    },
  ];

  AnaSayfaViewModel() {
    bitkileriGetir();
  }

  Future<void> bitkileriGetir() async {
    bitkilerYukleniyor = true;
    notifyListeners();
    try {
      final data = await _apiService.getAllPlants();
      if (data != null) {
        final tumBitkiler = List<Map<String, dynamic>>.from(data);

        icMekanBitkiler = _icMekanIsimleri
            .map((isim) => tumBitkiler.firstWhere(
                  (b) => b['name'].toString().toLowerCase().contains(isim),
                  orElse: () => {},
                ))
            .where((b) => b.isNotEmpty)
            .toList();

        kolayBitkiler = _kolayIsimleri
            .map((isim) => tumBitkiler.firstWhere(
                  (b) => b['name'].toString().toLowerCase().contains(isim),
                  orElse: () => {},
                ))
            .where((b) => b.isNotEmpty)
            .toList();
      }
    } catch (e) {
      debugPrint("Ana sayfa bitki hatası: $e");
    }
    bitkilerYukleniyor = false;
    notifyListeners();
  }

  void setCurrentPage(int index) {
    currentPage = index;
    notifyListeners();
  }

  Future<Map<String, dynamic>?> misafirTara() async {
    final XFile? foto = await _picker.pickImage(
      source: ImageSource.camera,
      maxWidth: 1024,
      imageQuality: 80,
    );
    if (foto == null) return null;
    taramaYapiliyor = true;
    notifyListeners();
    final sonuc = await _apiService.guestScan(foto);
    taramaYapiliyor = false;
    notifyListeners();
    final data = sonuc?['data'] ?? sonuc;
    return data != null ? {'sonuc': data, 'foto': foto} : null;
  }
}