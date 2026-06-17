import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../viewmodels/setup_check_viewmodel.dart';
import 'pot_detail_view.dart';

class SetupCheckView extends StatelessWidget {
  final int potId;
  final String deviceId;
  const SetupCheckView({super.key, required this.potId, required this.deviceId});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => SetupCheckViewModel()..setupKontrolEt(potId),
      child: Consumer<SetupCheckViewModel>(
        builder: (context, vm, _) => Scaffold(
          backgroundColor: Colors.white,
          appBar: AppBar(
            title: const Text("Saksı Kurulum Kontrolü", style: TextStyle(fontWeight: FontWeight.bold)),
            centerTitle: true, backgroundColor: Colors.white, elevation: 0,
            automaticallyImplyLeading: false,
          ),
          body: vm.isLoading
              ? const Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                  CircularProgressIndicator(color: Color(0xFF2E7D32)),
                  SizedBox(height: 20),
                  Text("Saksı kontrol ediliyor...", style: TextStyle(color: Colors.grey, fontSize: 16)),
                  SizedBox(height: 8),
                  Text("Bu birkaç saniye sürebilir", style: TextStyle(color: Colors.grey, fontSize: 13)),
                ]))
              : vm.errorMessage != null
                  ? _buildHata(context, vm)
                  : _buildSonuc(context, vm),
        ),
      ),
    );
  }

  Widget _buildHata(BuildContext context, SetupCheckViewModel vm) => Center(
        child: Padding(padding: const EdgeInsets.all(30), child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          const CircleAvatar(radius: 40, backgroundColor: Color(0xFFFFEBEE),
              child: Icon(Icons.wifi_off, color: Colors.red, size: 40)),
          const SizedBox(height: 20),
          const Text("Bağlantı Hatası", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),
          Text(vm.errorMessage!, textAlign: TextAlign.center, style: const TextStyle(color: Colors.grey)),
          const SizedBox(height: 30),
          ElevatedButton.icon(
            onPressed: () => vm.setupKontrolEt(potId),
            icon: const Icon(Icons.refresh, color: Colors.white),
            label: const Text("Tekrar Dene", style: TextStyle(color: Colors.white)),
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF2E7D32),
                minimumSize: const Size(200, 50),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15))),
          ),
        ])),
      );

  Widget _buildSonuc(BuildContext context, SetupCheckViewModel vm) => SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(children: [
          const SizedBox(height: 10),
          CircleAvatar(
            radius: 45,
            backgroundColor: vm.tumKontrollerTamam ? const Color(0xFFE8F5E9) : const Color(0xFFFFF8E1),
            child: Icon(vm.tumKontrollerTamam ? Icons.check_circle : Icons.warning_amber,
                color: vm.tumKontrollerTamam ? const Color(0xFF2E7D32) : Colors.orange, size: 50),
          ),
          const SizedBox(height: 16),
          Text(vm.tumKontrollerTamam ? "Her Şey Hazır! 🌱" : "Bazı Ayarlar Gerekiyor",
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Text(vm.tumKontrollerTamam ? "Saksın kullanıma hazır." : "Aşağıdaki uyarıları kontrol et.",
              style: const TextStyle(color: Colors.grey)),
          const SizedBox(height: 30),
          _kontrolKarti(Icons.light_mode_outlined, "Işık",
              vm.setupData!['light_ok'] == true ? "Işık seviyesi yeterli" : "Bitkini daha aydınlık bir yere taşı",
              vm.setupData!['light_ok'] == true),
          const SizedBox(height: 12),
          _kontrolKarti(Icons.water_drop_outlined, "Toprak Nemi",
              vm.setupData!['moisture_ok'] == true ? "Nem seviyesi uygun" : "Toprağın çok kuru, sulama gerekebilir",
              vm.setupData!['moisture_ok'] == true),
          const SizedBox(height: 12),
          _kontrolKarti(Icons.thermostat_outlined, "Sıcaklık",
              vm.setupData!['temperature_ok'] == true ? "Sıcaklık ideal aralıkta" : "Sıcaklık uygun değil, yer değiştirmeyi dene",
              vm.setupData!['temperature_ok'] == true),
          const SizedBox(height: 12),
          _kontrolKarti(Icons.wifi_outlined, "Bağlantı",
              vm.setupData!['connection_ok'] == true ? "Saksı bağlantısı stabil" : "Saksı sinyal zayıf, WiFi'ye yaklaştır",
              vm.setupData!['connection_ok'] == true),
          const SizedBox(height: 40),
          ElevatedButton.icon(
            onPressed: () => Navigator.pushReplacement(context,
                MaterialPageRoute(builder: (_) => PotDetailView(potId: potId))),
            icon: const Icon(Icons.arrow_forward, color: Colors.white),
            label: Text(vm.tumKontrollerTamam ? "Saksıyı Görüntüle" : "Yine de Devam Et",
                style: const TextStyle(color: Colors.white, fontSize: 16)),
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF2E7D32),
                minimumSize: const Size(double.infinity, 55),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15))),
          ),
          const SizedBox(height: 12),
          TextButton.icon(
            onPressed: () => vm.setupKontrolEt(potId),
            icon: const Icon(Icons.refresh, color: Colors.grey),
            label: const Text("Tekrar Kontrol Et", style: TextStyle(color: Colors.grey)),
          ),
          const SizedBox(height: 20),
        ]),
      );

  Widget _kontrolKarti(IconData ikon, String baslik, String aciklama, bool tamam) => Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: tamam ? const Color(0xFFE8F5E9) : const Color(0xFFFFF8E1),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: tamam ? const Color(0xFFC8E6C9) : const Color(0xFFFFE082)),
        ),
        child: Row(children: [
          CircleAvatar(radius: 22, backgroundColor: tamam ? const Color(0xFF2E7D32) : Colors.orange,
              child: Icon(ikon, color: Colors.white, size: 22)),
          const SizedBox(width: 15),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(baslik, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
            const SizedBox(height: 3),
            Text(aciklama, style: const TextStyle(color: Colors.grey, fontSize: 13)),
          ])),
          Icon(tamam ? Icons.check_circle : Icons.warning_amber,
              color: tamam ? const Color(0xFF2E7D32) : Colors.orange),
        ]),
      );
}
