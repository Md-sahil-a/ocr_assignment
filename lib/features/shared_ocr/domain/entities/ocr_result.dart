import 'package:equatable/equatable.dart';

class OcrResult extends Equatable {
  const OcrResult({
    required this.rawText,
    required this.processedImagePath,
    this.qualityWarnings = const [],
  });

  final String rawText;
  final String processedImagePath;
  final List<String> qualityWarnings;

  bool get hasText => rawText.trim().isNotEmpty;

  @override
  List<Object?> get props => [rawText, processedImagePath, qualityWarnings];
}
