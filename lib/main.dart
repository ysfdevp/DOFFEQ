import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/theme/glass_theme.dart';
import 'features/scanner/scanner_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    const ProviderScope(  // Riverpod wrapper
      child: DischargeFormApp(),
    ),
  );
}

class DischargeFormApp extends StatelessWidget {
  const DischargeFormApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Discharge Form',
      debugShowCheckedModeBanner: false,
      theme: GlassTheme.theme,
      home: const ScannerScreen(),
    );
  }
}