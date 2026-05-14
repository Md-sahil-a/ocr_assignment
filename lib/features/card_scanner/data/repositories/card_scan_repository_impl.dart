import '../../../shared_ocr/domain/repositories/ocr_repository.dart';
import '../../domain/entities/card_details.dart';
import '../../domain/parsers/card_parser.dart';
import '../../domain/repositories/card_scan_repository.dart';

class CardScanRepositoryImpl implements CardScanRepository {
  CardScanRepositoryImpl(this._ocrRepository, this._parser);

  final OcrRepository _ocrRepository;
  final CardParser _parser;

  @override
  Future<CardDetails> scanCard(String imagePath) async {
    final result = await _ocrRepository.extractText(imagePath);
    return _parser.parseCard(result.rawText);
  }
}
