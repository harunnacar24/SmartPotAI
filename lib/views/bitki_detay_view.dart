import 'package:flutter/material.dart';

class BitkiDetayView extends StatelessWidget {
  final Map<String, dynamic> bitki;

  const BitkiDetayView({super.key, required this.bitki});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 300,
            pinned: true,
            backgroundColor: const Color(0xFF2E7D32),
            leading: IconButton(
              icon: const Icon(Icons.arrow_back, color: Colors.white),
              onPressed: () => Navigator.pop(context),
            ),
            flexibleSpace: FlexibleSpaceBar(
              background: bitki['image'] != null
                  ? Image.network(
                      bitki['image'],
                      fit: BoxFit.contain,
                      errorBuilder: (_, __, ___) => Container(
                        color: Colors.grey.shade100,
                        child: const Center(
                          child: Icon(Icons.eco,
                              color: Color(0xFF2E7D32), size: 100),
                        ),
                      ),
                    )
                  : Container(
                      color: Colors.grey.shade100,
                      child: const Center(
                        child: Icon(Icons.eco,
                            color: Color(0xFF2E7D32), size: 100),
                      ),
                    ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              bitki['name'] ?? 'Bilinmiyor',
                              style: const TextStyle(
                                  fontSize: 28, fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              bitki['scientific_name'] ?? '',
                              style: TextStyle(
                                  fontSize: 16,
                                  color: Colors.grey.shade500,
                                  fontStyle: FontStyle.italic),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: const Color(0xFF2E7D32).withOpacity(0.1),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          bitki['category'] ?? '',
                          style: const TextStyle(
                              color: Color(0xFF2E7D32),
                              fontWeight: FontWeight.bold,
                              fontSize: 13),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Text(
                    bitki['description'] ?? '',
                    style: TextStyle(
                        fontSize: 15,
                        color: Colors.grey.shade700,
                        height: 1.6),
                  ),
                  const SizedBox(height: 28),
                  const Text(
                    'Bakım Bilgileri',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: _bilgiKarti(
                          icon: Icons.water_drop,
                          iconColor: Colors.blue,
                          baslik: 'Sulama',
                          deger:
                              '${bitki['watering_interval_days'] ?? '-'} günde bir',
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _bilgiKarti(
                          icon: Icons.wb_sunny,
                          iconColor: Colors.orange,
                          baslik: 'Işık',
                          deger: bitki['light_requirement'] ?? '-',
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _bilgiKarti(
                          icon: Icons.thermostat,
                          iconColor: Colors.blue.shade300,
                          baslik: 'Min Sıcaklık',
                          deger: '${bitki['temperature_min'] ?? '-'}°C',
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _bilgiKarti(
                          icon: Icons.thermostat,
                          iconColor: Colors.red,
                          baslik: 'Max Sıcaklık',
                          deger: '${bitki['temperature_max'] ?? '-'}°C',
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _bilgiKarti({
    required IconData icon,
    required Color iconColor,
    required String baslik,
    required String deger,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: iconColor, size: 24),
          const SizedBox(height: 8),
          Text(
            baslik,
            style: TextStyle(color: Colors.grey.shade500, fontSize: 12),
          ),
          const SizedBox(height: 4),
          Text(
            deger,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
          ),
        ],
      ),
    );
  }
}