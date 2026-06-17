import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../viewmodels/pot_detail_viewmodel.dart';

class PotDetailView extends StatelessWidget {
  final int potId;
  const PotDetailView({super.key, required this.potId});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => PotDetailViewModel()..verileriYukle(potId),
      child: Consumer<PotDetailViewModel>(
        builder: (context, vm, _) => Scaffold(
          backgroundColor: const Color(0xFFF5F5F5),
          appBar: AppBar(
            title: Text(vm.plantData?['plant']?['name'] ?? "Saksı Detayı",
                style: const TextStyle(fontWeight: FontWeight.bold)),
            centerTitle: true,
            backgroundColor: Colors.white,
            elevation: 0,
            actions: [
              IconButton(icon: const Icon(Icons.refresh), onPressed: () => vm.verileriYukle(potId))
            ],
          ),
          body: vm.isLoading
              ? const Center(child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircularProgressIndicator(color: Color(0xFF2E7D32)),
                    SizedBox(height: 20),
                    Text("Saksı bilgileri yükleniyor...", style: TextStyle(color: Colors.grey)),
                  ]))
              : vm.errorMessage != null
                  ? _buildHata(context, vm)
                  : _buildIcerik(context, vm),
        ),
      ),
    );
  }

  Widget _buildHata(BuildContext context, PotDetailViewModel vm) => Center(
        child: Padding(
          padding: const EdgeInsets.all(30),
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            const CircleAvatar(radius: 40, backgroundColor: Color(0xFFFFEBEE),
                child: Icon(Icons.error_outline, color: Colors.red, size: 40)),
            const SizedBox(height: 20),
            const Text("Bir Hata Oluştu", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            Text(vm.errorMessage!, textAlign: TextAlign.center, style: const TextStyle(color: Colors.grey)),
            const SizedBox(height: 30),
            ElevatedButton.icon(
              onPressed: () => vm.verileriYukle(potId),
              icon: const Icon(Icons.refresh, color: Colors.white),
              label: const Text("Tekrar Dene", style: TextStyle(color: Colors.white)),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF2E7D32),
                minimumSize: const Size(200, 50),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
              ),
            ),
          ]),
        ),
      );

  Widget _buildIcerik(BuildContext context, PotDetailViewModel vm) => SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          if (vm.plantData != null) _buildBitkiKarti(vm),
          const SizedBox(height: 20),
          if (vm.statusData != null) ...[
            const Text("Sensör Verileri", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            _buildSensorGrid(vm),
            const SizedBox(height: 20),
            _buildSulamaDurumu(vm),
          ],
          const SizedBox(height: 20),
          _buildSaglikAnalizi(context, vm),
          const SizedBox(height: 20),
        ]),
      );

  Widget _buildBitkiKarti(PotDetailViewModel vm) {
    final plant = vm.plantData?['plant'];
    if (plant == null) return const SizedBox.shrink();
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)]),
      child: Row(children: [
        Container(width: 70, height: 70,
            decoration: BoxDecoration(color: const Color(0xFFE8F5E9), borderRadius: BorderRadius.circular(15)),
            child: const Icon(Icons.eco, color: Color(0xFF2E7D32), size: 40)),
        const SizedBox(width: 15),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(plant['name'] ?? "Bilinmeyen Bitki",
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          Text(plant['species'] ?? plant['category'] ?? "",
              style: const TextStyle(color: Colors.grey, fontSize: 13)),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(color: const Color(0xFFE8F5E9), borderRadius: BorderRadius.circular(20)),
            child: Text("Saksı #$potId", style: const TextStyle(color: Color(0xFF2E7D32), fontSize: 12)),
          ),
        ])),
      ]),
    );
  }

  Widget _buildSensorGrid(PotDetailViewModel vm) {
    final s = vm.statusData!;
    return GridView.count(
      crossAxisCount: 2, shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: 12, mainAxisSpacing: 12, childAspectRatio: 1.4,
      children: [
        _sensorKart(Icons.water_drop_outlined, "Toprak Nemi",
            s['soil_moisture'] != null ? "%${(s['soil_moisture'] as num).toStringAsFixed(1)}" : "--",
            vm.nemRengi(s['soil_moisture'])),
        _sensorKart(Icons.thermostat_outlined, "Sıcaklık",
            s['temperature'] != null ? "${(s['temperature'] as num).toStringAsFixed(1)}°C" : "--",
            const Color(0xFFFF7043)),
        _sensorKart(Icons.air_outlined, "Nem",
            s['humidity'] != null ? "%${(s['humidity'] as num).toStringAsFixed(1)}" : "--",
            const Color(0xFF29B6F6)),
        _sensorKart(Icons.light_mode_outlined, "Işık",
            (s['light_level'] ?? s['light']) != null ? "${((s['light_level'] ?? s['light']) as num).toStringAsFixed(0)} lux" : "--",
            const Color(0xFFFFCA28)),
      ],
    );
  }

  Widget _sensorKart(IconData ikon, String baslik, String deger, Color renk) => Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16),
            boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 8)]),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          CircleAvatar(radius: 18, backgroundColor: renk.withOpacity(0.15),
              child: Icon(ikon, color: renk, size: 18)),
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(deger, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            Text(baslik, style: const TextStyle(color: Colors.grey, fontSize: 12)),
          ]),
        ]),
      );

  Widget _buildSulamaDurumu(PotDetailViewModel vm) {
    final ws = vm.statusData!['watering_status'] ?? vm.statusData!['needs_watering'];
    final lastWatered = vm.statusData!['last_watered'];
    final sulamaGerekli = ws == true || ws == 'needed';
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: sulamaGerekli ? const Color(0xFFE3F2FD) : const Color(0xFFE8F5E9),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: sulamaGerekli ? const Color(0xFF90CAF9) : const Color(0xFFC8E6C9)),
      ),
      child: Row(children: [
        CircleAvatar(radius: 22,
            backgroundColor: sulamaGerekli ? const Color(0xFF1565C0) : const Color(0xFF2E7D32),
            child: Icon(sulamaGerekli ? Icons.water_drop : Icons.check_circle_outline,
                color: Colors.white, size: 22)),
        const SizedBox(width: 15),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(sulamaGerekli ? "Sulama Gerekiyor" : "Sulama Durumu İyi",
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
          if (lastWatered != null)
            Text("Son sulama: $lastWatered", style: const TextStyle(color: Colors.grey, fontSize: 13)),
        ])),
      ]),
    );
  }

  String _hastalikAdi(String key) {
    const map = {
      'saglikli': 'Sağlıklı',
      'bakteriyel_leke': 'Bakteriyel Leke',
      'yaprak_lekesi': 'Yaprak Lekesi',
      'yaprak_kufu': 'Yaprak Küfü',
      'erken_yaniklik': 'Erken Yanıklık',
      'gec_yaniklik': 'Geç Yanıklık',
      'geç_yaniklik': 'Geç Yanıklık',
      'sararma': 'Sararma',
      'Leaf Spot': 'Yaprak Lekesi',
      'unhealthy': 'Sağlıksız',
      'healthy': 'Sağlıklı',
    };
    return map[key] ?? key;
  }

  Widget _buildSaglikAnalizi(BuildContext context, PotDetailViewModel vm) {
    final h = vm.healthData?['data'] ?? vm.healthData;
    final saglikli = h?['health_status'] == 'healthy' || h?['disease_detected'] == false;
    final topPredictions = h?['top_predictions'] as List<dynamic>?;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text("Sağlık Analizi", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),

        if (h != null) ...[
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: saglikli ? const Color(0xFFC8E6C9) : const Color(0xFFFFCDD2),
              ),
              boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 8)],
            ),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

              // Tahmin + güven
              Row(children: [
                CircleAvatar(
                  radius: 22,
                  backgroundColor: saglikli ? const Color(0xFFE8F5E9) : const Color(0xFFFFEBEE),
                  child: Icon(
                    saglikli ? Icons.favorite : Icons.warning_amber_rounded,
                    color: saglikli ? const Color(0xFF2E7D32) : Colors.red,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(
                    _hastalikAdi(h['disease_name'] ?? h['health_status'] ?? ''),
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 17,
                      color: saglikli ? const Color(0xFF2E7D32) : Colors.red,
                    ),
                  ),
                  if (h['confidence'] != null)
                    Text(
                      "Güven: %${((h['confidence'] as num) * 100).toStringAsFixed(1)}",
                      style: const TextStyle(color: Colors.grey, fontSize: 13),
                    ),
                ])),
              ]),

              // Tüm olasılıklar
              if (topPredictions != null && topPredictions.isNotEmpty) ...[
                const SizedBox(height: 16),
                const Divider(),
                const SizedBox(height: 8),
                const Text("Tüm Olasılıklar",
                    style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14, color: Colors.grey)),
                const SizedBox(height: 10),
                ...topPredictions.map((p) {
                  final className = p['class'] ?? '';
                  final conf = (p['confidence'] as num).toDouble();
                  final isTop = topPredictions.indexOf(p) == 0;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Row(children: [
                        Expanded(
                          child: Text(
                            _hastalikAdi(className),
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: isTop ? FontWeight.bold : FontWeight.normal,
                              color: isTop ? const Color(0xFF2E7D32) : Colors.black87,
                            ),
                          ),
                        ),
                        Text(
                          "%${(conf * 100).toStringAsFixed(1)}",
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: isTop ? FontWeight.bold : FontWeight.normal,
                            color: isTop ? const Color(0xFF2E7D32) : Colors.black54,
                          ),
                        ),
                        if (isTop) ...[
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: const Color(0xFF2E7D32),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Text("TAHMİN",
                                style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
                          ),
                        ],
                      ]),
                      const SizedBox(height: 4),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(
                          value: conf,
                          minHeight: 6,
                          backgroundColor: Colors.grey.shade200,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            isTop
                                ? (saglikli ? const Color(0xFF2E7D32) : Colors.red)
                                : Colors.grey.shade400,
                          ),
                        ),
                      ),
                    ]),
                  );
                }),
              ],
            ]),
          ),
          const SizedBox(height: 12),
        ],

        // Hata mesajı
        if (vm.analysisError != null) ...[
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFFFEBEE),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(children: [
              const Icon(Icons.error_outline, color: Colors.red, size: 18),
              const SizedBox(width: 8),
              Expanded(
                child: Text(vm.analysisError!,
                    style: const TextStyle(color: Colors.red, fontSize: 13)),
              ),
            ]),
          ),
          const SizedBox(height: 12),
        ],

        // Buton
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: vm.isAnalyzing ? null : () => vm.saglikAnaliziYap(potId),
            icon: vm.isAnalyzing
                ? const SizedBox(
                    width: 18, height: 18,
                    child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                : const Icon(Icons.camera_alt, color: Colors.white),
            label: Text(
              vm.isAnalyzing
                  ? "Analiz ediliyor..."
                  : h != null ? "Yeniden Analiz Et" : "Fotoğraf Çek & Analiz Et",
              style: const TextStyle(color: Colors.white, fontSize: 15),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF2E7D32),
              minimumSize: const Size(double.infinity, 52),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
            ),
          ),
        ),
      ],
    );
  }
}