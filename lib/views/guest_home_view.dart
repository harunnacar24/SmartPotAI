import 'package:flutter/material.dart';
import 'ana_sayfa_view.dart';
import 'bitkiler_view.dart';
import 'login_view.dart';

class GuestHomeView extends StatefulWidget {
  const GuestHomeView({super.key});

  @override
  State<GuestHomeView> createState() => _GuestHomeViewState();
}

class _GuestHomeViewState extends State<GuestHomeView> {
  int _selectedIndex = 0;

  // Misafire açık olan sekmeler: Ana Sayfa (0) ve Bitkiler (1)
  final Set<int> _lockedTabs = {2, 3, 4};

  final List<Widget> _pages = [
    const AnaSayfaView(),
    const BitkilerView(),
    // Kilitli sekmeler için boş placeholder — hiç render edilmez
    const SizedBox.shrink(),
    const SizedBox.shrink(),
    const SizedBox.shrink(),
  ];

  void _onItemTapped(int index) {
    if (_lockedTabs.contains(index)) {
      _showUyeOlDialog();
      return;
    }
    setState(() => _selectedIndex = index);
  }

  void _showUyeOlDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        icon: const CircleAvatar(
          radius: 30,
          backgroundColor: Color(0xFFE8F5E9),
          child: Icon(Icons.lock_outline, color: Color(0xFF2E7D32), size: 30),
        ),
        title: const Text(
          "Üyelik Gerekli",
          textAlign: TextAlign.center,
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        content: const Text(
          "Bu özelliği kullanmak için giriş yapman veya üye olman gerekiyor.",
          textAlign: TextAlign.center,
          style: TextStyle(color: Colors.grey),
        ),
        actionsAlignment: MainAxisAlignment.center,
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text("Vazgeç", style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF2E7D32),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            onPressed: () {
              Navigator.pop(ctx);
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => const LoginView()),
              );
            },
            child: const Text("Giriş Yap / Üye Ol", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _selectedIndex,
        children: _pages,
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
        type: BottomNavigationBarType.fixed,
        selectedItemColor: const Color(0xFF2E7D32),
        unselectedItemColor: Colors.grey,
        showUnselectedLabels: true,
        backgroundColor: Colors.white,
        elevation: 10,
        items: [
          const BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            activeIcon: Icon(Icons.home),
            label: "Ana Sayfa",
          ),
          const BottomNavigationBarItem(
            icon: Icon(Icons.eco_outlined),
            activeIcon: Icon(Icons.eco),
            label: "Bitkiler",
          ),
          BottomNavigationBarItem(
            icon: Stack(
              clipBehavior: Clip.none,
              children: const [
                Icon(Icons.camera_alt_outlined),
                Positioned(
                  right: -4,
                  top: -4,
                  child: Icon(Icons.lock, size: 12, color: Colors.orange),
                ),
              ],
            ),
            label: "Tara",
          ),
          BottomNavigationBarItem(
            icon: Stack(
              clipBehavior: Clip.none,
              children: const [
                Icon(Icons.inventory_2_outlined),
                Positioned(
                  right: -4,
                  top: -4,
                  child: Icon(Icons.lock, size: 12, color: Colors.orange),
                ),
              ],
            ),
            label: "Saksılarım",
          ),
          BottomNavigationBarItem(
            icon: Stack(
              clipBehavior: Clip.none,
              children: const [
                Icon(Icons.settings_outlined),
                Positioned(
                  right: -4,
                  top: -4,
                  child: Icon(Icons.lock, size: 12, color: Colors.orange),
                ),
              ],
            ),
            label: "Ayarlar",
          ),
        ],
      ),
    );
  }
}