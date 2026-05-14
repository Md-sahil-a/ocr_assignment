import '../../../shared_ocr/domain/repositories/ocr_repository.dart';
import '../../domain/entities/bank_details.dart';
import '../../domain/parsers/passbook_parser.dart';
import '../../domain/repositories/passbook_scan_repository.dart';

class PassbookScanRepositoryImpl implements PassbookScanRepository {
  PassbookScanRepositoryImpl(this._ocrRepository, this._parser);

  final OcrRepository _ocrRepository;
  final PassbookParser _parser;

  @override
  Future<BankDetails> scanPassbook(String imagePath) async {
    final result = await _ocrRepository.extractText(imagePath);
    return _parser.parsePassbook(result.rawText);
  }
}
