import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../viewmodels/bitki_sec_viewmodel.dart';
import 'setup_check_view.dart';

class BitkiSecView extends StatelessWidget {
  final int potId;
  const BitkiSecView({super.key, required this.potId});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => BitkiSecViewModel()..bitkileriGetir(),
      child: Consumer<BitkiSecViewModel>(
        builder: (context, vm, _) => Scaffold(
          backgroundColor: Colors.white,
          appBar: AppBar(
            title: const Text('Bitki Seç',
                style: TextStyle(
                    fontWeight: FontWeight.bold, color: Colors.black)),
            backgroundColor: Colors.white,
            elevation: 0,
            iconTheme: const IconThemeData(color: Colors.black),
          ),
          body: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Saksına hangi bitkiyi koyuyorsun?',
                      style: TextStyle(fontSize: 16, color: Colors.grey),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      onChanged: vm.ara,
                      decoration: InputDecoration(
                        hintText: 'Bitki ara...',
                        prefixIcon:
                            const Icon(Icons.search, color: Colors.grey),
                        filled: true,
                        fillColor: Colors.grey.shade100,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(15),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: vm.yukleniyor
                    ? const Center(
                        child: CircularProgressIndicator(
                            color: Color(0xFF2E7D32)))
                    : vm.filtrelenmis.isEmpty
                        ? const Center(child: Text('Bitki bulunamadı'))
                        : GridView.builder(
                            padding:
                                const EdgeInsets.symmetric(horizontal: 20),
                            gridDelegate:
                                const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 3,
                              childAspectRatio: 0.8,
                              crossAxisSpacing: 10,
                              mainAxisSpacing: 10,
                            ),
                            itemCount: vm.filtrelenmis.length,
                            itemBuilder: (context, index) {
                              final bitki = vm.filtrelenmis[index];
                              final secili =
                                  vm.secilenBitki?['id'] == bitki['id'];
                              return GestureDetector(
                                onTap: () => vm.bitkiSec(bitki),
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(16),
                                    border: Border.all(
                                      color: secili
                                          ? const Color(0xFF2E7D32)
                                          : Colors.grey.shade200,
                                      width: secili ? 2.5 : 1,
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withOpacity(0.04),
                                        blurRadius: 8,
                                      )
                                    ],
                                  ),
                                  child: Column(
                                    children: [
                                      Expanded(
                                        child: ClipRRect(
                                          borderRadius:
                                              const BorderRadius.vertical(
                                                  top: Radius.circular(16)),
                                          child: bitki['image'] != null
                                              ? Image.network(
                                                  bitki['image'],
                                                  fit: BoxFit.cover,
                                                  width: double.infinity,
                                                  errorBuilder:
                                                      (_, __, ___) =>
                                                          const Center(
                                                              child: Icon(
                                                                  Icons.eco,
                                                                  color: Colors
                                                                      .green)),
                                                )
                                              : const Center(
                                                  child: Icon(Icons.eco,
                                                      color: Colors.green)),
                                        ),
                                      ),
                                      Padding(
                                        padding: const EdgeInsets.all(6),
                                        child: Text(
                                          bitki['name'] ?? '',
                                          style: TextStyle(
                                            fontSize: 11,
                                            fontWeight: FontWeight.bold,
                                            color: secili
                                                ? const Color(0xFF2E7D32)
                                                : Colors.black,
                                          ),
                                          maxLines: 2,
                                          textAlign: TextAlign.center,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                      if (secili)
                                        const Padding(
                                          padding: EdgeInsets.only(bottom: 4),
                                          child: Icon(Icons.check_circle,
                                              color: Color(0xFF2E7D32),
                                              size: 16),
                                        ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
              ),
              if (vm.secilenBitki != null)
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.08),
                        blurRadius: 20,
                        offset: const Offset(0, -5),
                      )
                    ],
                  ),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: SizedBox(
                              width: 50,
                              height: 50,
                              child: vm.secilenBitki!['image'] != null
                                  ? Image.network(vm.secilenBitki!['image'],
                                      fit: BoxFit.cover)
                                  : Container(
                                      color: Colors.grey.shade100,
                                      child: const Icon(Icons.eco,
                                          color: Colors.green)),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  vm.secilenBitki!['name'] ?? '',
                                  style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16),
                                ),
                                Text(
                                  vm.secilenBitki!['category'] ?? '',
                                  style: const TextStyle(
                                      color: Colors.grey, fontSize: 13),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        height: 55,
                        child: ElevatedButton(
                          onPressed: vm.ataniyor
                              ? null
                              : () async {
                                  final basarili =
                                      await vm.bitkiAta(potId);
                                  if (!context.mounted) return;
                                  if (basarili) {
                                    Navigator.pushReplacement(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) => SetupCheckView(
                                          potId: potId,
                                          deviceId: '',
                                        ),
                                      ),
                                    );
                                  } else {
                                    ScaffoldMessenger.of(context)
                                        .showSnackBar(
                                      const SnackBar(
                                        content: Text(
                                            'Bitki atanamadı, tekrar deneyin.'),
                                        backgroundColor: Colors.red,
                                      ),
                                    );
                                  }
                                },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF2E7D32),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(15)),
                          ),
                          child: vm.ataniyor
                              ? const CircularProgressIndicator(
                                  color: Colors.white)
                              : const Text(
                                  'Bu Bitkiyi Seç',
                                  style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold),
                                ),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}