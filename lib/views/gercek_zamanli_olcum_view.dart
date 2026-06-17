import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:camera/camera.dart';
import '../viewmodels/gercek_zamanli_olcum_viewmodel.dart';

class GercekZamanliOlcumView extends StatelessWidget {
  const GercekZamanliOlcumView({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => GercekZamanliOlcumViewModel()..kameraBaslat(),
      child: Consumer<GercekZamanliOlcumViewModel>(
        builder: (context, vm, _) => Scaffold(
          backgroundColor: Colors.black,
          appBar: AppBar(
            backgroundColor: Colors.black,
            iconTheme: const IconThemeData(color: Colors.white),
            title: const Text("Gerçek Zamanlı Ölçüm",
                style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            centerTitle: true,
          ),
          body: Stack(children: [
            if (vm.kameraHazir && vm.cameraController != null)
              Positioned.fill(child: CameraPreview(vm.cameraController!))
            else
              const Positioned.fill(
                  child: Center(child: CircularProgressIndicator(color: Colors.white))),
            Positioned(
              top: 20, left: 20, right: 20,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.6), borderRadius: BorderRadius.circular(12)),
                child: Text(vm.durum,
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.white, fontSize: 14)),
              ),
            ),
            Center(
              child: Container(
                width: 220, height: 320,
                decoration: BoxDecoration(
                  border: Border.all(
                      color: vm.analizediliyor ? Colors.orange : Colors.green, width: 2.5),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: vm.analizediliyor
                    ? const Center(child: CircularProgressIndicator(color: Colors.orange))
                    : null,
              ),
            ),
            if (vm.olculenBoy != null)
              Positioned(
                top: 80, left: 20, right: 20,
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.75),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.green, width: 1.5),
                  ),
                  child: Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
                    Column(children: [
                      const Icon(Icons.straighten, color: Colors.green, size: 28),
                      const SizedBox(height: 4),
                      Text("${vm.olculenBoy!.toStringAsFixed(1)} cm",
                          style: const TextStyle(color: Colors.green, fontSize: 26, fontWeight: FontWeight.bold)),
                      const Text("Tahmini Boy", style: TextStyle(color: Colors.white60, fontSize: 12)),
                    ]),
                    Container(width: 1, height: 50, color: Colors.white24),
                    Column(children: [
                      const Icon(Icons.verified, color: Colors.blue, size: 28),
                      const SizedBox(height: 4),
                      Text("%${vm.guven!.toStringAsFixed(1)}",
                          style: const TextStyle(color: Colors.blue, fontSize: 26, fontWeight: FontWeight.bold)),
                      const Text("Doğruluk", style: TextStyle(color: Colors.white60, fontSize: 12)),
                    ]),
                  ]),
                ),
              ),
            Positioned(
              bottom: 50, left: 40, right: 40,
              child: Column(children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  margin: const EdgeInsets.only(bottom: 16),
                  decoration: BoxDecoration(
                    color: Colors.orange.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.orange.withOpacity(0.5)),
                  ),
                  child: const Text("Referans: 9 cm saksı — Çerçeve içine al",
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.orange, fontSize: 12)),
                ),
                GestureDetector(
                  onTap: vm.analizediliyor ? null : vm.olc,
                  child: Container(
                    width: 80, height: 80,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: vm.analizediliyor ? Colors.grey : Colors.white,
                      border: Border.all(
                          color: vm.analizediliyor ? Colors.grey : Colors.green, width: 4),
                    ),
                    child: vm.analizediliyor
                        ? const Center(child: CircularProgressIndicator(color: Colors.green, strokeWidth: 3))
                        : const Icon(Icons.center_focus_strong, color: Colors.green, size: 40),
                  ),
                ),
                const SizedBox(height: 8),
                const Text("Ölç", style: TextStyle(color: Colors.white, fontSize: 14)),
              ]),
            ),
          ]),
        ),
      ),
    );
  }
}
