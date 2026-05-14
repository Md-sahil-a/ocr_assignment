import 'package:flutter/material.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../card_scanner/presentation/pages/card_scanner_page.dart';
import '../../../passbook_scanner/presentation/pages/passbook_scanner_page.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  static const routeName = '/';

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: const Text(AppConstants.appName)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Text(
              'Scan financial documents offline',
              style: textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Extract structured details from cards, passbooks, and bank documents using on-device OCR.',
              style: textTheme.bodyLarge,
            ),
            const SizedBox(height: 24),
            _ScannerActionCard(
              icon: Icons.credit_card,
              title: 'Card scanner',
              subtitle: 'Card number, expiry, and holder name',
              onTap: () =>
                  Navigator.of(context).pushNamed(CardScannerPage.routeName),
            ),
            const SizedBox(height: 12),
            _ScannerActionCard(
              icon: Icons.account_balance,
              title: 'Passbook scanner',
              subtitle: 'Account holder, account number, and IFSC',
              onTap: () => Navigator.of(
                context,
              ).pushNamed(PassbookScannerPage.routeName),
            ),
          ],
        ),
      ),
    );
  }
}

class _ScannerActionCard extends StatelessWidget {
  const _ScannerActionCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Row(
            children: [
              Icon(icon, size: 32),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(subtitle),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right),
            ],
          ),
        ),
      ),
    );
  }
}
