import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/foundation.dart' show kIsWeb;
import '../viewmodels/canli_olcum_viewmodel.dart';

class CanliOlcumView extends StatelessWidget {
  const CanliOlcumView({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => CanliOlcumViewModel(),
      child: Consumer<CanliOlcumViewModel>(
        builder: (context, vm, _) => Scaffold(
          backgroundColor: const Color(0xFFF8F9FA),
          appBar: AppBar(
            title: const Text("Canlı Boy Ölçüm",
                style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
            backgroundColor: Colors.white,
            elevation: 0,
            centerTitle: true,
            iconTheme: const IconThemeData(color: Colors.black),
          ),
          body: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text("Kamera ile Ölçüm",
                      style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  const Text("Fotoğraf çek, YZ anında boy hesaplasın",
                      style: TextStyle(color: Colors.grey)),
                  const SizedBox(height: 20),
                  Stack(
                    children: [
                      _fotografOnizleme(vm),
                      if (vm.analizediliyor)
                        Positioned.fill(
                          child: Container(
                            decoration: BoxDecoration(
                              color: Colors.black.withOpacity(0.4),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: const Center(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  CircularProgressIndicator(color: Colors.white),
                                  SizedBox(height: 12),
                                  Text("Analiz ediliyor...",
                                      style: TextStyle(color: Colors.white, fontSize: 16)),
                                ],
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  _sonucKarti(vm),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: vm.analizediliyor ? null : () => vm.fotografCek(context),
                      icon: const Icon(Icons.camera_alt, color: Colors.white),
                      label: Text(
                        vm.cekilenFoto == null ? "FOTOĞRAF ÇEK" : "YENİDEN ÇEK",
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF2E7D32),
                        padding: const EdgeInsets.all(16),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.orange.shade50,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.orange.shade200),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.info_outline, color: Colors.orange.shade700, size: 20),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            "Referans: 9 cm saksı kullanılıyor. Saksı fotoğrafta tam görünmeli.",
                            style: TextStyle(color: Colors.orange.shade800, fontSize: 13),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _fotografOnizleme(CanliOlcumViewModel vm) {
    if (vm.cekilenFoto == null) {
      return Container(
        width: double.infinity, height: 320,
        decoration: BoxDecoration(color: Colors.grey.shade200, borderRadius: BorderRadius.circular(20)),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.camera_alt, size: 64, color: Colors.grey.shade400),
            const SizedBox(height: 16),
            Text("Fotoğraf çekmek için\naşağıdaki butona bas",
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey.shade500, fontSize: 16)),
          ],
        ),
      );
    }
    if (kIsWeb) {
      return FutureBuilder<Uint8List>(
        future: vm.cekilenFoto!.readAsBytes(),
        builder: (_, snapshot) => snapshot.hasData
            ? ClipRRect(borderRadius: BorderRadius.circular(20),
                child: Image.memory(snapshot.data!, width: double.infinity, height: 320, fit: BoxFit.cover))
            : const Center(child: CircularProgressIndicator()),
      );
    }
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: Image.file(File(vm.cekilenFoto!.path), width: double.infinity, height: 320, fit: BoxFit.cover),
    );
  }

  Widget _sonucKarti(CanliOlcumViewModel vm) {
    if (vm.analizediliyor) {
      return Container(
        width: double.infinity, padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20),
            boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)]),
        child: const Column(children: [
          CircularProgressIndicator(color: Colors.green),
          SizedBox(height: 16),
          Text("YZ analiz yapıyor...", style: TextStyle(fontSize: 16, color: Colors.grey)),
        ]),
      );
    }
    if (vm.hazir && vm.olculenBoy != null) {
      return Container(
        width: double.infinity, padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Colors.white, borderRadius: BorderRadius.circular(20),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)],
          border: Border.all(color: Colors.green.shade100, width: 2),
        ),
        child: Column(children: [
          Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            const Icon(Icons.check_circle, color: Colors.green, size: 24),
            const SizedBox(width: 8),
            Text("Analiz Tamamlandı",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.green.shade700)),
          ]),
          const SizedBox(height: 16),
          Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
            Column(children: [
              const Icon(Icons.straighten, color: Colors.green, size: 32),
              const SizedBox(height: 8),
              Text("${vm.olculenBoy!.toStringAsFixed(1)} cm",
                  style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.green)),
              const Text("Tahmini Boy", style: TextStyle(color: Colors.grey, fontSize: 12)),
            ]),
            Container(width: 1, height: 60, color: Colors.grey.shade200),
            Column(children: [
              const Icon(Icons.verified, color: Colors.blue, size: 32),
              const SizedBox(height: 8),
              Text("%${vm.guven!.toStringAsFixed(1)}",
                  style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.blue)),
              const Text("Doğruluk", style: TextStyle(color: Colors.grey, fontSize: 12)),
            ]),
          ]),
        ]),
      );
    }
    return Container(
      width: double.infinity, padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.grey.shade50, borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: const Text("Fotoğraf çektikten sonra\nanaliz sonucu burada görünecek",
          textAlign: TextAlign.center, style: TextStyle(color: Colors.grey)),
    );
  }
}
