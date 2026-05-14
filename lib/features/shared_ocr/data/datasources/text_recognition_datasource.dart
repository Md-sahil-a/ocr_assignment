import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';

import '../../../../core/errors/app_exception.dart';
import '../../domain/services/ocr_service.dart';

class TextRecognitionDatasource implements OcrService {
  TextRecognitionDatasource({TextRecognizer? recognizer})
    : _recognizer =
          recognizer ?? TextRecognizer(script: TextRecognitionScript.latin);

  final TextRecognizer _recognizer;

  @override
  Future<String> recognizeText(String imagePath) async {
    try {
      final inputImage = InputImage.fromFilePath(imagePath);
      final recognizedText = await _recognizer.processImage(inputImage);
      return recognizedText.text;
    } catch (error) {
      throw OcrException(
        'Could not recognize text from the image',
        cause: error,
      );
    }
  }

  Future<void> dispose() => _recognizer.close();
}
