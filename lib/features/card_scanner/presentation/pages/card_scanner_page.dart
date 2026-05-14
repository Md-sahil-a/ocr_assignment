import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/service_locator.dart';
import '../../../../core/widgets/app_error_view.dart';
import '../../../../core/widgets/image_preview.dart';
import '../../../../core/widgets/raw_ocr_debug_view.dart';
import '../../../../core/widgets/result_field_tile.dart';
import '../../../../core/widgets/scanner_camera_page.dart';
import '../bloc/card_scanner_bloc.dart';

class CardScannerPage extends StatelessWidget {
  const CardScannerPage({super.key});

  static const routeName = '/card-scanner';

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<CardScannerBloc>(),
      child: const _CardScannerView(),
    );
  }
}

class _CardScannerView extends StatelessWidget {
  const _CardScannerView();

  Future<void> _openCamera(BuildContext context) async {
    final bloc = context.read<CardScannerBloc>();
    final imagePath = await Navigator.of(context).push<String>(
      MaterialPageRoute(
        builder: (_) => const ScannerCameraPage(
          title: 'Capture card',
          instructions: 'Align the full card inside the frame. Avoid glare.',
          guideAspectRatio: 1.586,
        ),
      ),
    );
    if (imagePath != null && context.mounted) {
      bloc.add(CardScanRequested(imagePath));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Card scanner')),
      body: SafeArea(
        child: BlocBuilder<CardScannerBloc, CardScannerState>(
          builder: (context, state) {
            return switch (state) {
              CardScannerInitial() => _CardStart(
                onScan: () => _openCamera(context),
              ),
              CardScannerLoading() => const Center(
                child: CircularProgressIndicator(),
              ),
              CardScannerFailure(:final message) => AppErrorView(
                message: message,
                onRetry: () => _openCamera(context),
              ),
              CardScannerSuccess(:final imagePath, :final details) => ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  ImagePreview(imagePath: imagePath),
                  const SizedBox(height: 20),
                  Text(
                    'Extracted card details',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  ResultFieldTile(
                    label: 'Card number',
                    value: details.maskedCardNumber,
                    icon: Icons.credit_card,
                  ),
                  ResultFieldTile(
                    label: 'Expiry date',
                    value: details.expiryDate,
                    icon: Icons.event,
                  ),
                  ResultFieldTile(
                    label: 'Card holder',
                    value: details.cardHolderName,
                    icon: Icons.person_outline,
                  ),
                  RawOcrDebugView(rawText: details.rawText),
                  const SizedBox(height: 20),
                  FilledButton.icon(
                    onPressed: () => _openCamera(context),
                    icon: const Icon(Icons.camera_alt_outlined),
                    label: const Text('Scan another card'),
                  ),
                ],
              ),
            };
          },
        ),
      ),
    );
  }
}

class _CardStart extends StatelessWidget {
  const _CardStart({required this.onScan});

  final VoidCallback onScan;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Spacer(),
          Icon(
            Icons.credit_card,
            size: 72,
            color: Theme.of(context).colorScheme.primary,
          ),
          const SizedBox(height: 18),
          Text(
            'Place the card inside the camera frame',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 8),
          Text(
            'Use a bright surface and keep all four corners visible for the best OCR result.',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyLarge,
          ),
          const Spacer(),
          FilledButton.icon(
            onPressed: onScan,
            icon: const Icon(Icons.camera_alt_outlined),
            label: const Text('Open camera'),
          ),
        ],
      ),
    );
  }
}
