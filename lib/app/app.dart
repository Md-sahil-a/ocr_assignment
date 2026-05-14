import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import '../features/card_scanner/presentation/pages/card_scanner_page.dart';
import '../features/home/presentation/pages/home_page.dart';
import '../features/passbook_scanner/presentation/pages/passbook_scanner_page.dart';

class SmartOcrScannerApp extends StatelessWidget {
  const SmartOcrScannerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'OCR Assignment',
      debugShowCheckedModeBanner: false,
      themeMode: ThemeMode.system,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      initialRoute: HomePage.routeName,
      routes: {
        HomePage.routeName: (_) => const HomePage(),
        CardScannerPage.routeName: (_) => const CardScannerPage(),
        PassbookScannerPage.routeName: (_) => const PassbookScannerPage(),
      },
    );
  }
}
