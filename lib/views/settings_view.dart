import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../viewmodels/settings_viewmodel.dart';
import '../services/api_service.dart';
import 'login_view.dart';

class SettingsView extends StatefulWidget {
  const SettingsView({super.key});

  @override
  State<SettingsView> createState() => _SettingsViewState();
}

class _SettingsViewState extends State<SettingsView> {
  static const _green = Color(0xFF2E7D32);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<SettingsViewModel>(context, listen: false).loadProfile();
    });
  }

  // ───────────── ÇIKIŞ YAP ─────────────
  Future<void> _cikisYap() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text("Çıkış Yap"),
        content: const Text("Hesabından çıkmak istediğine emin misin?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text("İptal", style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text("Çıkış Yap", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
    if (confirm == true && mounted) {
      await ApiService().logout();
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const LoginView()),
        (route) => false,
      );
    }
  }

  // ───────────── PROFİL DÜZENLE ─────────────
  Future<void> _profilDuzenle() async {
    final vm = Provider.of<SettingsViewModel>(context, listen: false);
    final usernameController = TextEditingController(text: vm.username);

    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text("Profili Düzenle"),
        content: TextField(
          controller: usernameController,
          decoration: InputDecoration(
            labelText: "Kullanıcı Adı",
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            prefixIcon: const Icon(Icons.person_outline),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text("İptal", style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: _green,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            onPressed: () async {
              final newName = usernameController.text.trim();
              if (newName.isEmpty) return;
              Navigator.pop(ctx);
              final err = await vm.updateProfile(newName);
              if (mounted) {
                _showSnack(err == null ? "Profil güncellendi ✓" : "Hata: $err",
                    err == null ? _green : Colors.red);
              }
            },
            child: const Text("Kaydet", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  // ───────────── ŞİFRE DEĞİŞTİR ─────────────
  Future<void> _sifreDegistir() async {
    final vm = Provider.of<SettingsViewModel>(context, listen: false);
    final oldPassCtrl = TextEditingController();
    final newPassCtrl = TextEditingController();
    final confirmCtrl = TextEditingController();
    bool obscureOld = true;
    bool obscureNew = true;
    bool obscureConfirm = true;

    await showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setStateDialog) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const Text("Şifreyi Değiştir"),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: oldPassCtrl,
                obscureText: obscureOld,
                decoration: InputDecoration(
                  labelText: "Mevcut Şifre",
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  prefixIcon: const Icon(Icons.lock_outline),
                  suffixIcon: IconButton(
                    icon: Icon(obscureOld ? Icons.visibility_off : Icons.visibility),
                    onPressed: () => setStateDialog(() => obscureOld = !obscureOld),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: newPassCtrl,
                obscureText: obscureNew,
                decoration: InputDecoration(
                  labelText: "Yeni Şifre",
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  prefixIcon: const Icon(Icons.lock_reset_outlined),
                  suffixIcon: IconButton(
                    icon: Icon(obscureNew ? Icons.visibility_off : Icons.visibility),
                    onPressed: () => setStateDialog(() => obscureNew = !obscureNew),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: confirmCtrl,
                obscureText: obscureConfirm,
                decoration: InputDecoration(
                  labelText: "Yeni Şifre (Tekrar)",
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  prefixIcon: const Icon(Icons.lock_reset_outlined),
                  suffixIcon: IconButton(
                    icon: Icon(obscureConfirm ? Icons.visibility_off : Icons.visibility),
                    onPressed: () => setStateDialog(() => obscureConfirm = !obscureConfirm),
                  ),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text("İptal", style: TextStyle(color: Colors.grey)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: _green,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              onPressed: () async {
                if (newPassCtrl.text != confirmCtrl.text) {
                  _showSnack("Yeni şifreler eşleşmiyor!", Colors.red);
                  return;
                }
                if (newPassCtrl.text.length < 6) {
                  _showSnack("Şifre en az 6 karakter olmalı!", Colors.red);
                  return;
                }
                Navigator.pop(ctx);
                final err = await vm.changePassword(oldPassCtrl.text, newPassCtrl.text);
                if (mounted) {
                  _showSnack(err == null ? "Şifre güncellendi ✓" : "Hata: $err",
                      err == null ? _green : Colors.red);
                }
              },
              child: const Text("Güncelle", style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }

  // ───────────── HESABI SİL ─────────────
  Future<void> _hesabiSil() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Row(
          children: [
            Icon(Icons.warning_amber_rounded, color: Colors.red),
            SizedBox(width: 8),
            Text("Hesabı Sil", style: TextStyle(color: Colors.red)),
          ],
        ),
        content: const Text(
          "Hesabını kalıcı olarak silmek istediğine emin misin?\n\nBu işlem geri alınamaz ve tüm veriler silinir.",
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text("Vazgeç", style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text("Evet, Sil", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );

    if (confirm == true && mounted) {
      final vm = Provider.of<SettingsViewModel>(context, listen: false);
      final err = await vm.deleteAccount();
      if (mounted) {
        if (err == null) {
          await ApiService().logout();
          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(builder: (_) => const LoginView()),
            (route) => false,
          );
        } else {
          _showSnack("Hata: $err", Colors.red);
        }
      }
    }
  }

  // ───────────── UYGULAMA HAKKINDA ─────────────
  void _hakkinda() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: _green.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.eco_rounded, color: _green, size: 48),
            ),
            const SizedBox(height: 16),
            const Text(
              "SmartPot AI",
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            const Text("Versiyon 1.0.0", style: TextStyle(color: Colors.grey)),
            const SizedBox(height: 12),
            const Text(
              "Akıllı saksı yönetim uygulaması.\nBitkilerinizi daha iyi tanıyın, daha iyi bakın.",
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey, fontSize: 13),
            ),
            const SizedBox(height: 12),
            const Divider(),
            const Text(
              "© 2024 SmartPot AI\nTüm hakları saklıdır.",
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey, fontSize: 12),
            ),
          ],
        ),
        actions: [
          Center(
            child: TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text("Kapat", style: TextStyle(color: _green)),
            ),
          ),
        ],
      ),
    );
  }

  void _showSnack(String msg, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg, style: const TextStyle(color: Colors.white)),
        backgroundColor: color,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  // ───────────── BUILD ─────────────
  @override
  Widget build(BuildContext context) {
    final vm = Provider.of<SettingsViewModel>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text("Ayarlar", style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Column(
          children: [
            const SizedBox(height: 20),

            // ── Profil Kartı ──
            _buildProfileCard(vm),

            const SizedBox(height: 24),

            // ── Hesap ──
            _buildSectionTitle("Hesap"),
            _buildSettingsList([
              _buildClickableTile(
                icon: Icons.edit_outlined,
                title: "Profili Düzenle",
                onTap: _profilDuzenle,
              ),
              _buildClickableTile(
                icon: Icons.lock_outline,
                title: "Şifreyi Değiştir",
                onTap: _sifreDegistir,
              ),
            ]),

            const SizedBox(height: 24),

            // ── Uygulama Ayarları ──
            _buildSectionTitle("Uygulama Ayarları"),
            _buildSettingsList([
              _buildSwitchTile(
                icon: Icons.notifications_active_outlined,
                title: "Bildirimler",
                value: vm.notificationsEnabled,
                onChanged: vm.toggleNotifications,
              ),
              _buildSwitchTile(
                icon: Icons.dark_mode_outlined,
                title: "Gece Modu",
                value: vm.darkModeEnabled,
                onChanged: vm.toggleDarkMode,
              ),
              _buildClickableTile(
                icon: Icons.language_outlined,
                title: "Dil",
                trailing: vm.selectedLanguage,
                onTap: vm.switchLanguage,
              ),
            ]),

            const SizedBox(height: 24),

            // ── Diğer ──
            _buildSectionTitle("Diğer"),
            _buildSettingsList([
              _buildClickableTile(
                icon: Icons.info_outline,
                title: "Uygulama Hakkında",
                onTap: _hakkinda,
              ),
            ]),

            const SizedBox(height: 30),

            // ── Çıkış Yap Butonu ──
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: ElevatedButton.icon(
                onPressed: _cikisYap,
                icon: const Icon(Icons.logout, color: Colors.white),
                label: const Text(
                  "Çıkış Yap",
                  style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  minimumSize: const Size(double.infinity, 55),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                ),
              ),
            ),

            const SizedBox(height: 16),

            // ── Hesabı Sil Butonu ──
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: OutlinedButton.icon(
                onPressed: _hesabiSil,
                icon: const Icon(Icons.delete_forever_outlined, color: Colors.red),
                label: const Text(
                  "Hesabı Sil",
                  style: TextStyle(color: Colors.red, fontSize: 16, fontWeight: FontWeight.bold),
                ),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: Colors.red),
                  minimumSize: const Size(double.infinity, 55),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                ),
              ),
            ),

            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  // ───────────── WIDGETS ─────────────
  Widget _buildProfileCard(SettingsViewModel vm) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(25),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 15)],
      ),
      child: vm.isLoadingProfile
          ? const Center(child: CircularProgressIndicator())
          : Row(
              children: [
                CircleAvatar(
                  radius: 30,
                  backgroundColor: const Color(0xFF2E7D32).withOpacity(0.15),
                  child: Text(
                    vm.avatarLetter,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF2E7D32),
                    ),
                  ),
                ),
                const SizedBox(width: 15),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        vm.username.isNotEmpty ? vm.username : "—",
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        vm.email.isNotEmpty ? vm.email : "—",
                        style: const TextStyle(color: Colors.grey, fontSize: 13),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.edit_outlined, color: Color(0xFF2E7D32)),
                  onPressed: _profilDuzenle,
                ),
              ],
            ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 25, bottom: 10),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.grey),
        ),
      ),
    );
  }

  Widget _buildSettingsList(List<Widget> children) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(25),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 10)],
      ),
      child: Column(children: children),
    );
  }

  Widget _buildSwitchTile({
    required IconData icon,
    required String title,
    required bool value,
    required Function(bool) onChanged,
  }) {
    return ListTile(
      leading: Icon(icon, color: const Color(0xFF2E7D32)),
      title: Text(title),
      trailing: Switch.adaptive(
        value: value,
        onChanged: onChanged,
        activeColor: const Color(0xFF2E7D32),
      ),
    );
  }

  Widget _buildClickableTile({
    required IconData icon,
    required String title,
    String? trailing,
    VoidCallback? onTap,
  }) {
    return ListTile(
      onTap: onTap,
      leading: Icon(icon, color: const Color(0xFF2E7D32)),
      title: Text(title),
      trailing: trailing != null
          ? Text(trailing, style: const TextStyle(color: Colors.grey))
          : const Icon(Icons.chevron_right, color: Colors.grey),
    );
  }
}
