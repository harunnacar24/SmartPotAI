import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/foundation.dart' show kIsWeb;
import '../viewmodels/tara_viewmodel.dart';
import 'gercek_zamanli_olcum_view.dart';
import 'ai_chat_view.dart';

class TaraView extends StatelessWidget {
  const TaraView({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => TaraViewModel(),
      child: Consumer<TaraViewModel>(
        builder: (context, vm, _) => Scaffold(
          backgroundColor: const Color(0xFFF8F9FA),
          appBar: AppBar(
            title: const Text("Saksı Tara",
                style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
            backgroundColor: Colors.white, elevation: 0, centerTitle: true,
          ),
          body: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(children: [
                const Text("Yapay Zeka ile Analiz",
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                const Text("Saksılarınızı referans alarak boy ölçün",
                    style: TextStyle(color: Colors.grey)),
                const SizedBox(height: 20),
                _gradientKart(
                  onTap: () => Navigator.push(context,
                      MaterialPageRoute(builder: (_) => const GercekZamanliOlcumView())),
                  colors: const [Color(0xFF2E7D32), Color(0xFF43A047)],
                  shadowColor: Colors.green,
                  icon: Icons.center_focus_strong,
                  title: "Gerçek Zamanlı Ölçüm",
                  subtitle: "Kamerayı tut, butona bas, anında ölç",
                ),
                const SizedBox(height: 20),
                _gradientKart(
                  onTap: () => Navigator.push(context,
                      MaterialPageRoute(builder: (_) => const AiChatView(plantId: 2, plantName: "Bitkim"))),
                  colors: const [Color(0xFF1565C0), Color(0xFF1E88E5)],
                  shadowColor: Colors.blue,
                  icon: Icons.smart_toy_outlined,
                  title: "AI Bitki Asistanı",
                  subtitle: "Bitkine sor, anında cevap al",
                ),
                const SizedBox(height: 20),
                if (vm.secilenXFile != null) ...[
                  Container(
                    margin: const EdgeInsets.only(bottom: 20),
                    width: double.infinity, height: 300,
                    decoration: BoxDecoration(
                        color: Colors.black12, borderRadius: BorderRadius.circular(20)),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(20),
                      child: _onizleme(vm),
                    ),
                  ),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: vm.yukleniyor
                          ? null
                          : () async {
                              final result = await vm.boyuOlc();
                              if (!context.mounted) return;
                              if (result != null && result['error'] != true) {
                                showDialog(
                                  context: context,
                                  builder: (_) => AlertDialog(
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                                    title: const Text("Analiz Tamamlandı! 🌱"),
                                    content: Column(mainAxisSize: MainAxisSize.min, children: [
                                      const Icon(Icons.straighten, size: 48, color: Colors.green),
                                      const SizedBox(height: 12),
                                      Text("${result['boy']!.toStringAsFixed(1)} cm",
                                          style: const TextStyle(fontSize: 36, fontWeight: FontWeight.bold, color: Colors.green)),
                                      const SizedBox(height: 8),
                                      Text("Doğruluk: %${result['guven']!.toStringAsFixed(1)}",
                                          style: const TextStyle(color: Colors.grey)),
                                    ]),
                                    actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text("Tamam"))],
                                  ),
                                );
                              } else {
                                // [DUZELTME] Detayli hata mesaji gosteriliyor
                                final mesaj = (result != null && result['message'] != null)
                                    ? result['message'] as String
                                    : (vm.hataMesaji ?? "API bağlantı hatası.");
                                ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                                    content: Text(mesaj), backgroundColor: Colors.red));
                              }
                            },
                      icon: vm.yukleniyor
                          ? const SizedBox(width: 18, height: 18,
                              child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                          : const Icon(Icons.analytics, color: Colors.white),
                      label: Text(vm.yukleniyor ? "ANALİZ EDİLİYOR..." : "BOYU ÖLÇ VE ANALİZ ET",
                          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.orange, padding: const EdgeInsets.all(15),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                  ),
                  const SizedBox(height: 30),
                ],
                _buildActionCard(
                  title: "Fotoğraf Yükle",
                  description: "Galerinizden bir fotoğraf seçin",
                  buttonText: "Galeriyi Aç",
                  icon: Icons.cloud_upload,
                  iconColor: Colors.blue,
                  onTap: () => vm.resimSec(ImageSource.gallery),
                ),
                const SizedBox(height: 50),
              ]),
            ),
          ),
        ),
      ),
    );
  }

  Widget _gradientKart({
    required VoidCallback onTap,
    required List<Color> colors,
    required Color shadowColor,
    required IconData icon,
    required String title,
    required String subtitle,
  }) => GestureDetector(
        onTap: onTap,
        child: Container(
          width: double.infinity, padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: LinearGradient(colors: colors, begin: Alignment.topLeft, end: Alignment.bottomRight),
            borderRadius: BorderRadius.circular(20),
            boxShadow: [BoxShadow(color: shadowColor.withOpacity(0.3), blurRadius: 12, offset: const Offset(0, 4))],
          ),
          child: Row(children: [
            CircleAvatar(radius: 30, backgroundColor: Colors.white24,
                child: Icon(icon, size: 30, color: Colors.white)),
            const SizedBox(width: 16),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              Text(subtitle, style: const TextStyle(color: Colors.white70, fontSize: 13)),
            ])),
            const Icon(Icons.arrow_forward_ios, color: Colors.white70, size: 18),
          ]),
        ),
      );

  Widget _onizleme(TaraViewModel vm) {
    if (kIsWeb) {
      return FutureBuilder<Uint8List>(
        future: vm.secilenXFile!.readAsBytes(),
        builder: (_, snapshot) => snapshot.hasData
            ? Image.memory(snapshot.data!, fit: BoxFit.contain)
            : const Center(child: CircularProgressIndicator()),
      );
    }
    return Image.file(File(vm.secilenXFile!.path), fit: BoxFit.contain);
  }

  Widget _buildActionCard({
    required String title, required String description,
    required String buttonText, required IconData icon,
    required Color iconColor, required VoidCallback onTap,
  }) => Container(
        width: double.infinity, padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white, borderRadius: BorderRadius.circular(25),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)],
        ),
        child: Column(children: [
          CircleAvatar(radius: 35, backgroundColor: iconColor.withOpacity(0.1),
              child: Icon(icon, size: 35, color: iconColor)),
          const SizedBox(height: 15),
          Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Text(description, textAlign: TextAlign.center, style: const TextStyle(color: Colors.grey)),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: onTap,
              icon: Icon(icon, size: 18, color: Colors.white),
              label: Text(buttonText,
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
            ),
          ),
        ]),
      );
}
