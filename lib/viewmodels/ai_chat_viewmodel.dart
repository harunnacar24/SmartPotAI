import 'package:flutter/material.dart';
import '../services/api_service.dart';

class AiChatViewModel extends ChangeNotifier {
  final ApiService _apiService = ApiService();

  final List<Map<String, String>> mesajlar = [];
  bool isLoading = false;

  final List<String> oneriler = [
    "Yapraklar neden sarardı?",
    "Ne sıklıkla sulamalıyım?",
    "Hangi ışık koşullarını sever?",
    "Neden büyümüyor?",
  ];

  bool get bosEkran => mesajlar.isEmpty;
  bool get oneriGoster => mesajlar.length < 2 && !isLoading;

  Future<void> soruGonder(int plantId, String soru) async {
    if (soru.trim().isEmpty || isLoading) return;

    mesajlar.add({'role': 'user', 'text': soru.trim()});
    isLoading = true;
    notifyListeners();

    final cevap = await _apiService.memberChat(plantId: plantId, question: soru.trim());

    isLoading = false;
    if (cevap != null) {
      mesajlar.add({'role': 'ai', 'text': cevap});
    } else {
      mesajlar.add({'role': 'ai', 'text': 'Üzgünüm, şu an bir hata oluştu. Lütfen tekrar deneyin.'});
    }
    notifyListeners();
  }
}
