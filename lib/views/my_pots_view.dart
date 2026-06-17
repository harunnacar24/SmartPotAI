import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import '../viewmodels/my_pots_viewmodel.dart';
import 'pot_detail_view.dart';
import 'bitki_sec_view.dart';

class MyPotsView extends StatefulWidget {
  const MyPotsView({super.key});

  @override
  State<MyPotsView> createState() => _MyPotsViewState();
}

class _MyPotsViewState extends State<MyPotsView> {
  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => MyPotsViewModel()..saksilariYukle(),
      child: Consumer<MyPotsViewModel>(
        builder: (context, vm, _) => Scaffold(
          backgroundColor: Colors.white,
          appBar: AppBar(
            title: const Text("Saksılarım",
                style: TextStyle(
                    color: Colors.black, fontWeight: FontWeight.bold)),
            backgroundColor: Colors.white,
            elevation: 0,
          ),
          body: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    vm.isLoadingPots
                        ? "Saksılar yükleniyor..."
                        : "${vm.pots.length} aktif saksınız var",
                    style: const TextStyle(color: Colors.grey),
                  ),
                  const SizedBox(height: 16),
                  if (!vm.isLoadingPots && vm.pots.isNotEmpty)
                    ...vm.pots.map((pot) => _buildPotCard(context, vm, pot)),
                  const SizedBox(height: 12),
                  GestureDetector(
                    onTap: () => _qrScannerAc(context, vm),
                    child: Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE8F5E9),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: const Color(0xFFC8E6C9)),
                      ),
                      child: Row(children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: const BoxDecoration(
                              color: Color(0xFF66BB6A),
                              shape: BoxShape.circle),
                          child: const Icon(Icons.qr_code_scanner,
                              color: Colors.white, size: 30),
                        ),
                        const SizedBox(width: 15),
                        const Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text("Yeni Saksı Ekle",
                                  style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold)),
                              Text("QR kod okutun veya ID girin",
                                  style: TextStyle(
                                      color: Colors.grey, fontSize: 13)),
                            ]),
                        const Spacer(),
                        const Icon(Icons.chevron_right, color: Colors.grey),
                      ]),
                    ),
                  ),
                ]),
          ),
        ),
      ),
    );
  }

  Widget _buildPotCard(BuildContext context, MyPotsViewModel vm, dynamic pot) {
    final potId = pot['pot_id'] ?? pot['id'] ?? 0;
    final deviceId = pot['device_code'] ?? pot['device_id'] ?? '';
    final plantName = pot['plant_name'] ?? 'Bitki Seçilmemiş';
    final isActive = pot['is_active'] == true;
    final deviceStatusObj = pot['device_status'];
    final deviceStatus = deviceStatusObj is Map ? (deviceStatusObj['status'] ?? 'offline') : 'offline';

    return GestureDetector(
      onTap: () async {
        await Navigator.push(context, MaterialPageRoute(builder: (_) => PotDetailView(potId: potId)));
        if (context.mounted) vm.saksilariYukle();
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.grey.shade200),
          boxShadow: [BoxShadow(color: Colors.grey.shade100, blurRadius: 8, offset: const Offset(0, 2))],
        ),
        child: Row(children: [
          Container(
            width: 48, height: 48,
            decoration: BoxDecoration(
              color: isActive ? const Color(0xFFE8F5E9) : Colors.grey.shade100,
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.local_florist,
              color: isActive ? const Color(0xFF2E7D32) : Colors.grey, size: 24),
          ),
          const SizedBox(width: 12),
          Expanded(child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(plantName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
              const SizedBox(height: 2),
              Text(deviceId, style: TextStyle(color: Colors.grey.shade500, fontSize: 12)),
            ],
          )),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: deviceStatus == 'online' ? const Color(0xFFE8F5E9) : Colors.grey.shade100,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              deviceStatus == 'online' ? 'Çevrimiçi' : 'Çevrimdışı',
              style: TextStyle(
                fontSize: 11,
                color: deviceStatus == 'online' ? const Color(0xFF2E7D32) : Colors.grey,
              ),
            ),
          ),

        ]),
      ),
    );
  }


  void _qrScannerAc(BuildContext context, MyPotsViewModel vm) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) => Container(
        height: MediaQuery.of(context).size.height * 0.8,
        decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius:
                BorderRadius.vertical(top: Radius.circular(30))),
        child: Column(children: [
          const SizedBox(height: 20),
          const Text("Saksı QR Kodunu Taratın",
              style:
                  TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 30),
            child: Text(
                "SmartPot cihazının üzerindeki QR kodu kameraya gösterin",
                style: TextStyle(color: Colors.grey, fontSize: 13),
                textAlign: TextAlign.center),
          ),
          const SizedBox(height: 20),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: MobileScanner(
                  onDetect: (capture) async {
                    final barcodes = capture.barcodes;
                    if (barcodes.isNotEmpty &&
                        barcodes.first.rawValue != null) {
                      final rawValue = barcodes.first.rawValue!;
                      Navigator.pop(sheetContext);
                      await _saksiyiIsle(context, vm, rawValue);
                    }
                  },
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: OutlinedButton.icon(
              onPressed: () {
                Navigator.pop(sheetContext);
                _manuelIdGir(context, vm);
              },
              icon: const Icon(Icons.keyboard, color: Color(0xFF2E7D32)),
              label: const Text("Manuel ID Gir",
                  style: TextStyle(color: Color(0xFF2E7D32))),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size(double.infinity, 48),
                side: const BorderSide(color: Color(0xFF2E7D32)),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ),
          const SizedBox(height: 8),
          TextButton.icon(
            onPressed: () => Navigator.pop(sheetContext),
            icon: const Icon(Icons.close, color: Colors.red),
            label:
                const Text("İptal", style: TextStyle(color: Colors.red)),
          ),
          const SizedBox(height: 20),
        ]),
      ),
    );
  }

  void _manuelIdGir(BuildContext context, MyPotsViewModel vm) {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text("Saksı ID Gir",
            style: TextStyle(fontWeight: FontWeight.bold)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text("Saksının üzerindeki ID'yi girin",
                style: TextStyle(color: Colors.grey, fontSize: 13)),
            const SizedBox(height: 16),
            TextField(
              controller: controller,
              decoration: InputDecoration(
                hintText: "Örn: SP-001234",
                filled: true,
                fillColor: Colors.grey.shade100,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                prefixIcon: const Icon(Icons.tag, color: Colors.grey),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text("İptal",
                style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            onPressed: () async {
              final id = controller.text.trim();
              if (id.isEmpty) return;
              Navigator.pop(dialogContext);
              await _saksiyiIsle(context, vm, id);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF2E7D32),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10)),
            ),
            child: const Text("Onayla",
                style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  Future<void> _saksiyiIsle(
      BuildContext context, MyPotsViewModel vm, String rawValue) async {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const AlertDialog(
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(20))),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          CircularProgressIndicator(color: Color(0xFF2E7D32)),
          SizedBox(height: 20),
          Text("Saksı doğrulanıyor..."),
        ]),
      ),
    );

    final potData = await vm.qrOkundu(rawValue);
    if (!context.mounted) return;
    Navigator.pop(context);

    if (potData == null) {
      _showSonucDialog(context, false, "Saksı Bulunamadı",
          "Bu QR koda ait bir SmartPot bulunamadı.");
      return;
    }
    if (potData['already_activated'] == true) {
      _showSonucDialog(context, false, "Saksı Zaten Kayıtlı",
          "Bu saksı başka bir hesaba bağlı.");
      return;
    }

    // Saksı senin hesabında ama bitki seçilmemiş
    if (potData['owner'] == 'self' && potData['has_plant'] == false) {
      final rawPotId = potData['pot_id'] ?? 0;
      final int potId = rawPotId is int ? rawPotId : int.tryParse(rawPotId.toString()) ?? 0;
      if (potId > 0) {
        Navigator.push(context, MaterialPageRoute(builder: (_) => BitkiSecView(potId: potId)));
      }
      return;
    }

    // verify'dan pot_id geldiyse direkt kullan, null ise activate'den al
    int resolvedPotId = 0;
    final verifyPotId = potData['pot_id'];

    if (verifyPotId != null) {
      resolvedPotId = verifyPotId is int
          ? verifyPotId
          : int.tryParse(verifyPotId.toString()) ?? 0;
    }

    final aktivasyonData = await vm.saksiyiAktiveEt(rawValue);
    if (!context.mounted) return;

    if (aktivasyonData == null) {
      _showSonucDialog(context, false, "Aktivasyon Başarısız",
          "Saksı bağlanırken bir hata oluştu.");
      return;
    }

    if (resolvedPotId == 0) {
      final rawPotId = aktivasyonData['pot_id'] ?? aktivasyonData['id'] ?? 0;
      resolvedPotId = rawPotId is int
          ? rawPotId
          : int.tryParse(rawPotId.toString()) ?? 0;
    }

    if (!context.mounted) return;

    if (resolvedPotId > 0) {
      await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => BitkiSecView(potId: resolvedPotId),
        ),
      );
      if (context.mounted) vm.saksilariYukle();
    } else {
      _showSonucDialog(context, false, "Aktivasyon Başarısız",
          "Saksı ID alınamadı.");
    }
  }

  void _showSonucDialog(BuildContext context, bool basarili, String baslik,
      String mesaj) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20)),
        icon: CircleAvatar(
          radius: 30,
          backgroundColor: basarili
              ? const Color(0xFFE8F5E9)
              : const Color(0xFFFFEBEE),
          child: Icon(
              basarili
                  ? Icons.check_circle_outline
                  : Icons.error_outline,
              color: basarili ? const Color(0xFF2E7D32) : Colors.red,
              size: 35),
        ),
        title: Text(baslik,
            textAlign: TextAlign.center,
            style: const TextStyle(fontWeight: FontWeight.bold)),
        content: Text(mesaj,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.grey)),
        actionsAlignment: MainAxisAlignment.center,
        actions: [
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor:
                  basarili ? const Color(0xFF2E7D32) : Colors.grey,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10)),
            ),
            onPressed: () => Navigator.pop(ctx),
            child: Text(basarili ? "Harika!" : "Tamam",
                style: const TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}