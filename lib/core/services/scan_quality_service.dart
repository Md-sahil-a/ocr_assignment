import 'dart:io';

import 'package:image/image.dart' as img;

class ScanQualityReport {
  const ScanQualityReport({this.warnings = const [], this.canProcess = true});

  final List<String> warnings;
  final bool canProcess;
}

abstract class ScanQualityService {
  Future<ScanQualityReport> inspect(String imagePath);
}

class LightweightScanQualityService implements ScanQualityService {
  const LightweightScanQualityService();

  @override
  Future<ScanQualityReport> inspect(String imagePath) async {
    final file = File(imagePath);
    if (!file.existsSync()) {
      return const ScanQualityReport(
        canProcess: false,
        warnings: ['Image file was not found.'],
      );
    }

    final decoded = img.decodeImage(await file.readAsBytes());
    if (decoded == null) {
      return const ScanQualityReport(
        canProcess: false,
        warnings: ['Image could not be decoded.'],
      );
    }

    final warnings = <String>[];
    if (decoded.width < 900 || decoded.height < 600) {
      warnings.add('Image resolution is low. Retake closer to the document.');
    }

    // Hook for a true blur score such as Laplacian variance if native/image
    // performance requirements justify it.
    return ScanQualityReport(warnings: warnings);
  }
}
