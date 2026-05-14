import 'dart:io';

import '../../../../core/errors/app_exception.dart';
import '../../../../core/services/image_preprocessor.dart';
import '../../../../core/services/scan_quality_service.dart';
import '../../domain/entities/ocr_result.dart';
import '../../domain/repositories/ocr_repository.dart';
import '../../domain/services/ocr_service.dart';

class OcrRepositoryImpl implements OcrRepository {
  OcrRepositoryImpl(this._ocrService, this._preprocessor, this._qualityService);

  final OcrService _ocrService;
  final ImagePreprocessor _preprocessor;
  final ScanQualityService _qualityService;

  @override
  Future<OcrResult> extractText(String imagePath) async {
    String? processedPath;
    try {
      processedPath = await _preprocessor.process(imagePath);
      final quality = await _qualityService.inspect(processedPath);
      if (!quality.canProcess) {
        throw ScanValidationException(quality.warnings.join(' '));
      }
      final rawText = await _ocrService.recognizeText(processedPath);
      return OcrResult(
        rawText: rawText,
        processedImagePath: processedPath,
        qualityWarnings: quality.warnings,
      );
    } finally {
      if (processedPath != null && processedPath != imagePath) {
        final file = File(processedPath);
        if (file.existsSync()) {
          await file.delete();
        }
      }
    }
  }
}
