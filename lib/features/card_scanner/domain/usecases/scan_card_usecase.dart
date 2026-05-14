import '../entities/card_details.dart';
import '../repositories/card_scan_repository.dart';

class ScanCardUseCase {
  const ScanCardUseCase(this._repository);

  final CardScanRepository _repository;

  Future<CardDetails> call(String imagePath) => _repository.scanCard(imagePath);
}
