import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'viewmodels/saksi_viewmodel.dart';
import 'viewmodels/settings_viewmodel.dart';
import 'viewmodels/login_viewmodel.dart';
import 'views/login_view.dart';
void main() {
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => SaksiViewModel()),
        ChangeNotifierProvider(create: (_) => SettingsViewModel()),
        ChangeNotifierProvider(create: (_) => LoginViewModel()),
      ],
      child: const SmartPotApp(),
    ),
  );
}

class SmartPotApp extends StatelessWidget {
  const SmartPotApp({super.key});

  @override
  Widget build(BuildContext context) {
    final settingsVM = Provider.of<SettingsViewModel>(context);
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'SmartPot AI',
      themeMode: settingsVM.darkModeEnabled ? ThemeMode.dark : ThemeMode.light,
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.light,
        colorSchemeSeed: const Color(0xFF2E7D32),
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        colorSchemeSeed: const Color(0xFF2E7D32),
      ),
      home: const LoginView(),
    );
  }
}
