import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../viewmodels/register_viewmodel.dart';
import 'home_view.dart';

class RegisterView extends StatefulWidget {
  const RegisterView({super.key});

  @override
  State<RegisterView> createState() => _RegisterViewState();
}

class _RegisterViewState extends State<RegisterView> {
  final usernameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final passwordConfirmController = TextEditingController();

  @override
  void dispose() {
    usernameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    passwordConfirmController.dispose();
    super.dispose();
  }

  void _showSnack(String message, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(message),
      backgroundColor: color,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
    ));
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => RegisterViewModel(),
      child: Consumer<RegisterViewModel>(
        builder: (context, vm, _) => Scaffold(
          body: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 30),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFFE8F5E9), Color(0xFFC8E6C9)],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
            child: Center(
              child: SingleChildScrollView(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const CircleAvatar(
                        radius: 45,
                        backgroundColor: Colors.green,
                        child: Icon(Icons.eco, color: Colors.white, size: 50)),
                    const SizedBox(height: 20),
                    const Text("Hesap Oluştur",
                        style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                    const Text("SmartPot ailesine katıl"),
                    const SizedBox(height: 40),
                    _buildField(usernameController, "Kullanıcı Adı", Icons.person_outline,
                        vm.isPasswordVisible, null, null),
                    const SizedBox(height: 15),
                    _buildField(emailController, "E-posta", Icons.email_outlined,
                        vm.isPasswordVisible, TextInputType.emailAddress, null),
                    const SizedBox(height: 15),
                    TextField(
                      controller: passwordController,
                      obscureText: !vm.isPasswordVisible,
                      decoration: InputDecoration(
                        labelText: "Şifre",
                        prefixIcon: const Icon(Icons.lock_outline, color: Colors.green),
                        suffixIcon: IconButton(
                          icon: Icon(vm.isPasswordVisible ? Icons.visibility : Icons.visibility_off),
                          onPressed: vm.togglePasswordVisibility,
                        ),
                        filled: true,
                        fillColor: Colors.white,
                        border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(15), borderSide: BorderSide.none),
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        "En az 8 karakter, 1 büyük harf ve 1 özel karakter içermelidir.\nÖrn: Sifre123.",
                        style: TextStyle(fontSize: 11, color: Colors.black54),
                      ),
                    ),
                    const SizedBox(height: 15),
                    TextField(
                      controller: passwordConfirmController,
                      obscureText: !vm.isPasswordVisible,
                      decoration: InputDecoration(
                        labelText: "Şifre Tekrar",
                        prefixIcon: const Icon(Icons.lock_outline, color: Colors.green),
                        suffixIcon: IconButton(
                          icon: Icon(vm.isPasswordVisible ? Icons.visibility : Icons.visibility_off),
                          onPressed: vm.togglePasswordVisibility,
                        ),
                        filled: true,
                        fillColor: Colors.white,
                        border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(15), borderSide: BorderSide.none),
                      ),
                    ),
                    const SizedBox(height: 30),
                    ElevatedButton(
                      onPressed: vm.isLoading
                          ? null
                          : () async {
                              final error = await vm.kayitOl(
                                username: usernameController.text,
                                email: emailController.text,
                                password: passwordController.text,
                                passwordConfirm: passwordConfirmController.text,
                              );
                              if (!context.mounted) return;
                              if (error == null) {
                                _showSnack("Kayıt başarılı! Hoş geldin 🌱", Colors.green);
                                await Future.delayed(const Duration(milliseconds: 800));
                                if (!context.mounted) return;
                                Navigator.pushReplacement(context,
                                    MaterialPageRoute(builder: (_) => const HomeView()));
                              } else {
                                _showSnack(error,
                                    error.contains("doldurun") || error.contains("karakter")
                                        ? Colors.orange
                                        : Colors.red);
                              }
                            },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF2E7D32),
                        minimumSize: const Size(double.infinity, 55),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                      ),
                      child: vm.isLoading
                          ? const SizedBox(
                              width: 25, height: 25,
                              child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                          : const Text("Kayıt Ol",
                              style: TextStyle(color: Colors.white, fontSize: 18)),
                    ),
                    const SizedBox(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text("Zaten hesabın var mı?"),
                        TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: const Text("Giriş Yap",
                              style: TextStyle(
                                  color: Color(0xFF2E7D32), fontWeight: FontWeight.bold)),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildField(TextEditingController ctrl, String label, IconData icon,
      bool obsecure, TextInputType? keyboardType, VoidCallback? onSuffixTap) {
    return TextField(
      controller: ctrl,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: Colors.green),
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(15), borderSide: BorderSide.none),
      ),
    );
  }
}
