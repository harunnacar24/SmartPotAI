import 'package:flutter/material.dart';
import '../models/saksi_model.dart';

class SaksiViewModel extends ChangeNotifier {
  // Figma ve React kodlarındaki verilere göre liste
  List<SaksiModel> saksilar = [
    SaksiModel(
      id: "1",
      isim: "Monstera Deliciosa",
      tur: "İç Mekan",
      nem: 52.0,
      sicaklik: 22.0,
      suDeposu: 75.0,
      isik: 68.0,
      isHealthy: true,
    ),
    SaksiModel(
      id: "2",
      isim: "Yılan Bitkisi",
      tur: "İç Mekan",
      nem: 38.0,
      sicaklik: 21.0,
      suDeposu: 45.0,
      isik: 45.0,
      isHealthy: false,
    ),
    SaksiModel(
      id: "3",
      isim: "Pothos",
      tur: "İç Mekan",
      nem: 65.0,
      sicaklik: 23.0,
      suDeposu: 90.0,
      isik: 72.0,
      isHealthy: true,
    ),
  ];

  // React: handleWaterNow fonksiyonu karşılığı
  void sulamaYap(String id) {
    int index = saksilar.indexWhere((s) => s.id == id);
    if (index != -1) {
      saksilar[index].nem = 70.0; // Sulama sonrası nem artar
      saksilar[index].isHealthy = true;
      notifyListeners(); // SwiftUI: objectWillChange.send()
    }
  }
}