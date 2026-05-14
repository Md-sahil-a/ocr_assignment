import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/service_locator.dart';
import '../../../../core/widgets/app_error_view.dart';
import '../../../../core/widgets/image_preview.dart';
import '../../../../core/widgets/raw_ocr_debug_view.dart';
import '../../../../core/widgets/result_field_tile.dart';
import '../../../../core/widgets/scanner_camera_page.dart';
import '../bloc/passbook_scanner_bloc.dart';

class PassbookScannerPage extends StatelessWidget {
  const PassbookScannerPage({super.key});

  static const routeName = '/passbook-scanner';

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<PassbookScannerBloc>(),
      child: const _PassbookScannerView(),
    );
  }
}

class _PassbookScannerView extends StatelessWidget {
  const _PassbookScannerView();

  Future<void> _openCamera(BuildContext context) async {
    final bloc = context.read<PassbookScannerBloc>();
    final imagePath = await Navigator.of(context).push<String>(
      MaterialPageRoute(
        builder: (_) => const ScannerCameraPage(
          title: 'Capture bank document',
          instructions:
              'Keep account holder, account number, and IFSC visible.',
          guideAspectRatio: 1.35,
        ),
      ),
    );
    if (imagePath != null && context.mounted) {
      bloc.add(PassbookScanRequested(imagePath));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Passbook scanner')),
      body: SafeArea(
        child: BlocBuilder<PassbookScannerBloc, PassbookScannerState>(
          builder: (context, state) {
            return switch (state) {
              PassbookScannerInitial() => _PassbookStart(
                onCamera: () => _openCamera(context),
                onGallery: () => context.read<PassbookScannerBloc>().add(
                  const PassbookGalleryScanRequested(),
                ),
              ),
              PassbookScannerLoading() => const Center(
                child: CircularProgressIndicator(),
              ),
              PassbookScannerFailure(:final message) => AppErrorView(
                message: message,
                onRetry: () => _openCamera(context),
              ),
              PassbookScannerSuccess(:final imagePath, :final details) =>
                ListView(
                  padding: const EdgeInsets.all(20),
                  children: [
                    ImagePreview(imagePath: imagePath),
                    const SizedBox(height: 20),
                    Text(
                      'Extracted bank details',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 8),
                    ResultFieldTile(
                      label: 'Account holder',
                      value: details.accountHolderName,
                      icon: Icons.person_outline,
                    ),
                    ResultFieldTile(
                      label: 'Account number',
                      value: details.accountNumber,
                      icon: Icons.numbers,
                    ),
                    ResultFieldTile(
                      label: 'IFSC code',
                      value: details.ifscCode,
                      icon: Icons.account_balance,
                    ),
                    RawOcrDebugView(rawText: details.rawText),
                    const SizedBox(height: 20),
                    FilledButton.icon(
                      onPressed: () {
                        _openCamera(context);
                      },
                      icon: const Icon(Icons.camera_alt_outlined),
                      label: const Text('Capture another'),
                    ),
                    const SizedBox(height: 8),
                    OutlinedButton.icon(
                      onPressed: () {
                        context.read<PassbookScannerBloc>().add(
                          const PassbookGalleryScanRequested(),
                        );
                      },
                      icon: const Icon(Icons.photo_library_outlined),
                      label: const Text('Upload from gallery'),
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

class _PassbookStart extends StatelessWidget {
  const _PassbookStart({required this.onCamera, required this.onGallery});

  final VoidCallback onCamera;
  final VoidCallback onGallery;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Spacer(),
          Icon(
            Icons.account_balance,
            size: 72,
            color: Theme.of(context).colorScheme.primary,
          ),
          const SizedBox(height: 18),
          Text(
            'Scan passbooks and bank documents',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 8),
          Text(
            'Capture the page containing account holder, account number, and IFSC details.',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyLarge,
          ),
          const Spacer(),
          FilledButton.icon(
            onPressed: onCamera,
            icon: const Icon(Icons.camera_alt_outlined),
            label: const Text('Open camera'),
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: onGallery,
            icon: const Icon(Icons.photo_library_outlined),
            label: const Text('Upload from gallery'),
          ),
        ],
      ),
    );
  }
}
