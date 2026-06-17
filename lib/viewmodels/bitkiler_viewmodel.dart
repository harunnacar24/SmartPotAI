import 'package:flutter/material.dart';
import '../services/api_service.dart';

class BitkilerViewModel extends ChangeNotifier {
  final ApiService _apiService = ApiService();

  List<String> kategoriler = ["Tümü"];
  List<Map<String, dynamic>> bitkiler = [];
  int selectedCategoryIndex = 0;
  bool yukleniyor = false;
  bool aramaYapiliyor = false;
  String searchQuery = "";

  BitkilerViewModel() {
    init();
  }

  Future<void> init() async {
    await kategorileriGetir();
    await bitkileriGetir(); 
  }

  List<Map<String, dynamic>> get filtrelenmis {
    if (searchQuery.isEmpty) {
       if (selectedCategoryIndex == 0) return bitkiler;
       return bitkiler.where((b) =>
         b['category']?.toString().toLowerCase() ==
         kategoriler[selectedCategoryIndex].toLowerCase()).toList();
    }
    return bitkiler.where((b) => b['name'].toString().toLowerCase().contains(searchQuery.toLowerCase())).toList();
  }

  Future<void> bitkileriGetir() async {
    yukleniyor = true;
    notifyListeners();
    try {
      final data = await _apiService.getAllPlants();
      if (data != null) {
        bitkiler = List<Map<String, dynamic>>.from(data);
      }
    } catch (e) {
      debugPrint("Bitki getirme hatası: $e");
    }
    yukleniyor = false;
    notifyListeners();
  }

  Future<void> kategorileriGetir() async {
    try {
      final data = await _apiService.getPlantCategories();
      if (data != null) {
        kategoriler = ["Tümü", ...data.map((e) => e['name'].toString())];
      }
    } catch (e) {
      debugPrint("Kategori hatası: $e");
    }
    notifyListeners();
  }

  Future<void> bitkileriAra(String query) async {
    searchQuery = query;
    if (query.trim().isEmpty) {
      await bitkileriGetir();
      return;
    }
    aramaYapiliyor = true;
    notifyListeners();
    try {
      final data = await _apiService.searchPlants(query);
      if (data != null) {
        bitkiler = List<Map<String, dynamic>>.from(data);
      }
    } catch (e) {
      debugPrint("Arama hatası: $e");
    }
    aramaYapiliyor = false;
    notifyListeners();
  }

  void setCategory(int index) {
    selectedCategoryIndex = index;
    notifyListeners();
  }
}