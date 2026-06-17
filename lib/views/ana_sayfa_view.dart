import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'dart:async';
import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:image_picker/image_picker.dart';
import '../viewmodels/ana_sayfa_viewmodel.dart';
import 'bitki_detay_view.dart';

class AnaSayfaView extends StatelessWidget {
  const AnaSayfaView({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => AnaSayfaViewModel(),
      child: const _AnaSayfaBody(),
    );
  }
}

class _AnaSayfaBody extends StatefulWidget {
  const _AnaSayfaBody();

  @override
  State<_AnaSayfaBody> createState() => _AnaSayfaBodyState();
}

class _AnaSayfaBodyState extends State<_AnaSayfaBody> {
  final PageController _pageController = PageController();
  late Timer _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 3), (_) {
      final vm = context.read<AnaSayfaViewModel>();
      int next = vm.currentPage < vm.bannerData.length - 1
          ? vm.currentPage + 1
          : 0;
      vm.setCurrentPage(next);
      if (_pageController.hasClients) {
        _pageController.animateToPage(next,
            duration: const Duration(milliseconds: 800),
            curve: Curves.easeInOut);
      }
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    _pageController.dispose();
    super.dispose();
  }

  void _sonucGoster(Map<String, dynamic> sonuc, XFile foto) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Row(children: [
          Icon(Icons.eco, color: Colors.green),
          SizedBox(width: 8),
          Text("Bitki Analizi"),
        ]),
        content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: kIsWeb
                    ? FutureBuilder<Uint8List>(
                        future: foto.readAsBytes(),
                        builder: (_, snap) => snap.hasData
                            ? Image.memory(snap.data!,
                                height: 150, width: 250, fit: BoxFit.cover)
                            : const SizedBox(height: 150))
                    : Image.file(File(foto.path),
                        height: 150, width: 250, fit: BoxFit.cover),
              ),
              const SizedBox(height: 16),
              _sonucSatiri("🌿 Bitki", sonuc['plant_species']?.toString() ?? sonuc['plant']?.toString() ?? '-'),
              const SizedBox(height: 8),
              _sonucSatiri("💚 Sağlık", sonuc['health']?.toString() ?? '-'),
              const SizedBox(height: 8),
              _sonucSatiri("🎯 Doğruluk",
                  "%${((sonuc['confidence'] ?? 0.0) * 100).toStringAsFixed(1)}"),
            ]),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Tamam"))
        ],
      ),
    );
  }

  Widget _sonucSatiri(String label, String value) => Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.grey)),
          Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
        ],
      );

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<AnaSayfaViewModel>();
    return Scaffold(
      backgroundColor: Colors.white,
      body: SingleChildScrollView(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          _buildBanner(vm),
          const SizedBox(height: 25),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: GestureDetector(
              onTap: vm.taramaYapiliyor
                  ? null
                  : () async {
                      final result = await vm.misafirTara();
                      if (!context.mounted || result == null) return;
                      _sonucGoster(result['sonuc'], result['foto'] as XFile);
                    },
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                      colors: [Color(0xFF1B5E20), Color(0xFF2E7D32)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight),
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                        color: Colors.green.withOpacity(0.3),
                        blurRadius: 12,
                        offset: const Offset(0, 4))
                  ],
                ),
                child: Row(children: [
                  CircleAvatar(
                    radius: 28,
                    backgroundColor: Colors.white24,
                    child: vm.taramaYapiliyor
                        ? const SizedBox(
                            width: 24,
                            height: 24,
                            child: CircularProgressIndicator(
                                color: Colors.white, strokeWidth: 2))
                        : const Icon(Icons.document_scanner,
                            size: 28, color: Colors.white),
                  ),
                  const SizedBox(width: 16),
                  const Expanded(
                      child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                        Text("Bitkini Tara",
                            style: TextStyle(
                                color: Colors.white,
                                fontSize: 18,
                                fontWeight: FontWeight.bold)),
                        SizedBox(height: 4),
                        Text("Üye olmadan yapay zeka ile analiz et",
                            style: TextStyle(
                                color: Colors.white70, fontSize: 13)),
                      ])),
                  const Icon(Icons.arrow_forward_ios,
                      color: Colors.white70, size: 18),
                ]),
              ),
            ),
          ),
          const SizedBox(height: 25),
          _buildSectionHeader("İç Mekana Uygun Bitkiler",
              "Evinizdeki hava kalitesini artıran, bakımı kolay bitkiler"),
          vm.bitkilerYukleniyor
              ? const SizedBox(
                  height: 240,
                  child: Center(child: CircularProgressIndicator()))
              : _buildPlantList(context, vm.icMekanBitkiler),
          const SizedBox(height: 30),
          _buildSectionHeader("Bakımı Kolay Bitkiler",
              "Yeni başlayanlar için ideal, dayanıklı bitkiler"),
          vm.bitkilerYukleniyor
              ? const SizedBox(
                  height: 240,
                  child: Center(child: CircularProgressIndicator()))
              : _buildPlantList(context, vm.kolayBitkiler),
          const SizedBox(height: 100),
        ]),
      ),
    );
  }

  Widget _buildBanner(AnaSayfaViewModel vm) => SizedBox(
        height: 350,
        width: double.infinity,
        child: ClipRRect(
          borderRadius: const BorderRadius.only(
              bottomLeft: Radius.circular(45),
              bottomRight: Radius.circular(45)),
          child: Stack(children: [
            PageView.builder(
              controller: _pageController,
              onPageChanged: vm.setCurrentPage,
              itemCount: vm.bannerData.length,
              itemBuilder: (_, index) =>
                  Stack(fit: StackFit.expand, children: [
                Image.network(vm.bannerData[index]["image"], fit: BoxFit.cover),
                Container(color: const Color(0xFF2E7D32).withOpacity(0.85)),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 30),
                  child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(vm.bannerData[index]["icon"],
                            size: 80, color: Colors.white),
                        const SizedBox(height: 30),
                        Text(vm.bannerData[index]["title"],
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                                color: Colors.white,
                                fontSize: 28,
                                fontWeight: FontWeight.bold)),
                        const SizedBox(height: 15),
                        Text(vm.bannerData[index]["subtitle"],
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                                color: Colors.white70, fontSize: 16)),
                      ]),
                ),
              ]),
            ),
            Positioned(
              bottom: 25,
              left: 0,
              right: 0,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(
                    vm.bannerData.length,
                    (i) => Container(
                          height: 6,
                          width: vm.currentPage == i ? 20 : 6,
                          margin: const EdgeInsets.only(right: 6),
                          decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(10)),
                        )),
              ),
            ),
          ]),
        ),
      );

  Widget _buildSectionHeader(String title, String subtitle) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title,
              style: const TextStyle(
                  fontSize: 20, fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          Text(subtitle,
              style: const TextStyle(color: Colors.grey, fontSize: 13)),
        ]),
      );

  Widget _buildPlantList(
          BuildContext context, List<Map<String, dynamic>> bitkiler) =>
      SizedBox(
        height: 220,
        child: ListView.builder(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.only(left: 20, top: 15),
          itemCount: bitkiler.length,
          itemBuilder: (context, index) =>
              _plantCard(context, bitkiler[index]),
        ),
      );

  Widget _plantCard(BuildContext context, Map<String, dynamic> bitki) =>
      GestureDetector(
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => BitkiDetayView(bitki: bitki),
          ),
        ),
        child: Container(
          width: 160,
          margin: const EdgeInsets.only(right: 15),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                  color: Colors.black.withOpacity(0.05), blurRadius: 10)
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(20)),
                child: SizedBox(
                  height: 140,
                  width: double.infinity,
                  child: bitki['image'] != null
                      ? Image.network(
                          bitki['image'],
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => Container(
                            color: Colors.grey.shade100,
                            child: const Center(
                                child: Icon(Icons.eco,
                                    color: Colors.green, size: 40)),
                          ),
                        )
                      : Container(
                          color: Colors.grey.shade100,
                          child: const Center(
                              child: Icon(Icons.eco,
                                  color: Colors.green, size: 40)),
                        ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(12),
                child: Text(
                  bitki['name'] ?? '',
                  style: const TextStyle(
                      fontWeight: FontWeight.bold, fontSize: 14),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      );
}