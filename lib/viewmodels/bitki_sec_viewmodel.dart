import 'package:flutter/material.dart';
import '../services/api_service.dart';

class BitkiSecViewModel extends ChangeNotifier {
  final ApiService _apiService = ApiService();

  List<Map<String, dynamic>> bitkiler = [];
  List<Map<String, dynamic>> filtrelenmis = [];
  Map<String, dynamic>? secilenBitki;
  bool yukleniyor = true;
  bool ataniyor = false;

  Future<void> bitkileriGetir() async {
    yukleniyor = true;
    notifyListeners();
    final data = await _apiService.getAllPlants();
    if (data != null) {
      bitkiler = List<Map<String, dynamic>>.from(data);
      filtrelenmis = bitkiler;
    }
    yukleniyor = false;
    notifyListeners();
  }

  void ara(String query) {
    filtrelenmis = query.isEmpty
        ? bitkiler
        : bitkiler
            .where((b) => b['name']
                .toString()
                .toLowerCase()
                .contains(query.toLowerCase()))
            .toList();
    notifyListeners();
  }

  void bitkiSec(Map<String, dynamic> bitki) {
    secilenBitki = bitki;
    notifyListeners();
  }

  Future<bool> bitkiAta(int potId) async {
    if (secilenBitki == null) return false;
    ataniyor = true;
    notifyListeners();
    final plantId = secilenBitki!['id'] as int;
    final basarili = await _apiService.assignPlantToPot(potId, plantId);
    ataniyor = false;
    notifyListeners();
    return basarili;
  }
}